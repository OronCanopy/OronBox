part of 'astrobox_creator_client.dart';

extension _AstroBoxCreatorWorkspace on AstroBoxCreatorClient {
  Future<String> _workspaceKey(String id) async =>
      'workspace/${(await account())['login']}/$id';
  Future<Map<String, dynamic>?> _saved(String id) async {
    final body = await (await _storage).read(await _workspaceKey(id));
    return body == null
        ? null
        : (jsonDecode(utf8.decode(body)) as Map).cast<String, dynamic>();
  }

  Future<void> _save(Map<String, dynamic> value) async {
    final id = (value['resource'] as Map)['id'] as String;
    await (await _storage).write(
      await _workspaceKey(id),
      Uint8List.fromList(utf8.encode(jsonEncode(value))),
    );
    _workspaces[id] = value;
  }

  Future<Map<String, dynamic>> _list() async {
    final login = (await account())['login']?.toString() ?? '';
    if (login.isEmpty) return {'resources': <Object?>[]};
    await _loadCatalog();
    final resources = <String, Map<String, dynamic>>{};
    final owned = _catalog.values
        .where((row) => row['repo_owner'] == login)
        .toList();
    // Bound concurrent manifest requests when an author has many resources.
    for (var offset = 0; offset < owned.length; offset += 4) {
      final loaded = await Future.wait(
        owned.skip(offset).take(4).map((row) async {
          final id = row['id'] as String;
          final saved = await _saved(id);
          try {
            return saved != null &&
                    (saved['local_draft'] == true ||
                        saved['pull_request_number'] != null)
                ? await _reconcile(saved, row)
                : await _workspace(id);
          } catch (_) {
            if (_cancel.isCancelled) rethrow;
            return {...saved ?? _summary(row), 'metadata_unavailable': true};
          }
        }),
      );
      for (final value in loaded) {
        resources[(value['resource'] as Map)['id'] as String] = value;
      }
    }
    for (final key in await (await _storage).keys()) {
      if (!key.startsWith('workspace/$login/')) continue;
      final body = await (await _storage).read(key);
      if (body == null) continue;
      final value = (jsonDecode(utf8.decode(body)) as Map)
          .cast<String, dynamic>();
      final id = (value['resource'] as Map)['id'] as String;
      if (!resources.containsKey(id) && value['pull_request_number'] != null) {
        final pr = await _gh(
          'GET',
          '/repos/${AstroBoxCreatorClient._upstream}/pulls/${value['pull_request_number']}',
        ) as Map;
        final submitted =
            (value['catalog_entry'] as Map?)?.cast<String, dynamic>() ??
            const <String, dynamic>{};
        if (pr['merged_at'] != null &&
            await _catalogIncludesSubmission(submitted)) {
          await (await _storage).remove(key);
          _workspaces.remove(id);
          continue;
        }
      }
      if (value['local_draft'] == true ||
          value['pull_request_number'] != null) {
        resources.putIfAbsent(id, () => value);
      }
    }
    return {'resources': resources.values.toList()};
  }

  Map<String, dynamic> _summary(Map<String, dynamic> row) {
    final id = row['id'];
    final revision = {
      'id': row['repo_commit_hash'],
      'number': 0,
      'name': row['name'],
      'description': '',
      'summary': '',
      'state': 'published',
      'description_format': 'markdown',
      'paid_type': row['paid_type'],
    };
    return {
      'resource': {
        'id': id,
        'slug': id,
        'kind': row['restype'] == 'quick_app' ? 'quickapp' : row['restype'],
        'draft_name': row['name'],
        'moderation_state': 'visible',
      },
      'current_revision': revision,
      'revisions': [revision],
      'catalog_entry': row,
      'source_manifest': <String, dynamic>{},
      'asset_urls': <String, dynamic>{},
      'bindings': [
        {
          'provider': 'astrobox',
          'external_id': id,
          'meta': {
            'repo_owner': row['repo_owner'],
            'repo_name': row['repo_name'],
            'tags': row['tags'],
            'paid_type': row['paid_type'],
          },
        },
      ],
    };
  }

