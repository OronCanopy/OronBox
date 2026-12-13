part of 'astrobox_creator_client.dart';

extension _AstroBoxCreatorPublishing on AstroBoxCreatorClient {
  Future<String> _commit(
    String repository,
    String branch,
    Map<String, Uint8List> files, {
    required String message,
  }) async {
    final head = await _gh(
      'GET',
      '/repos/$repository/git/ref/heads/${Uri.encodeComponent(branch)}',
    ) as Map;
    final parent = (head['object'] as Map)['sha'] as String;
    final commit =
        await _gh('GET', '/repos/$repository/git/commits/$parent') as Map;
    final tree = <Map<String, dynamic>>[];
    for (final file in files.entries) {
      final blob = await _gh(
        'POST',
        '/repos/$repository/git/blobs',
        data: {'encoding': 'base64', 'content': base64Encode(file.value)},
      ) as Map;
      tree.add({
        'path': file.key,
        'mode': '100644',
        'type': 'blob',
        'sha': blob['sha'],
      });
    }
    final nextTree = await _gh(
      'POST',
      '/repos/$repository/git/trees',
      data: {'base_tree': (commit['tree'] as Map)['sha'], 'tree': tree},
    ) as Map;
    final next = await _gh(
      'POST',
      '/repos/$repository/git/commits',
      data: {
        'message': message,
        'tree': nextTree['sha'],
        'parents': [parent],
      },
    ) as Map;
    await _gh(
      'PATCH',
      '/repos/$repository/git/refs/heads/${Uri.encodeComponent(branch)}',
      data: {'sha': next['sha'], 'force': false},
    );
    return next['sha'] as String;
  }

