import 'package:oronbox/src/device/xiaomi/protocol/canopus/canopus_package.dart';

import 'dart:math';

import 'package:pointycastle/export.dart'
    show
        PaddedBlockCipherImpl,
        PKCS7Padding,
        ECBBlockCipher,
        AESEngine,
        PaddedBlockCipherParameters,
        KeyParameter;
import 'package:oronbox/src/core/errors/coded_error.dart';
import 'package:flutter/foundation.dart' show compute, kIsWeb;
import 'package:oronbox/src/core/constants/oronbox_server.dart';

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:oronbox/src/core/services/oauth_credential_store.dart';
import 'package:oronbox/src/core/network/app_http_transport.dart';
import 'package:oronbox/src/core/network/github_cdn.dart';

import 'astrobox_submission_protocol.dart';
import 'creator_draft_storage.dart';

part 'astrobox_creator_workspace.dart';
part 'astrobox_creator_publishing.dart';
part 'astrobox_creator_reviews.dart';
part 'astrobox_creator_account.dart';

class AstroBoxCreatorClient {
  AstroBoxCreatorClient({Dio? dio, CreatorDraftStorage? storage})
    : _dio =
          dio ??
          createAppHttpTransport(
            githubCdn: () => GitHubCdn.auto,
            options: BaseOptions(
              connectTimeout: const Duration(seconds: 20),
              receiveTimeout: const Duration(minutes: 2),
              sendTimeout: const Duration(minutes: 2),
            ),
          ),
      _storage = storage == null
          ? createCreatorDraftStorage()
          : Future.value(storage);
  // OAuth App client IDs are public. The client secret stays on the server.
  static const _githubClientId = String.fromEnvironment(
    'ORONBOX_GITHUB_CLIENT_ID',
    defaultValue: 'Ov23liX6qvxEE4WZt74U',
  );
  static const _upstream = 'AstralSightStudios/AstroBox-Repo';
  static const _credentialKey = 'oronbox.astrobox-creator.github';
  static const _credentials = ProviderCredentialStore();
  final Dio _dio;
  final Future<CreatorDraftStorage> _storage;
  final _cancel = CancelToken();
  final _flows =
      <
        String,
        ({DateTime next, DateTime expires, int interval, String? deviceCode})
      >{};
  final _pollingGitHub = <String>{};
  int _astroEpoch = 0;
  int _githubEpoch = 0;
  Map<String, dynamic>? _astroAccount;
  Future<void>? _astroRefresh;
  Future<void>? _githubRefresh;
  final _astroFlows = <String, DateTime>{};
  final _catalog = <String, Map<String, dynamic>>{};
  String _catalogCommit = '';
  Future<void>? _catalogLoading;
  final _workspaces = <String, Map<String, dynamic>>{};

  Future<Map<String, dynamic>> account() async {
    final raw = await _credentials.read(key: _credentialKey);
    return raw == null
        ? <String, dynamic>{}
        : (jsonDecode(raw) as Map).cast<String, dynamic>();
  }

  Future<Map<String, dynamic>> startAuthorization({
    String method = 'device',
  }) async {
    final device = method == 'device';
    if (device && kIsWeb) {
      throw const AstroBoxCreatorError('github_device_flow_unavailable_web');
    }
    final value = device
        ? await _githubDeviceRequest('/login/device/code', {
            'scope': 'public_repo read:user offline_access',
          })
        : await _oauth('start', {'method': 'oauth'});
    if (value['error'] case final String error) throw StateError(error);
    final deviceCode = device ? value['device_code'] as String : null;
    final random = Random.secure();
    final code = device
        ? base64UrlEncode(List.generate(24, (_) => random.nextInt(256)))
        : value['flow_id'] as String;
    final interval = (value['interval'] as num?)?.toInt() ?? (device ? 5 : 2);
    final expiresIn = (value['expires_in'] as num).toInt();
    final now = DateTime.now();
    _flows.removeWhere((_, flow) => !now.isBefore(flow.expires));
    _flows[code] = (
      next: now.add(Duration(seconds: interval)),
      expires: now.add(Duration(seconds: expiresIn)),
      interval: interval,
      deviceCode: deviceCode,
    );
    return {
      'flow_id': code,
      'method': method,
      'expires_in': expiresIn,
      'authorization_url':
          value[device ? 'verification_uri' : 'authorization_url'],
      if (device) 'user_code': value['user_code'],
    };
  }

