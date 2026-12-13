import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:oronbox/src/core/constants/oronbox_server.dart';
import 'package:oronbox/src/features/accounts/services/oronbox_session_client.dart';
import 'package:oronbox/src/features/accounts/services/bandbbs_auth_service.dart';

import 'astrobox_creator_client.dart';

/// Keeps optional cross-publishing separate from direct resource management.
class CreatorCopublicationClient {
  CreatorCopublicationClient({
    required this.creator,
    required this.sessions,
    required this.dio,
  });
  final AstroBoxCreatorClient creator;
  final OronBoxSessionAccess sessions;
  final Dio dio;
  final _records = <String, Map<String, dynamic>>{};

  Future<Object?> _request(String method, String path, {Object? data}) async {
    final response = await OronBoxSessionClient(sessions).send<Object?>(
      (options) => dio.request<Object?>(
        '$oronBoxServerBaseUrl/api/v1/$path',
        data: data,
        options: options.copyWith(method: method),
      ),
    );
    return response.data;
  }

  Future<void> _refreshRecords() async {
    if (await sessions.sessionIfNeeded() == null) {
      _records.clear();
      return;
    }
    final response = await _request('GET', 'copublications') as Map;
    final records = (response['items'] as List).whereType<Map>();
    _records
      ..clear()
      ..addEntries(
        records.map(
          (record) => MapEntry(
            record['resource_id'].toString(),
            record.cast<String, dynamic>(),
          ),
        ),
      );
  }

  Map<String, dynamic> _merge(
    Map<String, dynamic> workspace,
    Map<String, dynamic> record,
  ) {
    final resource = Map<String, dynamic>.from(workspace['resource'] as Map);
    if (record['delisted'] == true) resource['moderation_state'] = 'delisted';
    return {
      ...workspace,
      'resource': resource,
      'copublication': record,
      'publications': [
        ...(workspace['publications'] as List? ?? []).where(
          (value) => value is Map && value['target'] != 'bandbbs',
        ),
        {
          'id': record['resource_id'],
          'target': 'bandbbs',
          'state':
              record['state'] == 'failed' || record['state'] == 'delete_failed'
              ? 'failed'
              : record['state'] == 'running'
              ? 'running'
              : record['state'] == 'active' &&
                    record['synced_commit']?.toString().isNotEmpty == true
              ? 'published'
              : 'pending',
          'error_message': record['error'],
          'config': record['config'],
        },
      ],
      'bindings': [
        ...(workspace['bindings'] as List? ?? []).where(
          (value) => value is! Map || value['provider'] != 'bandbbs',
        ),
        {
          'provider': 'bandbbs',
          'external_id': jsonEncode({
            for (final entry in (record['bindings'] as Map? ?? {}).entries)
              entry.key: (entry.value as Map)['resource_id'],
          }),
          'meta': record['config'],
        },
      ],
    };
  }

  Map<String, dynamic> _delisted(Map<String, dynamic> record) {
    final source = (record['source'] as Map? ?? {});
    final row = (source['entry'] as Map? ?? {});
    final revision = {
      'id': 'delisted',
      'number': 0,
      'name': record['name'],
      'state': 'delisted',
      'description': '',
      'summary': '',
    };
    return _merge({
      'resource': {
        'id': record['resource_id'],
        'slug': record['resource_id'],
        'draft_name': record['name'],
        'kind': row['restype'] == 'quick_app' ? 'quickapp' : row['restype'],
        'moderation_state': 'delisted',
      },
      'current_revision': revision,
      'revisions': [revision],
    }, record);
  }