  Future<Map<String, dynamic>> _workspace(String id) async {
    final local = await _saved(id);
    if (local?['local_draft'] == true) return local!;
    if (local?['pull_request_number'] != null) {
      final reconciled = await _reconcile(local!, _catalog[id]);
      if (reconciled['pull_request_number'] != null) return reconciled;
    }
    if (_catalog.isEmpty) await _loadCatalog();
    final row = _catalog[id];
    if (row == null) {
      if (local != null) return local;
      throw StateError('Resource not found');
    }
    final cached = _workspaces[id];
    if (cached != null &&
        cached['local_draft'] != true &&
        cached['pull_request_number'] == null &&
        (cached['catalog_entry'] as Map?)?['repo_commit_hash'] ==
            row['repo_commit_hash']) {
      return cached;
    }
    final base =
        'https://raw.githubusercontent.com/${row['repo_owner']}/${row['repo_name']}/${row['repo_commit_hash']}/';
    final response = await _dio.get<Object?>(
      '$base${id.startsWith('LegacyItem') ? 'manifest.json' : 'manifest_v2.json'}',
      cancelToken: _cancel,
    );
    final manifest = _jsonObject(response.data);
    final result = _summary(row);
    final item = (manifest['item'] as Map).cast<String, dynamic>();
    final revision = (result['revisions'] as List).first as Map;
    final authors = item['author'];
    if (authors is List && authors.firstOrNull is Map) {
      final primary = (authors.first as Map);
      final binding = (result['bindings'] as List).first as Map;
      binding['meta'] = <String, dynamic>{
        ...Map<String, dynamic>.from(binding['meta'] as Map),
        'author': primary['name'],
        'bind_ab_account': primary['bindABAccount'] == true,
      };
    }
    revision['name'] = item['name'] ?? row['name'];
    revision['description'] = item['description'] ?? '';
    final purchase = (manifest['links'] as List? ?? [])
        .whereType<Map>()
        .where(
          (link) => const {
            '购买链接',
            '购买完整版',
            'purchase full version',
          }.contains(link['title']?.toString().trim().toLowerCase()),
        )
        .firstOrNull;
    if (purchase != null) revision['purchase_link'] = purchase['url'];

    final urls = <String, String>{};
    String asset(String file) {
      final endpoint = Uri.parse(base).resolve(file).toString();
      final key = 'url:${sha256.convert(utf8.encode(endpoint))}';
      urls[key] = endpoint;
      return key;
    }

    final media = <Map<String, dynamic>>[];
    for (final role in ['icon', 'cover']) {
      final file = (item[role] ?? row[role])?.toString() ?? '';
      if (file.isNotEmpty) {
        media.add({'id': role, 'role': role, 'sha256': asset(file)});
      }
    }
    final previews = (item['preview'] as List? ?? []);
    for (var i = 0; i < previews.length; i++) {
      media.add({
        'id': 'preview-$i',
        'role': 'preview',
        'position': i,
        'sha256': asset(previews[i].toString()),
      });
    }
    final artifacts = <Map<String, dynamic>>[];
    final downloads = (manifest['downloads'] as Map? ?? {})
        .cast<String, dynamic>();
    final byPath = <String, Map<String, dynamic>>{};
    for (final entry in downloads.entries) {
      final download = (entry.value as Map).cast<String, dynamic>();
      final file = download['file_name']?.toString() ?? '';
      if (file.isEmpty) continue;
      final key = asset(download['url']?.toString() ?? file);
      final fileId = "$key:${download['version'] ?? ''}";
      final artifact = byPath.putIfAbsent(
        fileId,
        () => {
          'id': fileId,
          'sha256': key,
          'original_name': file.split('/').last,
          'package_id': '',
          'package_version': download['version'],
          'updatelogs': download['updatelogs'] ?? [],
          'device_ids': <String>[],
          'analysis': {
            'kind': row['restype'],
            'version_code': download['versionCode'],
          },
        },
      );
      (artifact['device_ids'] as List).add(entry.key);
    }
    artifacts.addAll(byPath.values);
    result.addAll({
      'source_manifest': manifest,
      'asset_urls': urls,
      'media': media,
      'artifacts': artifacts,
      'links': manifest['links'] ?? [],
      'local_draft': false,
      if (local?['copublication_pull_request'] != null) ...{
        'copublication_pull_request': local!['copublication_pull_request'],
        'copublication_proof': local['copublication_proof'],
        'copublication_config': local['copublication_config'],
      },
    });
    await _save(result);
    return result;
  }

