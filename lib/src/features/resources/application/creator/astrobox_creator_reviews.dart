part of 'astrobox_creator_client.dart';

extension _AstroBoxCreatorReviews on AstroBoxCreatorClient {
  Future<Map<String, dynamic>> _creatorInbox(
    Map<String, Object?> params,
  ) async {
    var cursor = params['cursor']?.toString() ?? '';
    final seen = <String>{cursor};
    while (true) {
      final query = Uri(
        queryParameters: {
          'limit': '20',
          if (cursor.isNotEmpty) 'cursor': cursor,
          if (params['onlyUnread'] == true) 'onlyUnread': 'true',
        },
      ).query;
      final body = _jsonObject(await _astroRequest('GET', '/inbox?$query'));
      final items = (body['items'] as List? ?? const [])
          .whereType<Map>()
          .where((item) => item['kind'] == 'cc-notice')
          .toList();
      final next = body['nextCursor']?.toString() ?? '';
      if (items.isNotEmpty || body['hasMore'] != true) {
        return {...body, 'items': items};
      }
      if (next.isEmpty || !seen.add(next)) {
        throw const FormatException('Invalid inbox pagination');
      }
      cursor = next;
    }
  }

  Future<Map<String, dynamic>> _creatorUnread() async {
    var count = 0;
    var cursor = '';
    final seen = <String>{};
    do {
      final page = await _creatorInbox({
        'onlyUnread': true,
        if (cursor.isNotEmpty) 'cursor': cursor,
      });
      count += (page['items'] as List)
          .whereType<Map>()
          .where((item) => item['readAt'] == null)
          .length;
      if (page['hasMore'] != true) return {'count': count};
      cursor = page['nextCursor']?.toString() ?? '';
      if (cursor.isEmpty || !seen.add(cursor)) {
        throw const FormatException('Invalid inbox pagination');
      }
    } while (true);
  }

  Future<List<Map<String, dynamic>>> _submissionRows(Map pr) async {
    final head = pr['head'] as Map;
    final repo = (head['repo'] as Map?)?['full_name'];
    if (repo == null) return [];
    final rows = <Map<String, dynamic>>[];
    for (var page = 1; ; page++) {
      final files = await _gh(
        'GET',
        '/repos/${AstroBoxCreatorClient._upstream}/pulls/${pr['number']}/files?per_page=100&page=$page',
      ) as List;
      for (final file in files.whereType<Map>()) {
        final path = file['filename'].toString();
        if (!path.startsWith('tmp/') ||
            !path.endsWith('/resource.csv') ||
            file['status'] == 'removed') {
          continue;
        }
        final content = await _gh(
          'GET',
          '/repos/$repo/contents/$path?ref=${head['sha']}',
        ) as Map;
        final csv = utf8.decode(
          base64Decode(
            (content['content'] as String).replaceAll(RegExp(r'\s'), ''),
          ),
        );
        rows.addAll(parseAstroBoxCatalog(csv));
      }
      if (files.length < 100) break;
    }
    return rows;
  }

  Future<Map<String, dynamic>> _reviews() async {
    final login = (await account())['login'];
    if (login == null) return {'items': <Object?>[]};
    final result = <Map<String, dynamic>>[];
    await _loadCatalog();
    for (var page = 1; ; page++) {
      final rows = await _gh(
        'GET',
        '/repos/${AstroBoxCreatorClient._upstream}/pulls?state=all&per_page=100&page=$page',
      ) as List;
      for (final pr in rows.whereType<Map>()) {
        if ((pr['user'] as Map?)?['login'] != login) continue;
        for (final entry in await _submissionRows(pr)) {
          final published =
              pr['merged_at'] != null &&
              await _catalogIncludesSubmission(entry);
          result.add({
            'id': pr['number'].toString(),
            'review_type': 'astrobox',
            'resource_id': entry['id'],
            'resource_name': entry['name'],
            'resource_kind': entry['restype'] == 'quick_app'
                ? 'quickapp'
                : entry['restype'],
            'state': pr['merged_at'] != null
                ? published
                      ? 'published'
                      : 'approved'
                : pr['state'] == 'open'
                ? 'reviewing'
                : 'rejected',
            'publication_state': pr['merged_at'] != null
                ? published
                      ? 'published'
                      : 'approved'
                : 'reviewing',
            'updated_at': pr['updated_at'],
            'external_url': pr['html_url'],
          });
        }
      }
      if (rows.length < 100) break;
    }
    return {'items': result};
  }