  Future<Object?> execute(String method, Map<String, Object?> params) async {
    final id = params['resource']?.toString() ?? '';
    final githubOnly = params['githubOnly'] == true;
    switch (method) {
      case 'creator.grants':
        Map<String, dynamic> grants = {};
        try {
          if (!githubOnly && await sessions.sessionIfNeeded() != null) {
            grants = (await _request('GET', 'me/grants') as Map)
                .cast<String, dynamic>();
          }
        } catch (_) {}
        final account = await creator.account();
        final profile =
            (await creator.execute('creator.astrobox.profile', {})
                    as Map)['profile']
                as Map;
        return {
          ...grants,
          'github_login': account['login'] ?? '',
          'astrobox_creator_username': profile['username'] ?? '',
          'astrobox_creator_name':
              profile['displayName'] ?? profile['username'] ?? '',
          'github': account['login'] != null,
        };
      case 'creator.publicationOptions':
        try {
          return await _request('GET', 'copublications/options');
        } catch (_) {
          return <String, Object?>{};
        }
      case 'creator.list':
        final result = (await creator.execute(method, params) as Map)
            .cast<String, dynamic>();
        if (!githubOnly) {
          try {
            await _refreshRecords();
          } catch (_) {}
        }
        final values = <String, Map<String, dynamic>>{};
        for (final raw in result['resources'] as List) {
          final value = (raw as Map).cast<String, dynamic>();
          final resourceId = (value['resource'] as Map)['id'] as String;
          final record = _records[resourceId];
          values[resourceId] = record == null ? value : _merge(value, record);
        }
        for (final entry in _records.entries) {
          if (entry.value['delisted'] == true) {
            values[entry.key] = _delisted(entry.value);
          }
        }
        return {'resources': values.values.toList()};
      case 'creator.get':
        try {
          await _refreshRecords();
        } catch (_) {}
        final record = _records[id];
        if (record?['delisted'] == true) return _delisted(record!);
        final workspace = (await creator.execute(method, params) as Map)
            .cast<String, dynamic>();
        return record == null ? workspace : _merge(workspace, record);
      case 'creator.publish':
      case 'creator.submit':
        final workspace = (await creator.execute(method, params) as Map)
            .cast<String, dynamic>();
        final publishedId = (workspace['resource'] as Map)['id'].toString();
        final config = workspace['copublication_config'] as Map?;
        if (config == null) {
          if (await sessions.sessionIfNeeded() != null) {
            await _request(
              'POST',
              'copublications/${Uri.encodeComponent(publishedId)}/pause',
            );
          }
          return workspace;
        }
        try {
          final saved = await _request(
            'PUT',
            'copublications/${Uri.encodeComponent(publishedId)}',
            data: {
              'config': config,
              'submission_proof': workspace['copublication_proof'],
              'pull_request_number': workspace['copublication_pull_request'],
            },
          ) as Map;
          final record = saved.cast<String, dynamic>();
          _records[publishedId] = record;
          return _merge(workspace, record);
        } catch (error) {
          return {
            ...workspace,
            'copublication_error': error.toString(),
            'publications': [
              {
                'id': publishedId,
                'target': 'bandbbs',
                'state': 'failed',
                'error_message': error.toString(),
                'config': config,
              },
            ],
          };
        }
      case 'creator.pause':
        if (await sessions.sessionIfNeeded() != null) {
          return _request(
            'POST',
            'copublications/${Uri.encodeComponent(id)}/pause',
          );
        }
        return {'paused': true};
      case 'creator.unlink':
      case 'creator.deleteLinked':
        final value = await _request(
          method == 'creator.unlink' ? 'POST' : 'DELETE',
          'copublications/${Uri.encodeComponent(id)}${method == 'creator.unlink' ? '/unlink' : ''}',
        );
        final removed = _records.remove(id);
        if (removed?['delisted'] == true) {
          await creator.execute('creator.forget', {'resource': id});
        }
        return value;
      case 'creator.publication.retry':
        final resourceId = params['publication'].toString();
        await _refreshRecords();
        if (!_records.containsKey(resourceId)) {
          final workspace = (await creator.execute('creator.get', {
            'resource': resourceId,
          }) as Map).cast<String, dynamic>();
          final config = workspace['copublication_config'] as Map?;
          if (config == null) {
            throw StateError('Publication configuration is missing');
          }
          final record = await _request(
            'PUT',
            'copublications/${Uri.encodeComponent(resourceId)}',
            data: {
              'config': config,
              'submission_proof': workspace['copublication_proof'],
              'pull_request_number': workspace['copublication_pull_request'],
            },
          ) as Map;
          _records[resourceId] = record.cast<String, dynamic>();
          return record;
        }
        return _request(
          'POST',
          'copublications/${Uri.encodeComponent(resourceId)}/retry',
        );
      default:
        return creator.execute(method, params);
    }
  }
}
