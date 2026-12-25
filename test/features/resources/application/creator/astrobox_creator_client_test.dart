import 'package:oronbox/src/core/services/oauth_credential_store.dart';

import '../../../../support/test_credential_files.dart';

import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:pointycastle/export.dart';
import 'package:oronbox/src/features/resources/domain/creator_workspace.dart';

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/features/resources/application/creator/astrobox_creator_client.dart';
import 'package:oronbox/src/features/resources/application/creator/astrobox_submission_protocol.dart';
import 'package:oronbox/src/features/resources/application/creator/creator_draft_storage.dart';

class _Storage implements CreatorDraftStorage {
  final files = <String, Uint8List>{};
  @override
  Future<Uint8List?> read(String key) async => files[key];
  @override
  Future<void> write(String key, Uint8List bytes) async {
    files[key] = bytes;
  }

  @override
  Future<void> remove(String key) async {
    files.remove(key);
  }

  @override
  Future<List<String>> keys() async => files.keys.toList();
  @override
  Future<void> close() async {}
}

void main() {
  setUp(useTestCredentialFiles);
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory credentialRoot;
  setUp(() async {
    credentialRoot = await Directory.systemTemp.createTemp(
      'oron-creator-test-',
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => credentialRoot.path,
        );
  });
  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          null,
        );
    await credentialRoot.delete(recursive: true);
  });
  for (final provider in ['astrobox', 'github']) {
    for (final switchAccount in [false, true]) {
      test(
        '$provider stale refresh cannot undo logout or account switch ($switchAccount)',
        () async {
          final key =
              'oronbox.astrobox-creator.${provider == 'github' ? 'github' : 'account'}';
          FlutterSecureStorage.setMockInitialValues({
            key: jsonEncode(
              provider == 'github'
                  ? {
                      'login': 'old',
                      'token': 'old',
                      'refresh_token': 'refresh',
                      'method': 'device',
                      'expires_at': 0,
                    }
                  : {'token': 'old', 'refreshToken': 'refresh'},
            ),
          });
          final started = Completer<void>();
          late RequestOptions refreshRequest;
          late RequestInterceptorHandler refreshHandler;
          final dio = Dio()
            ..interceptors.add(
              InterceptorsWrapper(
                onRequest: (request, handler) {
                  if (request.uri.path == '/auth/refresh_token' ||
                      request.uri.path == '/login/oauth/access_token') {
                    refreshRequest = request;
                    refreshHandler = handler;
                    started.complete();
                    return;
                  }
                  if (request.uri.path == '/user') {
                    handler.resolve(
                      Response(
                        requestOptions: request,
                        data: {'login': 'old', 'id': 1},
                      ),
                    );
                    return;
                  }
                  handler.reject(
                    DioException(
                      requestOptions: request,
                      response: Response(
                        requestOptions: request,
                        statusCode: 401,
                      ),
                    ),
                  );
                },
              ),
            );
          final client = AstroBoxCreatorClient(dio: dio, storage: _Storage());
          addTearDown(client.close);
          final pending = client.execute(
            provider == 'github' ? 'creator.list' : 'creator.inbox.unread',
            {},
          );
          final failed = expectLater(pending, throwsA(anything));
          await started.future;
          if (provider == 'github') {
            await client.disconnect();
          } else {
            await client.execute('creator.astrobox.disconnect', {});
          }
          const secure = ProviderCredentialStore();
          final replacement = jsonEncode({
            'token': 'new-account',
            'login': 'new',
          });
          if (switchAccount) await secure.write(key: key, value: replacement);
          refreshHandler.resolve(
            Response(
              requestOptions: refreshRequest,
              data: provider == 'github'
                  ? {
                      'access_token': 'stale',
                      'refresh_token': 'stale-refresh',
                      'expires_in': 3600,
                    }
                  : {'token': 'stale', 'refreshToken': 'stale-refresh'},
            ),
          );
          await failed;
          expect(
            await secure.read(key: key),
            switchAccount ? replacement : isNull,
          );
        },
      );
    }
  }
  for (final provider in ['astrobox', 'github']) {
    for (final success in [false, true]) {
      test('$provider rejects stale ordinary responses after switch ($success)', () async {
        final key =
            'oronbox.astrobox-creator.${provider == 'github' ? 'github' : 'account'}';
        FlutterSecureStorage.setMockInitialValues({
          key: jsonEncode({'token': 'old', 'login': 'old'}),
        });
        final started = Completer<void>();
        late RequestInterceptorHandler waiting;
        late RequestOptions request;
        var requests = 0;
        final dio = Dio()
          ..interceptors.add(
            InterceptorsWrapper(
              onRequest: (options, handler) {
                requests++;
                if (requests == 1) {
                  waiting = handler;
                  request = options;
                  started.complete();
                } else {
                  handler.resolve(Response(requestOptions: options, data: {}));
                }
              },
            ),
          );
        final client = AstroBoxCreatorClient(dio: dio, storage: _Storage());
        addTearDown(client.close);
        final failed = expectLater(
          client.execute(
            provider == 'github' ? 'creator.list' : 'creator.inbox.unread',
            {},
          ),
          throwsA(anything),
        );
        await started.future;
        if (provider == 'github') {
          await client.disconnect();
        } else {
          await client.execute('creator.astrobox.disconnect', {});
        }
        const secure = ProviderCredentialStore();
        final replacement = jsonEncode({
          'token': 'new',
          'login': 'new',
          'refresh_token': 'new-refresh',
          'refreshToken': 'new-refresh',
        });
        await secure.write(key: key, value: replacement);
        if (success) {
          waiting.resolve(Response(requestOptions: request, data: {}));
        } else {
          waiting.reject(
            DioException(
              requestOptions: request,
              response: Response(
                requestOptions: request,
                statusCode: provider == 'github' ? 401 : 403,
              ),
            ),
          );
        }
        await failed;
        expect(await secure.read(key: key), replacement);
        expect(requests, 1);
      });
    }
  }
  test(
    'review unread count excludes other kinds and follows all pages',
    () async {
      FlutterSecureStorage.setMockInitialValues({
        'oronbox.astrobox-creator.account': jsonEncode({'token': 'token'}),
      });
      final requests = <RequestOptions>[];
      final dio = Dio()
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (request, handler) {
              requests.add(request);
              expect(request.uri.path, '/inbox');
              expect(request.uri.queryParameters['onlyUnread'], 'true');
              final first = request.uri.queryParameters['cursor'] == null;
              handler.resolve(
                Response(
                  requestOptions: request,
                  data: {
                    'items': first
                        ? [
                            {'id': 'comment', 'kind': 'comment-reply'},
                            {'id': 'review-one', 'kind': 'cc-notice'},
                          ]
                        : [
                            {'id': 'review-two', 'kind': 'cc-notice'},
                          ],
                    'hasMore': first,
                    'nextCursor': first ? 'page-two' : null,
                  },
                ),
              );
            },
          ),
        );
      final client = AstroBoxCreatorClient(dio: dio, storage: _Storage());
      addTearDown(client.close);
      expect(await client.execute('creator.inbox.unread', {}), {'count': 2});
      expect(requests.length, 2);
    },
  );
  for (final provider in ['astrobox', 'github']) {
    test(
      '$provider concurrent late unauthorized response reuses refreshed credentials',
      () async {
        final github = provider == 'github';
        FlutterSecureStorage.setMockInitialValues({
          'oronbox.astrobox-creator.${github ? 'github' : 'account'}':
              jsonEncode({
                'token': 'old',
                'login': 'author',
                'refreshToken': 'refresh',
                'refresh_token': 'refresh',
                'method': 'device',
              }),
        });
        final waiting = <(RequestOptions, RequestInterceptorHandler)>[];
        final ready = Completer<void>();
        var refreshes = 0;
        final dio = Dio()
          ..interceptors.add(
            InterceptorsWrapper(
              onRequest: (request, handler) {
                if (request.uri.path == '/auth/refresh_token' ||
                    request.uri.path == '/login/oauth/access_token') {
                  refreshes++;
                  handler.resolve(
                    Response(
                      requestOptions: request,
                      data: github
                          ? {'access_token': 'fresh', 'refresh_token': 'next'}
                          : {'token': 'fresh', 'refreshToken': 'next'},
                    ),
                  );
                } else if (request.uri.path == '/user') {
                  handler.resolve(
                    Response(
                      requestOptions: request,
                      data: {'login': 'author', 'id': 1},
                    ),
                  );
                } else if (request.headers[github
                        ? 'Authorization'
                        : 'X-ASTROBOX-TOKEN'] ==
                    (github ? 'Bearer old' : 'old')) {
                  waiting.add((request, handler));
                  if (waiting.length == 2) ready.complete();
                } else {
                  handler.resolve(
                    Response(
                      requestOptions: request,
                      data: github ? [] : {'items': [], 'hasMore': false},
                    ),
                  );
                }
              },
            ),
          );
        final client = AstroBoxCreatorClient(dio: dio, storage: _Storage());
        addTearDown(client.close);
        final method = github ? 'creator.github.repos' : 'creator.inbox.list';
        final first = client.execute(method, {});
        final second = client.execute(method, {});
        await ready.future;
        void reject(int index) => waiting[index].$2.reject(
          DioException(
            requestOptions: waiting[index].$1,
            response: Response(
              requestOptions: waiting[index].$1,
              statusCode: github ? 401 : 403,
            ),
          ),
        );
        reject(0);
        // Filesystem scheduling does not guarantee request arrival order.
        // Finish the rejected request before releasing the stale second response.
        await Future.any([first, second]);
        reject(1);
        await Future.wait([first, second]);
        expect(refreshes, 1);
      },
    );
  }
  test('one failed manifest retains healthy resources and local drafts and can retry', () async {
    FlutterSecureStorage.setMockInitialValues({
      'oronbox.astrobox-creator.github': jsonEncode({
        'token': 'test',
        'login': 'author',
      }),
    });
    final storage = _Storage();
    storage.files['workspace/author/draft'] = Uint8List.fromList(
      utf8.encode(
        jsonEncode({
          'resource': {'id': 'draft'},
          'local_draft': true,
        }),
      ),
    );
    var broken = true;
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) {
            Object data;
            if (request.path.contains('/git/ref/')) {
              data = {
                'object': {'sha': 'head'},
              };
            } else if (request.path.contains('/contents/')) {
              final rows = ['healthy', 'broken'].map(
                (id) => <String, String>{
                  'id': id,
                  'name': id,
                  'repo_owner': 'author',
                  'repo_name': id,
                  'repo_commit_hash': 'commit',
                  'restype': 'quick_app',
                },
              );
              data = {
                'content': base64Encode(
                  utf8.encode(
                    '${astroBoxCatalogColumns.join(',')}\n${rows.map((row) => astroBoxCatalogColumns.map((key) => row[key] ?? '').join(',')).join('\n')}',
                  ),
                ),
              };
            } else if (broken && request.path.contains('/broken/')) {
              handler.reject(DioException(requestOptions: request));
              return;
            } else {
              data = {
                'item': {'name': 'Loaded', 'description': 'Description'},
                'downloads': {},
              };
            }
            handler.resolve(Response(requestOptions: request, data: data));
          },
        ),
      );
    final client = AstroBoxCreatorClient(dio: dio, storage: storage);
    addTearDown(client.close);
    final response = await client.execute('creator.list', {}) as Map;
    final resources = (response['resources'] as List).cast<Map>();
    expect(resources.map((item) => item['resource']['id']), [
      'healthy',
      'broken',
      'draft',
    ]);
    expect(resources[1]['metadata_unavailable'], true);
    broken = false;
    final retried =
        await client.execute('creator.get', {'resource': 'broken'}) as Map;
    expect(retried['metadata_unavailable'], isNot(true));
    expect(retried['source_manifest']['item']['name'], 'Loaded');
  });
  test('published catalog resources expose manifest metadata and open details', () async {
    FlutterSecureStorage.setMockInitialValues({
      'oronbox.astrobox-creator.github': jsonEncode({
        'login': 'author',
        'token': 'test',
      }),
    });
    final row = <String, String>{
      'id': 'existing',
      'name': 'Catalog name',
      'restype': 'quick_app',
      'repo_owner': 'author',
      'repo_name': 'resource',
      'repo_commit_hash': 'commit',
    };
    final manifest = {
      'item': {
        'name': 'Manifest name',
        'description': 'Resource description',
        'icon': 'icon.png',
        'author': [
          {'name': 'Author', 'bindABAccount': true},
        ],
      },
      'downloads': {
        'device': {'file_name': 'app.rpk', 'version': '1.0'},
      },
    };
    var manifestRequests = 0;
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) {
            final Object data;
            if (request.path.contains('/git/ref/')) {
              data = {
                'object': {'sha': 'head'},
              };
            } else if (request.path.contains('/contents/')) {
              final csv =
                  '${astroBoxCatalogColumns.join(',')}\n${astroBoxCatalogColumns.map((key) => row[key] ?? '').join(',')}\n';
              data = {'content': base64Encode(utf8.encode(csv))};
            } else {
              manifestRequests++;
              data = manifest;
            }
            handler.resolve(Response(requestOptions: request, data: data));
          },
        ),
      );
    final client = AstroBoxCreatorClient(dio: dio, storage: _Storage());
    addTearDown(client.close);
    final listing = await client.execute('creator.list', {}) as Map;
    final resource = CreatorWorkspace.fromJson(
      Map<String, Object?>.from((listing['resources'] as List).single as Map),
    );
    expect(resource.latestRevision?.description, 'Resource description');
    expect(resource.media, hasLength(1));
    expect(resource.artifacts, hasLength(1));
    final detail =
        await client.execute('creator.get', {'resource': 'existing'}) as Map;
    expect((detail['source_manifest'] as Map)['item']['name'], 'Manifest name');
    expect(manifestRequests, 1);
  });
  test(
    'overview 403 refreshes once and shares the new token with inbox',
    () async {
      FlutterSecureStorage.setMockInitialValues({
        'oronbox.astrobox-creator.account': jsonEncode({
          'token': 'expired',
          'refreshToken': 'refresh',
        }),
      });
      var refreshes = 0;
      var overviewRequests = 0;
      final dio = Dio()
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (request, handler) {
              final path = request.uri.path;
              Object data;
              if (path == '/auth/refresh_token') {
                refreshes++;
                data = {'token': 'fresh', 'refreshToken': 'next'};
              } else if (path == '/dashboard/api/creator-console/home') {
                overviewRequests++;
                if (request.headers['X-ASTROBOX-TOKEN'] == 'expired') {
                  handler.reject(
                    DioException(
                      requestOptions: request,
                      response: Response(
                        requestOptions: request,
                        statusCode: 403,
                      ),
                    ),
                  );
                  return;
                }
                data = {
                  'overview': {'todayDownloads': 7},
                };
              } else if (path == '/analysis/api/creator-console/resources') {
                data = <Object>[];
              } else if (path == '/inbox') {
                expect(request.headers['X-ASTROBOX-TOKEN'], 'fresh');
                data = {
                  'items': List.generate(
                    3,
                    (i) => {'id': '$i', 'kind': 'cc-notice'},
                  ),
                  'hasMore': false,
                };
              } else {
                handler.reject(DioException(requestOptions: request));
                return;
              }
              handler.resolve(Response(requestOptions: request, data: data));
            },
          ),
        );
      final client = AstroBoxCreatorClient(dio: dio, storage: _Storage());
      addTearDown(client.close);
      final overview = await client.execute('creator.overview', {}) as Map;
      expect(overview['overview']['todayDownloads'], 7);
      expect(await client.execute('creator.inbox.unread', {}), {'count': 3});
      expect(refreshes, 1);
      expect(overviewRequests, 2);
    },
  );
  test(
    'creator inbox skips unrelated pages and uses AstroBox for read and delete',
    () async {
      FlutterSecureStorage.setMockInitialValues({
        'oronbox.astrobox-creator.account': jsonEncode({'token': 'astro-test'}),
      });
      final requests = <RequestOptions>[];
      final dio = Dio()
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (request, handler) {
              requests.add(request);
              expect(request.uri.host, 'astrobox-api.astralsight.space');
              expect(request.headers['X-ASTROBOX-TOKEN'], 'astro-test');
              final Object body;
              if (request.uri.path == '/inbox' &&
                  request.uri.queryParameters['cursor'] == null) {
                body = {
                  'items': [
                    {'id': 'other', 'kind': 'comment-reply'},
                  ],
                  'hasMore': true,
                  'nextCursor': 'next',
                };
              } else if (request.uri.path == '/inbox') {
                body = {
                  'items': [
                    {
                      'id': 'notice',
                      'kind': 'cc-notice',
                      'metadata': {'prNumber': 12},
                    },
                  ],
                  'hasMore': false,
                  'nextCursor': null,
                };
              } else if (request.uri.path == '/inbox/unread-count') {
                body = {'count': 1};
              } else {
                body = {'ok': true};
              }
              handler.resolve(
                Response(requestOptions: request, data: body, statusCode: 200),
              );
            },
          ),
        );
      final client = AstroBoxCreatorClient(dio: dio, storage: _Storage());
      addTearDown(client.close);
      final result = await client.execute('creator.inbox.list', {}) as Map;
      expect((result['items'] as List).single['id'], 'notice');
      expect(requests[1].uri.queryParameters['cursor'], 'next');
      expect(await client.execute('creator.inbox.unread', {}), {'count': 1});
      await client.execute('creator.inbox.read', {'message': 'notice'});
      await client.execute('creator.inbox.delete', {'message': 'notice'});
      expect(
        requests.where((r) => r.uri.path == '/inbox/unread-count'),
        isEmpty,
      );
      expect(
        requests.where((r) => r.method == 'POST').single.uri.path,
        '/inbox/notice/read',
      );
      expect(
        requests.where((r) => r.method == 'DELETE').single.uri.path,
        '/inbox/notice',
      );
    },
  );
  test(
    'Device Flow starts, polls, refreshes and cancels without OronBox API',
    () async {
      FlutterSecureStorage.setMockInitialValues({});
      final seen = <String>[];
      final dio = Dio()
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (request, handler) {
              seen.add(request.uri.host);
              final payload = request.data as Map? ?? {};
              if (request.uri.path.startsWith('/repos/')) {
                handler.reject(DioException(requestOptions: request));
                return;
              }
              final Object data = switch (request.uri.path) {
                '/login/device/code' => {
                  'device_code': 'private-device-code',
                  'user_code': 'SHOW-ME',
                  'verification_uri': 'https://github.com/login/device',
                  'interval': 0,
                  'expires_in': 900,
                },
                '/login/oauth/access_token'
                    when payload['grant_type'] == 'refresh_token' =>
                  {
                    'access_token': 'second-at',
                    'refresh_token': 'second-rt',
                    'expires_in': 3600,
                  },
                '/login/oauth/access_token' => {
                  'access_token': 'first-at',
                  'refresh_token': 'first-rt',
                  'expires_in': 0,
                },
                '/user' => {'id': 42, 'login': 'author'},
                _ => throw StateError(
                  'unexpected request to ${request.uri.path}',
                ),
              };
              expect(payload.containsKey('client_secret'), isFalse);
              if (request.uri.path == '/login/oauth/access_token') {
                if (payload['grant_type'] == 'refresh_token') {
                  expect(payload['refresh_token'], 'first-rt');
                } else {
                  expect(payload['device_code'], 'private-device-code');
                }
              }
              handler.resolve(Response(requestOptions: request, data: data));
            },
          ),
        );
      final client = AstroBoxCreatorClient(dio: dio, storage: _Storage());
      addTearDown(client.close);
      final cancelled = await client.startAuthorization();
      expect(cancelled.values, isNot(contains('private-device-code')));
      await client.execute('creator.github.cancel', {
        'flowId': cancelled['flow_id'],
      });
      expect(seen, ['github.com']);
      final started = await client.startAuthorization();
      final poll = await client.pollAuthorization(started['flow_id'] as String);
      expect(poll['state'], 'connected');
      expect((await client.account())['token'], 'first-at');
      // Loading the catalog triggers the expired token refresh before its first GET.
      await expectLater(client.execute('creator.list', {}), throwsA(anything));
      expect((await client.account())['token'], 'second-at');
      expect(seen, everyElement(anyOf('github.com', 'api.github.com')));
    },
  );

  for (final scenario in [
    'plain',
    'encrypted',
    'retry-key-registration',
    'canopus',
  ]) {
    test(
      'publishing $scenario preserves the baseline and registers keys before review',
      () async {
        final encrypted = scenario != 'plain';
        var rejectKey = scenario == 'retry-key-registration';
        final keyRequests = <Map>[];
        FlutterSecureStorage.setMockInitialValues({
          'oronbox.astrobox-creator.account': jsonEncode({
            'token': 'astro-test',
            'refreshToken': 'refresh',
          }),
          'oronbox.astrobox-creator.github': jsonEncode({
            'login': 'author',
            'token': 'test',
          }),
        });
        final row = <String, dynamic>{
          for (final key in astroBoxCatalogColumns) key: '',
          'id': 'sample',
          'name': 'Before',
          'restype': scenario == 'canopus' ? 'canopus' : 'quick_app',
          'repo_owner': 'author',
          'repo_name': 'resource',
          'repo_commit_hash': 'abcdef0',
          'devices': 'device',
          'device_vendors': 'xiaomi',
        };
        final original = {
          'item': {
            'id': 'sample',
            'name': 'Before',
            'icon': 'icon.webp',
            'cover': 'cover.webp',
            'author': [
              {'name': 'author', 'bindABAccount': false},
              {'name': 'coauthor', 'bindABAccount': false},
            ],
          },
          'downloads': {
            'device': {
              'file_name': 'original.rpk',
              'updatelogs': [
                {'version': '1.0', 'content': 'Updated playback'},
              ],
              'version': '1.0',
              'versionCode': 7,
              'custom': 'kept',
              if (scenario == 'canopus')
                'canopus': {
                  'abi': 1,
                  'targets': ['old'],
                  'minFramework': 999,
                },
            },
          },
          'ext': {
            'unknown': {'keep': true},
          },
        };
        final storage = _Storage();
        storage.files['workspace/author/sample'] = Uint8List.fromList(
          utf8.encode(
            jsonEncode({
              'resource': {'id': 'sample', 'kind': 'quickapp'},
              'local_draft': true,
              'catalog_entry': row,
              'source_manifest': original,
              'revisions': [
                {'state': 'draft'},
              ],
            }),
          ),
        );
        final blobs = <Uint8List>[];
        final requests = <Map>[];
        var branch = '';
        final dio = Dio()
          ..interceptors.add(
            InterceptorsWrapper(
              onRequest: (options, handler) {
                final path = options.uri.path;
                final data = options.data as Map?;
                Object result;
                if (path == '/auth/api/me') {
                  expect(options.headers['X-ASTROBOX-TOKEN'], 'astro-test');
                  result = {
                    'userId': 'different-user-id',
                    'username': 'astro-author',
                  };
                } else if (path == '/resource/submit_crypto_info') {
                  expect(requests, isEmpty);
                  expect(options.headers['X-ASTROBOX-TOKEN'], 'astro-test');
                  keyRequests.add(Map.from(data!));
                  if (rejectKey) {
                    rejectKey = false;
                    handler.reject(
                      DioException(
                        requestOptions: options,
                        response: Response(
                          requestOptions: options,
                          statusCode: 503,
                        ),
                      ),
                    );
                    return;
                  }
                  result = {'success': true};
                } else if (path.endsWith('/contents/index_v2.csv')) {
                  result = {
                    'content': base64Encode(
                      utf8.encode(
                        '${astroBoxCatalogColumns.join(',')}\n${astroBoxCatalogRow(row)}\n',
                      ),
                    ),
                  };
                } else if (path.endsWith('/contents/manifest_v2.json')) {
                  handler.reject(
                    DioException(
                      requestOptions: options,
                      response: Response(
                        requestOptions: options,
                        statusCode: 404,
                      ),
                    ),
                  );
                  return;
                } else if (path.endsWith('/contents/manifest.json')) {
                  handler.reject(
                    DioException(
                      requestOptions: options,
                      response: Response(
                        requestOptions: options,
                        statusCode: 404,
                      ),
                    ),
                  );
                  return;
                } else if (path.endsWith('/pulls') &&
                    options.method == 'POST') {
                  requests.add(data!);
                  result = {
                    'number': 12,
                    'head': {'ref': branch},
                    'html_url': 'https://github.com/catalog/pull/12',
                  };
                } else if (path.contains('/git/ref/')) {
                  result = {
                    'object': {'sha': 'catalog-head'},
                  };
                } else if (path.contains('/git/commits/') &&
                    options.method == 'GET') {
                  result = {
                    'tree': {'sha': 'base-tree'},
                  };
                } else if (path.endsWith('/git/blobs')) {
                  blobs.add(base64Decode(data!['content'] as String));
                  result = {'sha': 'blob'};
                } else if (path.endsWith('/git/trees')) {
                  result = {'sha': 'tree'};
                } else if (path.endsWith('/git/commits')) {
                  result = {'sha': '1234567890abcdef'};
                } else if (path.endsWith('/git/refs') &&
                    options.method == 'POST') {
                  branch = (data!['ref'] as String).substring(
                    'refs/heads/'.length,
                  );
                  result = {};
                } else if (path.contains('/git/refs/')) {
                  result = {};
                } else if (path.endsWith('/author/AstroBox-Repo')) {
                  result = {
                    'parent': {'full_name': 'AstralSightStudios/AstroBox-Repo'},
                  };
                } else if (path.endsWith('/author/resource')) {
                  result = {'default_branch': 'main'};
                } else {
                  throw StateError(
                    'Unexpected request: ${options.method} $path',
                  );
                }
                handler.resolve(
                  Response(requestOptions: options, data: result),
                );
              },
            ),
          );
        final ordinaryPayload = Uint8List.fromList([0, 255, 1, 2, 3, 4, 5]);
        final canopusManifest = utf8.encode(
          jsonEncode({
            'schema': 1,
            'canopus_abi': '2',
            'module_id': 'sample',
            'artifacts': [
              {
                'target_id': 'new_target',
                'path': 'artifacts/new_target/module.elf',
              },
            ],
          }),
        );
        final plaintext = scenario == 'canopus'
            ? Uint8List.fromList(
                TarEncoder().encode(
                  Archive()..addFile(
                    ArchiveFile(
                      'manifest.json',
                      canopusManifest.length,
                      canopusManifest,
                    ),
                  ),
                ),
              )
            : ordinaryPayload;
        final artifactHash = sha256.convert(plaintext).toString();
        final bundle = {
          'encrypt_downloads': encrypted,
          'kind': scenario == 'canopus' ? 'canopus' : 'quickapp',
          'name': 'After',
          'description': 'Changed',
          'paid_type': 'free',
          'media': {},
          'artifacts': [
            {
              'id': 'adaptation-file',
              'updatelogs': [
                {'version': '1.0', 'content': 'Updated playback'},
              ],
              'sha256': encrypted ? artifactHash : 'url:existing',
              'original_name': 'original.rpk',
              'package_version': '1.0',
              'device_ids': ['device'],
              'version_code': 7,
            },
          ],
          'publications': [
            {
              'target': 'astrobox',
              'config': {
                'item_id': 'sample',
                'repo_name': 'resource',
                'tags': ['music', 'player'],
              },
            },
            if (scenario == 'plain') {'target': 'bandbbs', 'config': {}},
          ],
        };
        final bytes = utf8.encode(jsonEncode(bundle));
        final zip = Archive()
          ..addFile(ArchiveFile('manifest.json', bytes.length, bytes));
        if (encrypted) {
          zip.addFile(ArchiveFile('package.rpk', plaintext.length, plaintext));
        }
        final client = AstroBoxCreatorClient(dio: dio, storage: storage);
        addTearDown(client.close);
        final params = {
          'resource': 'sample',
          'bundle': base64Encode(ZipEncoder().encode(zip)),
        };
        if (rejectKey) {
          await expectLater(
            client.execute('creator.publish', params),
            throwsA(isA<DioException>()),
          );
          expect(requests, isEmpty);
          final saved = jsonDecode(
            utf8.decode(storage.files['workspace/author/sample']!),
          ) as Map;
          expect(
            CreatorWorkspace.fromJson(saved.cast<String, Object?>())
                .latestRevision!
                .encryptDownloads,
            true,
          );
        }
        late Map result;
        if (scenario == 'plain') {
          final uploadedWorkspace =
              await client.execute('creator.upload', params) as Map;
          expect(uploadedWorkspace['prepared_submission'], isNotEmpty);
          expect(
            requests,
            isEmpty,
            reason: 'Uploading must not open a catalog PR',
          );
          final resourceDigests = blobs
              .map((bytes) => sha256.convert(bytes).toString())
              .toList();
          result = await client.execute('creator.submit', {
            'resource': 'sample',
          }) as Map;
          for (final digest in resourceDigests.toSet()) {
            expect(
              blobs
                  .where((bytes) => sha256.convert(bytes).toString() == digest)
                  .length,
              resourceDigests.where((value) => value == digest).length,
              reason: 'Submitting must not upload the resource files again',
            );
          }
        } else {
          result = await client.execute('creator.publish', params) as Map;
        }
        expect(result['pull_request_number'], 12);
        final uploaded = blobs.expand<Map>((value) {
          try {
            final decoded = jsonDecode(utf8.decode(value));
            return decoded is Map ? [decoded] : <Map>[];
          } catch (_) {
            return <Map>[];
          }
        }).toList();
        final manifest = uploaded.firstWhere(
          (value) => value.containsKey('item'),
        );
        if (encrypted) {
          final info = keyRequests.last;
          final cipher = blobs.firstWhere(
            (value) => sha256.convert(value).toString() == info['hash'],
          );
          final decrypt =
              PaddedBlockCipherImpl(PKCS7Padding(), ECBBlockCipher(AESEngine()))
                ..init(
                  false,
                  PaddedBlockCipherParameters(
                    KeyParameter(base64Decode(info['key'] as String)),
                    null,
                  ),
                );
          expect(decrypt.process(cipher), plaintext);
          expect(info['commitSha'], '1234567890abcdef');
          expect(info['deviceId'], 'device');
          expect(manifest['downloads']['device']['sha256'], info['hash']);
          expect(manifest['item']['author'], [
            {'name': 'astro-author', 'bindABAccount': true},
            {'name': 'coauthor', 'bindABAccount': false},
          ]);
          expect(manifest['ext']['enableAstroBoxCreatorFeatures'], true);
          expect(manifest['ext']['unknown'], {'keep': true});
          if (scenario == 'retry-key-registration') {
            expect(keyRequests[0], keyRequests[1]);
          }
        } else {
          expect(manifest['downloads'], original['downloads']);
          expect(manifest['ext'], original['ext']);
          expect(keyRequests, isEmpty);
        }
        expect(manifest['downloads']['device']['updatelogs'], [
          {'version': '1.0', 'content': 'Updated playback'},
        ]);
        expect(manifest['item']['name'], 'After');
        if (scenario == 'canopus') {
          expect(manifest['downloads']['device']['canopus'], {
            'abi': 2,
            'targets': ['new_target'],
          });
        }
        final request = uploaded.firstWhere(
          (value) => value['schema_version'] == 1,
        );
        final submittedRow = result['catalog_entry'] as Map;
        expect(submittedRow['tags'], 'music;player');
        if (scenario == 'plain') {
          final proof = result['copublication_proof'] as String;
          expect(
            request['copublication_proof_sha256'],
            sha256.convert(utf8.encode(proof)).toString(),
          );
          expect(jsonEncode(request), isNot(contains(proof)));
        } else {
          expect(request.containsKey('copublication_proof_sha256'), isFalse);
        }
        expect(request['mode'], 'edit');
        expect(request['base_entry_digest'], astroBoxCatalogDigest(row));
        expect(request['base_catalog_commit'], 'catalog-head');
        expect(requests.single['head'], 'author:$branch');
      },
    );
  }

  for (final refreshStatus in [200, 401, 503]) {
    test(
      'AstroBox account refresh $refreshStatus remains isolated from GitHub credentials',
      () async {
        FlutterSecureStorage.setMockInitialValues({
          'oronbox.astrobox-creator.github': jsonEncode({
            'login': 'author',
            'token': 'github-token',
          }),
        });
        var refreshes = 0;
        final dio = Dio()
          ..interceptors.add(
            InterceptorsWrapper(
              onRequest: (options, handler) {
                final path = options.uri.path;
                Object data;
                if (path == '/auth/login') {
                  data = {'token': 'expired', 'refreshToken': 'refresh'};
                } else if (path == '/auth/refresh_token') {
                  refreshes++;
                  expect((options.data as Map)['refreshToken'], 'refresh');
                  if (refreshStatus != 200) {
                    handler.reject(
                      DioException(
                        requestOptions: options,
                        response: Response(
                          requestOptions: options,
                          statusCode: refreshStatus,
                        ),
                      ),
                    );
                    return;
                  }
                  data = {'token': 'fresh', 'refreshToken': 'next-refresh'};
                } else if (path == '/auth/api/me') {
                  if (options.headers['X-ASTROBOX-TOKEN'] == 'expired') {
                    handler.reject(
                      DioException(
                        requestOptions: options,
                        response: Response(
                          requestOptions: options,
                          statusCode: 401,
                        ),
                      ),
                    );
                    return;
                  }
                  expect(options.headers['X-ASTROBOX-TOKEN'], 'fresh');
                  data = {'username': 'astro-author', 'userId': 'uid'};
                } else {
                  throw StateError('Unexpected request $path');
                }
                handler.resolve(Response(requestOptions: options, data: data));
              },
            ),
          );
        final client = AstroBoxCreatorClient(dio: dio, storage: _Storage());
        addTearDown(client.close);
        final started =
            await client.execute('creator.astrobox.start', {}) as Map;
        final auth = Uri.parse(started['authorization_url'] as String);
        final login = client.execute('creator.astrobox.login', {
          'callback':
              'astroboxcc://auth/callback?code=test&state=${Uri.encodeQueryComponent(auth.queryParameters['state']!)}',
        });
        if (refreshStatus == 200) {
          expect((await login as Map)['profile']['username'], 'astro-author');
        } else {
          await expectLater(
            login,
            throwsA(
              refreshStatus == 401
                  ? isA<AstroBoxCreatorError>()
                  : isA<DioException>(),
            ),
          );
        }
        expect(refreshes, 1);
        expect((await client.account())['token'], 'github-token');
        const secure = ProviderCredentialStore();
        final credentials = jsonDecode(
          (await secure.read(key: 'oronbox.astrobox-creator.account'))!,
        ) as Map;
        expect(
          credentials['token'],
          refreshStatus == 200
              ? 'fresh'
              : refreshStatus == 401
              ? null
              : 'expired',
        );
        expect(credentials.containsKey('password'), false);
      },
    );
  }

  test('reopened review items require a new author fix', () {
    final status = deriveAstroBoxReview([
      '[ABCC_FIXED_icon] too early',
      '[ABCC_NEEDFIX_icon] wrong image',
      '[ABCC_FIXED_icon] fixed',
      '[ABCC_NEEDFIX_icon] still wrong',
    ]);
    expect(status['review_state'], 'changes_requested');
    expect((status['review_items'] as List).single['fixed'], false);
    expect(
      deriveAstroBoxReview(['[ABCC_FIXED_unknown] no request'])['review_state'],
      'waiting_review',
    );
  });
  test('submission carries the exact catalog baseline and preserves unknown fields', () {
    final row = {
      for (final key in astroBoxCatalogColumns) key: '',
      'id': 'sample',
      'name': 'Name',
      'paid_type': 'free',
    };
    final csv =
        '${astroBoxCatalogColumns.join(',')}\n${astroBoxCatalogRow(row)}\n';
    final parsed = parseAstroBoxCatalog(csv).single;
    expect(parsed['paid_type'], '');
    final request = astroBoxSubmissionRequest(
      mode: 'edit',
      original: row,
      catalogCommit: 'abc',
    );
    expect(request['base_entry_digest'], astroBoxCatalogDigest(parsed));
    expect(request['original_id'], 'sample');
    expect(request['base_catalog_commit'], 'abc');
    expect(
      () => astroBoxCatalogRow({...row, 'name': 'a,b'}),
      throwsFormatException,
    );
    expect(
      mergeAstroBoxManifest(
        {
          'ext': {'unknown': 1},
        },
        {
          'ext': {'trialDownloads': {}},
        },
      )['ext'],
      {'unknown': 1, 'trialDownloads': {}},
    );
  });
  test('catalog refresh retains pending submissions and drops stale published cache', () async {
    FlutterSecureStorage.setMockInitialValues({
      'oronbox.astrobox-creator.github': jsonEncode({
        'login': 'author',
        'token': 'test',
      }),
    });
    final storage = _Storage();
    Uint8List value(String id, {bool pending = false, bool draft = false}) =>
        Uint8List.fromList(
          utf8.encode(
            jsonEncode({
              'resource': {'id': id},
              'local_draft': draft,
              if (pending) 'pull_request_number': 12,
              'catalog_entry': {'repo_commit_hash': 'next'},
              'revisions': [
                {'state': 'submitted'},
              ],
            }),
          ),
        );
    storage.files['workspace/author/pending'] = value('pending', pending: true);
    storage.files['workspace/author/stale'] = value('stale');
    storage.files['workspace/author/draft'] = value('draft', draft: true);
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            final Object data = options.path.contains('/git/ref/')
                ? {
                    'object': {'sha': 'head'},
                  }
                : options.path.contains('/contents/')
                ? {
                    'content': base64Encode(
                      utf8.encode('${astroBoxCatalogColumns.join(',')}\n'),
                    ),
                  }
                : options.path.contains('/pulls/')
                ? {'number': 12, 'state': 'open', 'merged_at': null}
                : throw StateError(options.path);
            handler.resolve(Response(requestOptions: options, data: data));
          },
        ),
      );
    final client = AstroBoxCreatorClient(dio: dio, storage: storage);
    addTearDown(client.close);
    final result = await client.execute('creator.list', {}) as Map;
    expect(
      (result['resources'] as List).map(
        (value) => (value['resource'] as Map)['id'],
      ),
      ['pending', 'draft'],
    );
    final pending =
        await client.execute('creator.get', {'resource': 'draft'}) as Map;
    expect(pending['local_draft'], true);
  });
}