  Future<Map<String, dynamic>> pollAuthorization(String code) async {
    final flow = _flows[code];
    final now = DateTime.now();
    if (flow == null || !now.isBefore(flow.expires)) {
      _flows.remove(code);
      throw StateError('githubAuthorizationTimedOut');
    }
    if (now.isBefore(flow.next) || !_pollingGitHub.add(code)) {
      return {'state': 'pending'};
    }
    final deviceCode = flow.deviceCode;
    try {
      final value = deviceCode == null
          ? await _oauth('poll', {'flow_id': code})
          : await _githubDeviceRequest('/login/oauth/access_token', {
              'device_code': deviceCode,
              'grant_type': 'urn:ietf:params:oauth:grant-type:device_code',
            });
      if (!_flows.containsKey(code)) return {'state': 'cancelled'};
      final error = value['error'];
      if (error == 'authorization_pending' || error == 'slow_down') {
        final interval = error == 'slow_down'
            ? max(flow.interval + 5, (value['interval'] as num?)?.toInt() ?? 0)
            : flow.interval;
        _flows[code] = (
          next: DateTime.now().add(Duration(seconds: interval)),
          expires: flow.expires,
          interval: interval,
          deviceCode: deviceCode,
        );
        return {'state': 'pending'};
      }
      if (error != null) throw StateError(error.toString());
      if (deviceCode != null) {
        value.addAll(await _githubProfile(value));
      }
      if (!_flows.containsKey(code)) return {'state': 'cancelled'};
      await _saveGitHubCredentials({
        ...value,
        'method': deviceCode == null ? 'oauth' : 'device',
      });
      _flows.remove(code);
      _workspaces.clear();
      return {'state': 'connected'};
    } on DioException {
      rethrow;
    } catch (_) {
      _flows.remove(code);
      rethrow;
    } finally {
      _pollingGitHub.remove(code);
    }
  }

  Future<Map<String, dynamic>> _githubProfile(
    Map<String, dynamic> value,
  ) async {
    final token = value['access_token'] as String?;
    if (token == null || token.isEmpty) {
      throw StateError('githubAuthorizationFailed');
    }
    final profile = _jsonObject(await _gh('GET', '/user', token: token));
    return {'login': profile['login'] as String, 'id': profile['id'] as num};
  }

  Future<Map<String, dynamic>> _githubDeviceRequest(
    String path,
    Map<String, Object?> parameters,
  ) async {
    final response = await _dio.post<Object?>(
      'https://github.com$path',
      data: {'client_id': _githubClientId, ...parameters},
      cancelToken: _cancel,
      options: Options(
        headers: {'Accept': 'application/json'},
        contentType: Headers.formUrlEncodedContentType,
        receiveTimeout: const Duration(seconds: 30),
      ),
    );
    return _jsonObject(response.data);
  }

  Future<void> _saveGitHubCredentials(Map<String, dynamic> value) async {
    _githubEpoch++;
    _githubRefresh = null;
    final next = {
      ...value,
      'token': value['access_token'] ?? value['token'],
      if (value['expires_in'] is num)
        'expires_at': DateTime.now()
            .add(Duration(seconds: (value['expires_in'] as num).toInt()))
            .millisecondsSinceEpoch,
    };
    if (next['token'] is! String || (next['token'] as String).isEmpty) {
      throw StateError('githubAuthorizationRequired');
    }
    await _credentials.write(key: _credentialKey, value: jsonEncode(next));
  }