  Future<Map<String, dynamic>> _publish(
    String id,
    Uint8List bytes, {
    bool submit = true,
  }) async {
    final workspace = await _saveBundle(id, bytes);
    final bundle = (workspace['draft_bundle'] as Map).cast<String, dynamic>();
    final original = (workspace['source_manifest'] as Map? ?? {})
        .cast<String, dynamic>();
    final oldRow = (workspace['catalog_entry'] as Map).cast<String, dynamic>();
    final plans = (bundle['publications'] as List? ?? []).whereType<Map>();
    final plan = plans
        .where((entry) => entry['target'] == 'astrobox')
        .firstOrNull;
    final config = (plan?['config'] as Map? ?? {}).cast<String, dynamic>();
    final login = (await account())['login'] as String;
    final itemId = config['item_id']?.toString().trim().isNotEmpty == true
        ? config['item_id'].toString().trim()
        : id;
    final repoName = config['repo_name']?.toString().trim().isNotEmpty == true
        ? config['repo_name'].toString().trim()
        : oldRow['repo_name'].toString();
    await _loadCatalog();
    final repository = '$login/$repoName';
    Map repo;
    var createdRepository = false;
    try {
      repo = await _gh('GET', '/repos/$repository') as Map;
    } on DioException catch (error) {
      if (error.response?.statusCode != 404) rethrow;
      repo = await _gh(
        'POST',
        '/user/repos',
        data: {
          'name': repoName,
          'description': bundle['name'],
          'private': false,
          'auto_init': true,
        },
      ) as Map;
      createdRepository = true;
    }
    final branch = repo['default_branch'] as String;
    if (!createdRepository) {
      for (final path in ['manifest_v2.json', 'manifest.json']) {
        try {
          final existing = _jsonObject(
            await _gh(
              'GET',
              '/repos/$repository/contents/$path?ref=${Uri.encodeComponent(branch)}',
            ),
          );
          final bytes = base64Decode(
            (existing['content'] as String).replaceAll(RegExp(r'\s'), ''),
          );
          final manifest = _jsonObject(utf8.decode(bytes));
          final existingId = (manifest['item'] as Map?)?['id']?.toString();
          if (existingId == null ||
              (existingId != itemId && _catalog.containsKey(existingId))) {
            throw StateError('creator_repository_contains_another_resource');
          }
        } on DioException catch (error) {
          if (error.response?.statusCode != 404) rethrow;
        }
      }
    }
    final files = <String, Uint8List>{};
    for (final entry in (bundle['extension_assets'] as Map? ?? {}).entries) {
      files[entry.key.toString()] = await blob(id, entry.value.toString());
    }
    final encrypt = bundle['encrypt_downloads'] == true;
    Map<String, dynamic>? authorProfile;
    if (encrypt) {
      authorProfile = _jsonObject(await _astroRequest('GET', '/auth/api/me'));
      if (authorProfile['username']?.toString().isNotEmpty != true) {
        throw const AstroBoxCreatorError('astrobox_creator_login_required');
      }
    }
    final encryption = <String, Map<String, dynamic>>{};

    final media = (bundle['media'] as Map? ?? {}).cast<String, dynamic>();
    Future<String> addMedia(Map value, String path) async {
      files[path] = await blob(id, value['sha256'].toString());
      return path;
    }

    final oldItem = (original['item'] as Map? ?? {}).cast<String, dynamic>();
    final icon = media['icon'] is Map
        ? await addMedia(media['icon'] as Map, 'media/icon.webp')
        : oldItem['icon']?.toString() ?? '';
    final cover = media['cover'] is Map
        ? await addMedia(media['cover'] as Map, 'media/cover.webp')
        : oldItem['cover']?.toString() ?? icon;
    final previews = <String>[];
    for (final entry in (media['previews'] as List? ?? []).indexed) {
      previews.add(
        await addMedia(entry.$2 as Map, 'media/preview-${entry.$1}.webp'),
      );
    }
    final downloads = <String, dynamic>{};
    final devices = <String>{};
    for (final raw in bundle['artifacts'] as List? ?? []) {
      final artifact = (raw as Map).cast<String, dynamic>();
      final key = artifact['sha256'].toString();
      final existing = key.startsWith('url:');
      var data = existing ? null : await blob(id, key);
      final canopus = data != null && bundle['kind'] == 'canopus'
          ? CanopusPackageParser.downloadMetadata(data)
          : null;
      final encrypted = encrypt && data != null
          ? await _encryptPackage(data, resourceId: id)
          : null;
      if (encrypted != null) data = encrypted['bytes'] as Uint8List;
      final path = existing
          ? null
          : 'downloads/${key.substring(0, 12)}-${artifact['original_name']}';
      if (path != null) files[path] = data!;
      for (final device in artifact['device_ids'] as List? ?? []) {
        final code = device.toString();
        devices.add(code);
        if (encrypted != null) {
          encryption[code] = {
            'hash': encrypted['hash'],
            'key': encrypted['key'],
          };
        }
        final previous = (original['downloads'] as Map?)?[code];
        if (existing && previous is! Map) {
          throw StateError('The selected device requires an uploaded package');
        }
        downloads[code] = {
          if (previous is Map) ...previous.cast<String, dynamic>(),
          if (!existing) ...{'url': null, 'file_name': path},
          if (canopus != null) 'canopus': canopus,
          'version': artifact['package_version']?.toString() ?? '',
          if (artifact.containsKey('updatelogs'))
            'updatelogs': artifact['updatelogs'],
          if (data != null) 'sha256': sha256.convert(data).toString(),
          if (artifact['version_code'] != null)
            'versionCode': artifact['version_code'],
        };
      }
    }
    final oldAuthors = (oldItem['author'] as List? ?? [])
        .whereType<Map>()
        .toList();
    final authors = <Map>[
      if (encrypt)
        {'name': authorProfile!['username'].toString(), 'bindABAccount': true}
      else if (config['author']?.toString().trim().isNotEmpty == true)
        {
          'name': config['author'],
          'bindABAccount': config['bind_ab_account'] == true,
        }
      else if (oldAuthors.isNotEmpty)
        oldAuthors.first
      else
        {'name': login, 'bindABAccount': false},
      ...oldAuthors.skip(1),
    ];
    final type = bundle['kind'] == 'quickapp' ? 'quick_app' : bundle['kind'];
    final manifest = <String, dynamic>{
      ...original,
      'item': {
        ...oldItem,
        'id': itemId,
        'name': bundle['name'],
        'restype': type,
        'description': bundle['description'],
        'icon': icon,
        'cover': cover,
        'preview': previews,
        'paid_type': bundle['paid_type'],
        'author': authors,
      },
      'downloads': downloads,
      'links': [
        ...(bundle['links'] as List? ?? original['links'] as List? ?? []).where(
          (link) =>
              bundle['purchase_link'] == null ||
              link is! Map ||
              !const {
                '购买链接',
                '购买完整版',
                'purchase full version',
              }.contains(link['title']?.toString().trim().toLowerCase()),
        ),
        if (bundle['purchase_link']?.toString().isNotEmpty == true)
          {
            'title': 'Purchase full version',
            'url': bundle['purchase_link'],
            'icon': '',
          },
      ],
      'ext': {
        ...(original['ext'] as Map? ?? {}).cast<String, dynamic>(),
        if (encrypt) 'enableAstroBoxCreatorFeatures': true,
      },
    };
    files[itemId.startsWith('LegacyItem')
        ? 'manifest.json'
        : 'manifest_v2.json'] = Uint8List.fromList(
      utf8.encode('${const JsonEncoder.withIndent('  ').convert(manifest)}\n'),
    );
    final commit = await _commit(
      repository,
      branch,
      files,
      message: 'Update resource ${bundle['name']}',
    );
    for (final entry in encryption.entries) {
      await _astroRequest(
        'POST',
        '/resource/submit_crypto_info',
        data: {
          'id': itemId,
          'deviceId': entry.key,
          ...entry.value,
          'repoOwner': login,
          'repoName': repoName,
          'commitSha': commit,
        },
      );
    }
    final tags = config['tags'] is List
        ? (config['tags'] as List).join(';')
        : oldRow['tags']?.toString() ?? '';
    final row = <String, dynamic>{
      'id': itemId,
      'name': bundle['name'],
      'restype': type,
      'repo_owner': login,
      'repo_name': repoName,
      'repo_commit_hash': commit.substring(0, 7),
      'icon': icon,
      'cover': cover,
      'tags': tags,
      'device_vendors': 'xiaomi',
      'devices': devices.join(';'),
      'paid_type': bundle['paid_type'],
    };
    await _loadCatalog();
    final published =
        _catalog[id] ?? _catalog[workspace['original_catalog_id']];
    if (published != null) workspace['original_catalog_id'] = published['id'];
    final request = astroBoxSubmissionRequest(
      mode: published == null ? 'create' : 'edit',
      original: published,
      catalogCommit: _catalogCommit,
    );
    workspace['prepared_submission'] = {
      'row': row,
      'request': request,
      'manifest': manifest,
      'body': config['pr_body']?.toString() ?? 'Submitted from OronBox',
    };
    await _save(workspace);
    if (!submit) return workspace;
    return _submitPrepared(id);
  }

