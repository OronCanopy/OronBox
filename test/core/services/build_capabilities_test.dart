import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/core/constants/oronbox_server.dart';
import 'package:oronbox/src/core/network/app_http_transport.dart';
import 'package:oronbox/src/core/services/build_capabilities.dart';

void main() {
  final previous = BuildCapabilities.debugOverride;
  tearDown(() => BuildCapabilities.debugOverride = previous);

  Future<List<String>> request(String url) async {
    final sent = <String>[];
    final dio = createAppHttpTransport()
      ..httpClientAdapter = _Adapter((options) => sent.add('${options.uri}'));
    try {
      await dio.get<void>(url);
    } on DioException catch (error) {
      expect(error.error, isA<UnofficialBuildException>());
    }
    return sent;
  }

  test(
    'a build without the server key never contacts the server API',
    () async {
      BuildCapabilities.debugOverride = const BuildCapabilities(
        oronBoxServer: false,
      );
      expect(await request('$oronBoxServerBaseUrl/api/v1/me'), isEmpty);
      expect(await request('https://api.github.com/x'), hasLength(1));
      expect(
        await request('$oronBoxServerBaseUrl/api/v1/blobs/hash'),
        hasLength(1),
      );
    },
  );

  test('a missing OPlus key does not affect the server', () async {
    BuildCapabilities.debugOverride = const BuildCapabilities(
      oronBoxServer: true,
    );
    expect(BuildCapabilities.current.isOfficial, isFalse);
    expect(BuildCapabilities.current.oplusCloud, isFalse);
    expect(await request('$oronBoxServerBaseUrl/api/v1/me'), hasLength(1));
  });
}

class _Adapter implements HttpClientAdapter {
  _Adapter(this.onRequest);
  final void Function(RequestOptions) onRequest;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    onRequest(options);
    return ResponseBody.fromString('', 204);
  }

  @override
  void close({bool force = false}) {}
}