  Future<Map<String, dynamic>> _create(Map<String, Object?> params) async {
    final login = (await account())['login'];
    if (login == null) throw StateError('githubAuthorizationRequired');
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final row = {
      'id': id,
      'name': params['name']?.toString() ?? '',
      'restype': params['kind'] == 'quickapp'
          ? 'quick_app'
          : params['kind'] ?? 'quick_app',
      'repo_owner': params['repo_owner']?.toString() ?? login,
      'repo_name': params['repo_name']?.toString() ?? 'astrobox-resource-$id',
      'repo_commit_hash': '',
      'icon': '',
      'cover': '',
      'tags': '',
      'device_vendors': 'xiaomi',
      'devices': '',
      'paid_type': '',
    };
    final value = _summary(row);
    value['local_draft'] = true;
    value['new_resource'] = true;
    final revision = (value['revisions'] as List).first as Map;
    revision['state'] = 'draft';
    revision['publication_plan'] = [
      {
        'target': 'astrobox',
        'config': {'repo_name': row['repo_name']},
      },
    ];
    await _save(value);
    return value;
  }

  Future<Uint8List> blob(String id, String key) async {
    final storage = await _storage;
    final local = await storage.read('asset/$key');
    if (local != null) return local;
    final workspace = await _workspace(id);
    final url = (workspace['asset_urls'] as Map?)?[key]?.toString();
    if (url == null) throw StateError('Creator asset not found');
    final response = await _dio.get<List<int>>(
      url,
      cancelToken: _cancel,
      options: Options(responseType: ResponseType.bytes),
    );
    final bytes = Uint8List.fromList(response.data!);
    await storage.write('asset/$key', bytes);
    return bytes;
  }

  Future<Map<String, dynamic>> _saveBundle(String id, Uint8List bytes) async =>
      creatorStorageTransaction(
        await _storage,
        () => _saveBundleLocked(id, bytes),
      );

  Future<Map<String, dynamic>> _saveBundleLocked(
    String id,
    Uint8List bytes,
  ) async {
    final workspace = await _workspace(id);
    final archive = ZipDecoder().decodeBytes(bytes, verify: true);
    final files = <String, Uint8List>{
      for (final entry in archive)
        if (entry.isFile)
          entry.name: Uint8List.fromList(entry.content as List<int>),
    };
    final bundle = _jsonObject(utf8.decode(files['manifest.json']!));
    final storage = await _storage;
    for (final entry in files.entries) {
      final key = sha256.convert(entry.value).toString();
      await storage.write('asset/$key', entry.value);
    }
    final revision = <String, dynamic>{
      'id': 'draft',
      'number': 0,
      ...bundle,
      'state': 'draft',
      'publication_plan': bundle['publications'] ?? [],
    };
    final media = <Map<String, dynamic>>[];
    for (final entry in (bundle['media'] as Map? ?? {}).entries) {
      final values = entry.value is List ? entry.value as List : [entry.value];
      for (var i = 0; i < values.length; i++) {
        final value = (values[i] as Map).cast<String, dynamic>();
        media.add({
          'id': '${entry.key}-$i',
          'role': entry.key == 'previews' ? 'preview' : entry.key,
          'position': i,
          ...value,
        });
      }
    }
    final next = <String, dynamic>{
      ...workspace,
      'current_revision': revision,
      'revisions': [revision],
      'media': media,
      'artifacts': bundle['artifacts'] ?? [],
      'links': bundle['links'] ?? [],
      'draft_bundle': bundle,
      'local_draft': true,
    };
    if (bundle['extensions'] is Map) {
      next['source_manifest'] = {
        ...(workspace['source_manifest'] as Map? ?? {}).cast<String, dynamic>(),
        'ext': bundle['extensions'],
      };
    }
    next.remove('prepared_submission');
    final plaintextHashes = (bundle['artifacts'] as List? ?? [])
        .whereType<Map>()
        .map((item) => item['sha256'])
        .toSet();
    next['encrypted_assets'] = {
      for (final entry in (workspace['encrypted_assets'] as Map? ?? {}).entries)
        if (plaintextHashes.contains(entry.key)) entry.key: entry.value,
    };
    await _save(next);
    await _collectAssets();
    return next;
  }