  Future<Map<String, dynamic>> _submitPrepared(String id) async {
    final workspace = await _saved(id);
    if (workspace == null || workspace['prepared_submission'] is! Map) {
      throw StateError('Upload resource files before submitting');
    }
    final prepared = (workspace['prepared_submission'] as Map)
        .cast<String, dynamic>();
    final row = (prepared['row'] as Map).cast<String, dynamic>();
    final request = (prepared['request'] as Map).cast<String, dynamic>();
    final manifest = (prepared['manifest'] as Map).cast<String, dynamic>();
    final bundle = workspace['draft_bundle'] as Map;
    final bandPlan = (bundle['publications'] as List? ?? const [])
        .whereType<Map>()
        .where((plan) => plan['target'] == 'bandbbs')
        .firstOrNull;
    if (bandPlan != null) {
      final random = Random.secure();
      final proof =
          workspace['copublication_proof'] as String? ??
          base64UrlEncode(List.generate(32, (_) => random.nextInt(256)));
      workspace['copublication_proof'] = proof;
      request['copublication_proof_sha256'] = sha256
          .convert(utf8.encode(proof))
          .toString();
      await _save(workspace);
    }
    final itemId = row['id'].toString();
    final login = (await account())['login'].toString();
    final repoName = row['repo_name'];
    final tags = row['tags'];
    final authors = ((manifest['item'] as Map)['author'] as List).cast<Map>();
    final pr = await _submit(
      row,
      request,
      workspace,
      body: prepared['body']?.toString() ?? 'Submitted from OronBox',
    );
    workspace.remove('prepared_submission');
    workspace['local_draft'] = false;
    workspace['pull_request_number'] = pr['number'];
    if (request['copublication_proof_sha256'] != null) {
      workspace['copublication_pull_request'] = pr['number'];
      workspace['copublication_config'] = {
        ...(bandPlan!['config'] as Map).cast<String, dynamic>(),
        if (bundle['purchase_link'] != null)
          'purchase_link': bundle['purchase_link'],
      };
    } else {
      workspace.remove('copublication_pull_request');
      workspace.remove('copublication_proof');
      workspace.remove('copublication_config');
    }
    workspace['submission_branch'] = pr['head']['ref'];
    workspace['catalog_entry'] = row;
    if (itemId != id) {
      final resource = Map<String, dynamic>.from(workspace['resource'] as Map);
      resource['id'] = itemId;
      resource['slug'] = itemId;
      workspace['resource'] = resource;
    }
    workspace['bindings'] = [
      ...(workspace['bindings'] as List? ?? []).where(
        (value) => value is Map && value['provider'] != 'astrobox',
      ),
      {
        'provider': 'astrobox',
        'external_id': itemId,
        'meta': {
          'repo_owner': login,
          'repo_name': repoName,
          'tags': tags,
          'paid_type': row['paid_type'],
          'author': authors.first['name'],
          'bind_ab_account': authors.first['bindABAccount'] == true,
        },
      },
    ];

    workspace['source_manifest'] = manifest;
    final revision = (workspace['revisions'] as List).first as Map;
    revision['state'] = 'submitted';
    workspace['publications'] = [
      {
        'id': pr['number'].toString(),
        'target': 'astrobox',
        'state': 'reviewing',
        'status_detail': {
          'pull_request_number': pr['number'],
          'external_url': pr['html_url'],
        },
      },
    ];
    workspace['review'] = {
      'id': pr['number'].toString(),
      'state': 'reviewing',
      'note': '',
    };
    workspace['active_astrobox_submission'] = {
      'pull_request_number': pr['number'],
      'external_url': pr['html_url'],
      'state': 'open',
    };
    await _save(workspace);
    if (itemId != id) {
      await (await _storage).remove(await _workspaceKey(id));
      _workspaces.remove(id);
    }
    return workspace;
  }

