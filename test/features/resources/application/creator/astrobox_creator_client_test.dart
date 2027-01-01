import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/core/services/oauth_credential_store.dart';
import 'package:oronbox/src/features/resources/application/creator/astrobox_creator_client.dart';

import '../../../../support/test_credential_files.dart';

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
  for (final switchAccount in [false, true]) {
    test(
      'AstroBox stale refresh cannot undo logout or account switch ($switchAccount)',
      () async {
        const key = 'oronbox.astrobox-creator.account';
        FlutterSecureStorage.setMockInitialValues({
          key: jsonEncode({'token': 'old', 'refreshToken': 'refresh'}),
        });
        final started = Completer<void>();
        late RequestOptions refreshRequest;
        late RequestInterceptorHandler refreshHandler;
        final dio = Dio()
          ..interceptors.add(
            InterceptorsWrapper(
              onRequest: (request, handler) {
                if (request.uri.path == '/auth/refresh_token') {
                  refreshRequest = request;
                  refreshHandler = handler;
                  started.complete();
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
        final client = AstroBoxCreatorClient(dio);
        addTearDown(client.close);
        final pending = client.execute('creator.overview', {});
        final failed = expectLater(pending, throwsA(anything));
        await started.future;
        await client.execute('creator.astrobox.disconnect', {});
        const secure = ProviderCredentialStore();
        final replacement = jsonEncode({
          'token': 'new-account',
          'login': 'new',
        });
        if (switchAccount) await secure.write(key: key, value: replacement);
        refreshHandler.resolve(
          Response(
            requestOptions: refreshRequest,
            data: {'token': 'stale', 'refreshToken': 'stale-refresh'},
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
  for (final success in [false, true]) {
    test(
      'AstroBox rejects stale ordinary responses after switch ($success)',
      () async {
        const key = 'oronbox.astrobox-creator.account';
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
        final client = AstroBoxCreatorClient(dio);
        addTearDown(client.close);
        final failed = expectLater(
          client.execute('creator.overview', {}),
          throwsA(anything),
        );
        await started.future;
        await client.execute('creator.astrobox.disconnect', {});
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
              response: Response(requestOptions: request, statusCode: 403),
            ),
          );
        }
        await failed;
        expect(await secure.read(key: key), replacement);
        expect(requests, 1);
      },
    );
  }
}