  Future<void> _refreshGitHubCredentials({String? expectedToken}) async {
    final epoch = _githubEpoch;
    final stored = await _credentials.read(key: _credentialKey);
    if (epoch != _githubEpoch || stored == null) {
      throw StateError('githubAuthorizationRequired');
    }
    final old = _jsonObject(jsonDecode(stored));
    if (expectedToken != null && old['token'] != expectedToken) {
      throw StateError('githubAuthorizationRequired');
    }
    final refresh = old['refresh_token'];
    if (refresh == null) throw StateError('githubAuthorizationRequired');
    final device = old['method'] == 'device';
    final response = device
        ? await _githubDeviceRequest('/login/oauth/access_token', {
            'grant_type': 'refresh_token',
            'refresh_token': refresh,
          })
        : await _oauth('refresh', {
            'refresh_token': refresh,
            'method': 'oauth',
          });
    final value = Map<String, dynamic>.from(response);
    if (value['error'] != null) {
      if (value['error'] == 'bad_refresh_token' && epoch == _githubEpoch) {
        await _credentials.compareAndWrite(
          key: _credentialKey,
          expected: stored,
          value: null,
        );
      }
      throw StateError('githubAuthorizationRequired');
    }
    if (device) value.addAll(await _githubProfile(value));
    final next = <String, dynamic>{
      ...old,
      ...value,
      'token': value['access_token'] ?? value['token'] ?? old['token'],
      if (value['expires_in'] is num)
        'expires_at': DateTime.now()
            .add(Duration(seconds: (value['expires_in'] as num).toInt()))
            .millisecondsSinceEpoch,
    };
    if (epoch != _githubEpoch ||
        !await _credentials.compareAndWrite(
          key: _credentialKey,
          expected: stored,
          value: jsonEncode(next),
        )) {
      throw StateError('githubAuthorizationRequired');
    }
  }

  Future<void> _invalidateGitHubToken(String token, int epoch) async {
    final stored = await _credentials.read(key: _credentialKey);
    if (epoch != _githubEpoch ||
        stored == null ||
        _jsonObject(jsonDecode(stored))['token'] != token) {
      return;
    }
    if (await _credentials.compareAndWrite(
          key: _credentialKey,
          expected: stored,
          value: null,
        ) &&
        epoch == _githubEpoch) {
      _githubEpoch++;
      _githubRefresh = null;
      _flows.clear();
      _workspaces.clear();
    }
  }

  Future<void> disconnect() async {
    _githubEpoch++;
    _githubRefresh = null;
    await _credentials.delete(key: _credentialKey);
    _flows.clear();
    _workspaces.clear();
  }

  Future<Map<String, dynamic>> _oauth(
    String action,
    Map<String, Object?> data,
  ) async {
    final response = await _dio.post<Object?>(
      '$oronBoxServerBaseUrl/api/v1/oauth/github/client/$action',
      data: data,
      cancelToken: _cancel,
      options: Options(
        receiveTimeout: const Duration(seconds: 30),
        contentType: Headers.formUrlEncodedContentType,
      ),
    );
    return _jsonObject(response.data);
  }

  Future<Object?> _gh(
    String method,
    String path, {
    Object? data,
    String? token,
  }) async {
    final epoch = _githubEpoch;
    final credentials = await account();
    if (epoch != _githubEpoch) throw StateError('githubAuthorizationRequired');
    final expires = credentials['expires_at'] as num?;
    if (token == null &&
        expires != null &&
        DateTime.now().millisecondsSinceEpoch >= expires.toInt() - 30000) {
      await (_githubRefresh ??=
          _refreshGitHubCredentials(
            expectedToken: credentials['token']?.toString(),
          ).whenComplete(() {
            if (epoch == _githubEpoch) _githubRefresh = null;
          }));
    }
    final secret = token ?? (await account())['token']?.toString();
    if (epoch != _githubEpoch || secret == null || secret.isEmpty) {
      throw StateError('githubAuthorizationRequired');
    }
    Future<Response<Object?>> request(String access) {
      if (epoch != _githubEpoch) {
        throw StateError('githubAuthorizationRequired');
      }
      return _dio.request<Object?>(
        'https://api.github.com$path',
        data: data,
        cancelToken: _cancel,
        options: Options(
          method: method,
          headers: {
            'Accept': 'application/vnd.github+json',
            'X-GitHub-Api-Version': '2022-11-28',
            'Authorization': 'Bearer $access',
          },
        ),
      );
    }

    late Response<Object?> response;
    try {
      response = await request(secret);
    } on DioException catch (error) {
      if (epoch != _githubEpoch) {
        throw StateError('githubAuthorizationRequired');
      }
      if (error.response?.statusCode != 401 || token != null) rethrow;
      final current = await account();
      if (epoch != _githubEpoch) {
        throw StateError('githubAuthorizationRequired');
      }
      if (current['token'] != secret) {
        if (credentials['login'] == null ||
            current['login'] != credentials['login']) {
          throw StateError('githubAuthorizationRequired');
        }
      } else {
        final refresh = current['refresh_token'];
        if (refresh == null || refresh.toString().isEmpty) {
          await _invalidateGitHubToken(secret, epoch);
          throw StateError('githubAuthorizationRequired');
        }
        await (_githubRefresh ??=
            _refreshGitHubCredentials(expectedToken: secret).whenComplete(() {
              if (epoch == _githubEpoch) _githubRefresh = null;
            }));
      }
      final retryToken = (await account())['token']?.toString();
      if (epoch != _githubEpoch || retryToken == null || retryToken.isEmpty) {
        throw StateError('githubAuthorizationRequired');
      }
      try {
        response = await request(retryToken);
      } on DioException catch (retryError) {
        if (epoch != _githubEpoch) {
          throw StateError('githubAuthorizationRequired');
        }
        if (retryError.response?.statusCode == 401) {
          await _invalidateGitHubToken(retryToken, epoch);
          throw StateError('githubAuthorizationRequired');
        }
        rethrow;
      }
    }
    if (epoch != _githubEpoch) throw StateError('githubAuthorizationRequired');
    return response.data;
  }