  Future<void> _collectAssets() async {
    final storage = await _storage;
    final keys = await storage.keys();
    final referenced = <String>{};
    void visit(Object? value) {
      if (value is Map) {
        for (final entry in value.entries) {
          visit(entry.key);
          visit(entry.value);
        }
      } else if (value is List) {
        for (final item in value) {
          visit(item);
        }
      } else if (value is String && RegExp(r'^[a-f0-9]{64}$').hasMatch(value)) {
        referenced.add(value);
      }
    }

    for (final key in keys.where((key) => key.startsWith('workspace/'))) {
      final bytes = await storage.read(key);
      if (bytes != null) visit(jsonDecode(utf8.decode(bytes)));
    }
    for (final key in keys.where((key) => key.startsWith('asset/'))) {
      if (!referenced.contains(key.substring(6))) await storage.remove(key);
    }
  }

  Future<Map<String, dynamic>> _devices() async {
    final response = await _dio.get<Object?>(
      'https://raw.githubusercontent.com/${AstroBoxCreatorClient._upstream}/main/devices_v2.json',
      cancelToken: _cancel,
    );
    final root = _jsonObject(response.data);
    final devices = <String, Map<String, dynamic>>{};
    for (final vendor in root.entries) {
      if (vendor.value is! Map) continue;
      for (final raw in (vendor.value as Map).values) {
        if (raw is! Map || raw['id'] == null) continue;
        final id = raw['id'].toString();
        devices[id] = {
          'id': id,
          'codename': id,
          'display_name': raw['name'],
          'name': raw['name'],
          'platform': vendor.key == 'xiaomi' ? 'vela_os' : vendor.key,
          'astrobox_id': id,
          'vendor': vendor.key,
        };
      }
    }
    return {'devices': devices.values.toList()};
  }

  Future<bool> _includesSubmission(
    Map<String, dynamic> row,
    Map<String, dynamic> submitted,
  ) async {
    if (row['repo_owner'] != submitted['repo_owner'] ||
        row['repo_name'] != submitted['repo_name']) {
      return false;
    }
    final before = submitted['repo_commit_hash'],
        after = row['repo_commit_hash'];
    if (before == after) return true;
    if (before == null || after == null) return false;
    final result = await _gh(
      'GET',
      '/repos/${row['repo_owner']}/${row['repo_name']}/compare/$before...$after',
    ) as Map;
    return const {'ahead', 'identical'}.contains(result['status']);
  }

  Future<bool> _catalogIncludesSubmission(
    Map<String, dynamic> submitted,
  ) async {
    if (_catalog.isEmpty) await _loadCatalog();
    final row = _catalog[submitted['id']?.toString()];
    if (row == null) return false;
    return _includesSubmission(row, submitted);
  }

  Future<Map<String, dynamic>> _reconcile(
    Map<String, dynamic> value,
    Map<String, dynamic>? row,
  ) async {
    final number = value['pull_request_number'];
    if (number == null) return value;
    final pr = await _gh(
      'GET',
      '/repos/${AstroBoxCreatorClient._upstream}/pulls/$number',
    ) as Map;
    final next = <String, dynamic>{...value};
    final submitted =
        (value['catalog_entry'] as Map?)?.cast<String, dynamic>() ??
        const <String, dynamic>{};
    if (pr['merged_at'] != null &&
        row != null &&
        await _includesSubmission(row, submitted)) {
      next.remove('pull_request_number');
      next.remove('submission_branch');
      next.remove('active_astrobox_submission');
      next.remove('review');
      next.remove('original_catalog_id');
      for (final raw in next['revisions'] as List? ?? []) {
        if (next['local_draft'] != true) (raw as Map)['state'] = 'published';
      }
    } else {
      next['review'] = {
        'id': number.toString(),
        'review_type': 'astrobox',
        'state': pr['state'] == 'open'
            ? 'reviewing'
            : pr['merged_at'] != null
            ? 'approved'
            : 'rejected',
        'note': pr['body'] ?? '',
      };
      next['active_astrobox_submission'] = {
        'pull_request_number': number,
        'external_url': pr['html_url'],
        'state': pr['state'],
      };
    }
    await _save(next);
    return next;
  }
}

Map<String, dynamic> _jsonObject(Object? value) =>
    (value is String ? jsonDecode(value) : value as Map)
        .cast<String, dynamic>();