  Future<Map<String, dynamic>> _review(String number) async {
    final pr = await _gh(
      'GET',
      '/repos/${AstroBoxCreatorClient._upstream}/pulls/$number',
    ) as Map;
    final entries = await _submissionRows(pr);
    if (entries.isEmpty) {
      throw StateError('Submission does not contain a resource');
    }
    await _loadCatalog();
    final published =
        pr['merged_at'] != null &&
        await _catalogIncludesSubmission(entries.first);
    final value = _summary(entries.first);
    value['review_type'] = 'astrobox';
    value['review'] = {
      'id': number,
      'resource_id': entries.first['id'],
      'resource_name': entries.first['name'],
      'review_type': 'astrobox',
      'state': pr['merged_at'] != null
          ? 'approved'
          : pr['state'] == 'open'
          ? 'reviewing'
          : 'rejected',
      'note': pr['body'] ?? '',
    };
    value['publications'] = [
      {
        'id': number,
        'target': 'astrobox',
        'state': published
            ? 'published'
            : pr['merged_at'] != null
            ? 'approved'
            : 'reviewing',
        'status_detail': {'pull_request_number': int.parse(number)},
      },
    ];
    value['active_astrobox_submission'] = {
      'pull_request_number': int.parse(number),
      'external_url': pr['html_url'],
      'state': pr['state'],
    };
    return value;
  }

  Future<Map<String, dynamic>> _reviewInfo(String number) async {
    final pr = await _gh(
      'GET',
      '/repos/${AstroBoxCreatorClient._upstream}/pulls/$number',
    ) as Map;
    final login = (await account())['login'];
    final own = (pr['user'] as Map?)?['login'] == login;
    return {
      'pull_request': pr,
      'capabilities': {
        'can_update_submission': own && pr['state'] == 'open',
        'can_reopen_submission':
            own && pr['state'] == 'closed' && pr['merged_at'] == null,
      },
    };
  }

  Future<Map<String, dynamic>> _reviewTimeline(String number) async {
    final login = (await account())['login'];
    final items = <Map<String, dynamic>>[];
    for (final kind in ['comment', 'review']) {
      final endpoint = kind == 'comment'
          ? 'issues/$number/comments'
          : 'pulls/$number/reviews';
      for (var page = 1; ; page++) {
        final values = await _gh(
          'GET',
          '/repos/${AstroBoxCreatorClient._upstream}/$endpoint?per_page=100&page=$page',
        ) as List;
        for (final raw in values.whereType<Map>()) {
          if (raw['state'] == 'PENDING') continue;
          final user = raw['user'] as Map? ?? {};
          items.add({
            ...raw.cast<String, dynamic>(),
            'type': kind,
            'is_author': user['login'] == login,
            'user': user['login'],
            'avatar_url': user['avatar_url'],
            'created_at': kind == 'review'
                ? raw['submitted_at']
                : raw['created_at'],
          });
        }
        if (values.length < 100) break;
      }
    }
    items.sort(
      (a, b) => (a['created_at']?.toString() ?? '').compareTo(
        b['created_at']?.toString() ?? '',
      ),
    );
    final review = deriveAstroBoxReview(
      items
          .where(
            (value) =>
                value['is_author'] == true ||
                const {
                  'OWNER',
                  'MEMBER',
                  'COLLABORATOR',
                }.contains(value['author_association']),
          )
          .map((value) => value['body']?.toString() ?? ''),
    );
    return {'items': items, ...review};
  }
}