  Future<void> _loadCatalog() => _catalogLoading ??= _fetchCatalog()
      .whenComplete(() => _catalogLoading = null);
  Future<void> _fetchCatalog() async {
    final head =
        await _gh('GET', '/repos/$_upstream/git/ref/heads/main') as Map;
    final commit = (head['object'] as Map)['sha'] as String;
    final content = await _gh(
      'GET',
      '/repos/$_upstream/contents/index_v2.csv?ref=$commit',
    ) as Map;
    final csv = utf8.decode(
      base64Decode(
        (content['content'] as String).replaceAll(RegExp(r'\s'), '').trim(),
      ),
    );
    final lines = const LineSplitter().convert(csv);
    final columns = lines.first.split(',');
    final next = <String, Map<String, dynamic>>{};
    for (final line in lines.skip(1)) {
      final values = line.split(',');
      if (values.length < columns.length) continue;
      final row = <String, dynamic>{
        for (var i = 0; i < columns.length; i++)
          columns[i].trim(): values[i].trim(),
      };
      if (row['id'] != null && row['id'] != '<placeholder>') {
        next[row['id'] as String] = row;
      }
    }
    _catalog
      ..clear()
      ..addAll(next);
    _catalogCommit = commit;
  }

  Future<Object?> execute(String method, Map<String, Object?> params) async {
    final id = params['resource']?.toString() ?? '';
    switch (method) {
      case 'creator.github.start':
        return startAuthorization(
          method: params['method']?.toString() ?? 'device',
        );
      case 'creator.github.cancel':
        final flow = params['flowId'].toString();
        final removed = _flows.remove(flow);
        if (removed != null && removed.deviceCode == null) {
          await _oauth('cancel', {'flow_id': flow});
        }
        return {'cancelled': true};
      case 'creator.github.status':
        return pollAuthorization(params['flowId'] as String);
      case 'creator.github.disconnect':
        await disconnect();
        return {'disconnected': true};
      case 'creator.github.repos':
        final rows = await _gh(
          'GET',
          '/user/repos?affiliation=owner&per_page=100&sort=pushed',
        ) as List;
        return rows
            .whereType<Map>()
            .where((repo) => repo['private'] != true)
            .map(
              (repo) => {
                'name': repo['name']?.toString() ?? '',
                'private': repo['private'] == true,
                'default_branch': repo['default_branch']?.toString() ?? 'main',
              },
            )
            .where((repo) => (repo['name'] as String).isNotEmpty)
            .toList();
      case 'creator.github.repo':
        final login = (await account())['login']?.toString() ?? '';
        final name = params['name']?.toString().trim() ?? '';
        if (login.isEmpty || name.isEmpty) {
          throw ArgumentError('Repository owner and name are required');
        }
        final value = await _gh(
          'GET',
          '/repos/${Uri.encodeComponent(login)}/${Uri.encodeComponent(name)}',
        ) as Map;
        if ((value['owner'] as Map?)?['login'] != login) {
          throw StateError('Selected repository is not owned by this account');
        }
        return {
          'owner': login,
          'name': value['name']?.toString() ?? name,
          'default_branch': value['default_branch']?.toString() ?? 'main',
        };
      case 'creator.github.createRepo':
        final name = params['name']?.toString().trim() ?? '';
        if (name.isEmpty) throw ArgumentError('Repository name is required');
        final value = await _gh(
          'POST',
          '/user/repos',
          data: {
            'name': name,
            'description': params['description']?.toString() ?? '',
            'private': false,
            'auto_init': true,
          },
        ) as Map;
        final login = (await account())['login']?.toString() ?? '';
        return {
          'owner': (value['owner'] as Map?)?['login']?.toString() ?? login,
          'name': value['name']?.toString() ?? name,
          'default_branch': value['default_branch']?.toString() ?? 'main',
        };
      case 'creator.astrobox.start':
        return _astroStart();
      case 'creator.astrobox.login':
        return _astroLogin(params);
      case 'creator.overview':
        return _overview(params);
      case 'creator.inbox.list':
        return _creatorInbox(params);
      case 'creator.inbox.unread':
        return _creatorUnread();
      case 'creator.inbox.read':
        return _astroRequest(
          'POST',
          '/inbox/${Uri.encodeComponent(params['message'] as String)}/read',
        );
      case 'creator.inbox.delete':
        return _astroRequest(
          'DELETE',
          '/inbox/${Uri.encodeComponent(params['message'] as String)}',
        );
      case 'creator.astrobox.profile':
        return _astroProfile();
      case 'creator.astrobox.disconnect':
        _astroEpoch++;
        _astroRefresh = null;
        _astroFlows.clear();
        await _credentials.delete(key: _AstroBoxCreatorAccount.accountKey);
        _astroAccount = {};
        return {'disconnected': true};
      case 'creator.catalog':
        await _loadCatalog();
        return _catalog.values.toList();
      case 'creator.list':
        return _list();
      case 'creator.get':
        return _workspace(id);
      case 'creator.create':
        return _create(params);
      case 'creator.draft':
        return _saveBundle(id, base64Decode(params['bundle'] as String));
      case 'creator.upload':
        return _publish(
          id,
          base64Decode(params['bundle'] as String),
          submit: false,
        );
      case 'creator.submit':
        return _submitPrepared(id);
      case 'creator.publish':
        return _publish(id, base64Decode(params['bundle'] as String));
      case 'creator.blob':
        return {
          'bytes': base64Encode(
            await blob(
              id,
              params['sha256']?.toString() ?? params['sha']?.toString() ?? '',
            ),
          ),
        };
      case 'creator.devices':
        return _devices();
      case 'creator.reviews':
        return _reviews();
      case 'creator.review':
        return _review(params['review'].toString());
      case 'creator.review.astrobox':
        return _reviewInfo(params['review'].toString());
      case 'creator.review.astrobox.comments':
        return _reviewTimeline(params['review'].toString());
      case 'creator.review.astrobox.comment.create':
        return _gh(
          'POST',
          '/repos/$_upstream/issues/${params['review']}/comments',
          data: {'body': params['body']},
        );
      case 'creator.review.astrobox.comment.update':
        return _gh(
          'PATCH',
          '/repos/$_upstream/issues/comments/${params['comment']}',
          data: {'body': params['body']},
        );
      case 'creator.review.astrobox.comment.delete':
        await _gh(
          'DELETE',
          '/repos/$_upstream/issues/comments/${params['comment']}',
        );
        return {'deleted': true};
      case 'creator.review.astrobox.reopen':
        return _gh(
          'PATCH',
          '/repos/$_upstream/pulls/${params['review']}',
          data: {'state': 'open'},
        );
      case 'creator.forget':
        await creatorStorageTransaction(await _storage, () async {
          await (await _storage).remove(await _workspaceKey(id));
          await _collectAssets();
        });
        _workspaces.remove(id);
        return {'removed': true};
      case 'creator.delete':
        return _delete(id);
      default:
        throw UnsupportedError(method);
    }
  }

  Future<void> close() async {
    _cancel.cancel('Creator client closed');
    await (await _storage).close();
  }
}