  Future<String> _ensureFork(String upstream) async {
    final login = (await account())['login'] as String;
    final fork = '$login/${upstream.split('/').last}';
    try {
      await _gh('GET', '/repos/$fork');
    } on DioException catch (error) {
      if (error.response?.statusCode != 404) rethrow;
      await _gh(
        'POST',
        '/repos/$upstream/forks',
        data: {'default_branch_only': false},
      );
    }
    Map? repository;
    for (var attempt = 0; attempt < 20; attempt++) {
      try {
        repository = await _gh('GET', '/repos/$fork') as Map;
        break;
      } on DioException catch (error) {
        if (error.response?.statusCode != 404) rethrow;
        await Future<void>.delayed(const Duration(seconds: 1));
      }
    }
    if (repository == null ||
        (repository['parent'] as Map?)?['full_name'] != upstream) {
      throw StateError('The catalog repository is not an AstroBox fork');
    }
    return fork;
  }

  Future<Map<String, dynamic>> _submit(
    Map<String, dynamic> row,
    Map<String, dynamic> request,
    Map<String, dynamic> workspace, {
    String body = 'Submitted from OronBox',
  }) async {
    final login = (await account())['login'] as String;
    final fork = await _ensureFork(AstroBoxCreatorClient._upstream);
    final oldNumber = workspace['pull_request_number'];
    final old = oldNumber == null
        ? null
        : await _gh(
            'GET',
            '/repos/${AstroBoxCreatorClient._upstream}/pulls/$oldNumber',
          ) as Map;
    final oldBranch = old?['state'] == 'open'
        ? workspace['submission_branch']?.toString()
        : null;
    final branch = oldBranch ?? 'abcc/${DateTime.now().microsecondsSinceEpoch}';
    if (oldBranch == null) {
      await _gh(
        'POST',
        '/repos/$fork/git/refs',
        data: {'ref': 'refs/heads/$branch', 'sha': _catalogCommit},
      );
    }
    final mode = request['mode'];
    final folder = mode == 'delete'
        ? 'tmp/$login/del-${row['id']}-${DateTime.now().millisecondsSinceEpoch}'
        : 'tmp/$login/${row['repo_name']}';
    final csv =
        '${astroBoxCatalogColumns.join(',')}\n${astroBoxCatalogRow(row)}\n';
    await _commit(fork, branch, {
      '$folder/resource.csv': Uint8List.fromList(utf8.encode(csv)),
      '$folder/request.json': Uint8List.fromList(
        utf8.encode('${const JsonEncoder.withIndent('  ').convert(request)}\n'),
      ),
    }, message: 'Submit resource ${row['name']}');
    final title =
        '[ABCC] ${mode == 'delete'
            ? 'Delete resource'
            : mode == 'edit'
            ? 'Update resource'
            : 'Add new resource'}: ${row['name']}';
    if (oldNumber != null) {
      if (old?['state'] == 'open') {
        return (await _gh(
          'PATCH',
          '/repos/${AstroBoxCreatorClient._upstream}/pulls/$oldNumber',
          data: {'title': title, 'body': body},
        )) as Map<String, dynamic>;
      }
    }
    return (await _gh(
      'POST',
      '/repos/${AstroBoxCreatorClient._upstream}/pulls',
      data: {
        'title': title,
        'head': '$login:$branch',
        'base': 'main',
        'body': body,
      },
    )) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> _delete(String id) async {
    await _loadCatalog();
    final workspace = await _saved(id);
    final number = workspace?['pull_request_number'];
    if (number != null) {
      final pr = await _gh(
        'GET',
        '/repos/${AstroBoxCreatorClient._upstream}/pulls/$number',
      ) as Map;
      if (pr['state'] == 'open') {
        await _gh(
          'PATCH',
          '/repos/${AstroBoxCreatorClient._upstream}/pulls/$number',
          data: {'state': 'closed'},
        );
      }
    }
    final row = _catalog[id] ?? _catalog[workspace?['original_catalog_id']];
    if (row == null) {
      await (await _storage).remove(await _workspaceKey(id));
      _workspaces.remove(id);
      return {'deleted': id};
    }
    final current = workspace ?? await _workspace(id);
    final fresh = <String, dynamic>{...current}
      ..remove('pull_request_number')
      ..remove('submission_branch');
    final pr = await _submit(
      row,
      astroBoxSubmissionRequest(
        mode: 'delete',
        original: row,
        catalogCommit: _catalogCommit,
      ),
      fresh,
    );
    fresh.addAll({
      'pull_request_number': pr['number'],
      'submission_branch': pr['head']['ref'],
      'submission_mode': 'delete',
    });
    fresh['review'] = {
      'id': pr['number'].toString(),
      'review_type': 'astrobox',
      'state': 'reviewing',
    };
    await _save(fresh);
    return {
      'requested': true,
      'pull_request_number': pr['number'],
      'external_url': pr['html_url'],
      'astrobox_removal_pr': pr['html_url'],
    };
  }
}
