import 'dart:collection';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oronbox/src/core/network/app_http_transport.dart';
import 'package:oronbox/src/core/services/build_capabilities.dart';
import 'package:oronbox/src/features/accounts/models/oplus_business_authorization.dart';
import 'package:oronbox/src/device/oplus/models/oplus_cloud_device.dart';
import 'package:oronbox/src/features/accounts/services/oplus_account_sdk_client.dart';
import 'package:oronbox/src/features/accounts/services/oplus_account_sdk_context.dart';
import 'package:oronbox/src/features/accounts/services/oplus_account_service.dart';
import 'package:uuid/uuid.dart';

import 'oplus_health_cloud_cipher.dart';

final oplusHealthCloudClientProvider = Provider((ref) {
  final client = OPlusHealthCloudClient(
    authorization: ref.watch(oplusAccountServiceProvider).businessAuthorization,
  );
  ref.onDispose(client.close);
  return client;
});

/// China-region health API authentication, separate from account SDK encryption.
class OPlusHealthCloudClient {
  OPlusHealthCloudClient({
    required this._authorization,
    Dio? dio,
    DateTime Function()? now,
    String Function()? nonce,
    String? signingKey,
    String? exchangePublicKey,
  }) : _dio =
           dio ??
           createAppHttpTransport(
             options: BaseOptions(
               baseUrl: OPlusHealthCloudProfile.baseUrl,
               connectTimeout: const Duration(seconds: 20),
               receiveTimeout: const Duration(seconds: 30),
             ),
           ),
       _now = now ?? DateTime.now,
       _nonce = nonce ?? (() => const Uuid().v4().replaceAll('-', '')),
       _signingKey = signingKey ?? OPlusHealthCloudProfile.signingKey,
       _publicKey =
           exchangePublicKey ?? OPlusHealthCloudCipher.exchangePublicKey;

  final Future<OPlusBusinessAuthorization> Function() _authorization;
  final Dio _dio;
  final DateTime Function() _now;
  final String Function() _nonce;
  final String? _signingKey;
  String _publicKey;
  String _publicKeyVersion = OPlusHealthCloudProfile.appKeyVersion;
  String? _key;
  (String, String)? _keyOwner, _pendingOwner;
  DateTime? _keyCreated;
  Future<String>? _keyFuture;

  Map<String, String> _headers(OPlusBusinessAuthorization grant, String body) {
    final profile = OPlusAccountSdkContext.profile;
    final signed = SplayTreeMap<String, String>.from({
      'appid': OPlusHealthCloudProfile.appId,
      'nonce': _nonce(),
      'timestamp': '${_now().millisecondsSinceEpoch}',
      'app-version': profile['businessVersionCode']!,
      'token': grant.accessToken,
      'app-package': profile['businessPackage']!,
      'token-auth-id': grant.deviceId,
      'os-type': '1',
      'lang': OPlusAccountSdkContext.current(installationId: '').locale,
      'risk-sign': '2',
    });
    final canonical = signed.entries
        .where((entry) => entry.value.isNotEmpty)
        .map((entry) => '${entry.key}=${entry.value}')
        .join('&');
    // HttpSignatureUtil removes whitespace even inside JSON string values.
    final signature = base64Encode(
      Hmac(sha256, utf8.encode(_signingKey!))
          .convert(
            utf8.encode('$canonical${body.replaceAll(RegExp(r'\s'), '')}'),
          )
          .bytes,
    );
    return {
      ...signed,
      'signature': signature,
      'versionName': profile['businessVersion']!,
      'app-key-version': _publicKeyVersion,
    };
  }

  Future<Object?> _post(String path, [Map<String, Object?>? data]) async {
    final grant = await _authorization();
    final key = await _cloudKey(grant);
    final body = data == null ? '' : OPlusHealthCloudCipher.encrypt(key, data);
    final response = await _request(grant, path, body, key);
    return response['body'];
  }

  Future<String> _cloudKey(OPlusBusinessAuthorization grant) {
    final owner = (grant.accessToken, grant.deviceId);
    if (_key != null &&
        _keyOwner == owner &&
        _now().difference(_keyCreated!) < const Duration(days: 1)) {
      return Future.value(_key!);
    }
    if (_keyFuture != null && _pendingOwner == owner) return _keyFuture!;
    _pendingOwner = owner;
    late final Future<String> pending;
    pending = _exchangeKey(grant)
        .onError((FormatException error, StackTrace stack) {
          throw const OPlusAccountException('oplus_account_response_invalid');
        })
        .then((key) {
          if (identical(_keyFuture, pending)) {
            _key = key;
            _keyOwner = owner;
            _keyCreated = _now();
          }
          return key;
        })
        .whenComplete(() {
          if (identical(_keyFuture, pending)) {
            _keyFuture = null;
            _pendingOwner = null;
          }
        });
    return _keyFuture = pending;
  }

  Future<String> _exchangeKey(OPlusBusinessAuthorization grant) async {
    for (var attempt = 0; attempt < 2; attempt++) {
      final bootstrap = const Uuid().v4().replaceAll('-', '');
      final request = OPlusHealthCloudCipher.exchangeRequest(_publicKey, {
        'encryptionAlgorithm': 4,
        'symmetricKey': bootstrap,
        'firstExchangeKey': 1,
        // Match the official fallback when Android SSAID is unavailable.
        'mobileUniqueId': '0000000000000000',
      });
      final response = await _request(
        grant,
        'v1/c2s/encrypt/exchangeSymmetricKey',
        request,
        bootstrap,
        allowKeyRotation: true,
      );
      final body = response['body'];
      if (body is! Map) {
        throw const OPlusAccountException('oplus_account_response_invalid');
      }
      if (response['errorCode'] == 22702 &&
          attempt == 0 &&
          body['publicKey'] is String &&
          body['publicKeyVersion'] is int) {
        _publicKey = body['publicKey'] as String;
        _publicKeyVersion = '${body['publicKeyVersion']}';
        continue;
      }
      final key = body['symmetricKey'];
      if (response['errorCode'] == 0 &&
          key is String &&
          [16, 24, 32].contains(utf8.encode(key).length)) {
        return key;
      }
      throw const OPlusAccountException('oplus_account_response_invalid');
    }
    throw const OPlusAccountException('oplus_account_authorization_failed');
  }

  Future<Map<String, dynamic>> _request(
    OPlusBusinessAuthorization grant,
    String path,
    String body,
    String key, {
    bool allowKeyRotation = false,
  }) async {
    if (_signingKey == null || _signingKey.isEmpty) {
      throw const OPlusAccountException('oplus_account_authorization_failed');
    }
    try {
      // Keep the response textual so shared diagnostics cannot reflect tokens.
      final response = await _dio.post<String>(
        path,
        data: body,
        options: Options(
          responseType: ResponseType.plain,
          contentType: 'application/json',
          followRedirects: false,
          headers: _headers(grant, body),
        ),
      );
      final envelope = jsonDecode(response.data ?? '');
      if (envelope is! Map<String, dynamic> || envelope['errorCode'] is! int) {
        throw const FormatException();
      }
      if (allowKeyRotation && envelope['errorCode'] == 22702) {
        final payload = envelope['body'];
        if (payload is String) {
          try {
            envelope['body'] = OPlusHealthCloudCipher.decrypt(key, payload);
          } on FormatException {
            envelope['body'] = jsonDecode(payload);
          }
        }
        return envelope;
      }
      if (envelope['errorCode'] != 0) {
        throw OPlusAccountException(
          'oplus_account_authorization_failed',
          serverCode: envelope['errorCode'] as int,
        );
      }
      final payload = envelope['body'];
      if (payload is String && payload.isNotEmpty && payload != 'null') {
        envelope['body'] = OPlusHealthCloudCipher.decrypt(key, payload);
      }
      return envelope;
    } on DioException catch (error) {
      throw OPlusAccountException(
        'oplus_account_network_failed',
        serverCode: error.response?.statusCode,
      );
    } on FormatException {
      throw const OPlusAccountException('oplus_account_response_invalid');
    }
  }

  Future<List<OPlusCloudDevice>> devices() async {
    final body = await _post('v3/c2s/device/queryUserDeviceList');
    if (body is! List) {
      throw const OPlusAccountException('oplus_account_response_invalid');
    }
    try {
      return List.unmodifiable(
        body.map(
          (row) =>
              OPlusCloudDevice.fromJson((row as Map).cast<String, Object?>()),
        ),
      );
    } on FormatException {
      throw const OPlusAccountException('oplus_account_response_invalid');
    } on TypeError {
      throw const OPlusAccountException('oplus_account_response_invalid');
    }
  }

  Future<String> bindKey(String deviceUniqueId) async {
    if (deviceUniqueId.trim().isEmpty) throw ArgumentError('Missing device ID');
    final body = await _post('v2/c2s/device/getBindKey', {
      'deviceUniqueId': deviceUniqueId,
    });
    final key = body is Map ? body['key'] : null;
    if (key is! String || key.isEmpty) {
      throw const OPlusAccountException('oplus_account_response_invalid');
    }
    return key;
  }

  Future<String> bindDevice(
    Map<String, Object?> detail, {
    bool secondary = false,
  }) async {
    for (final key in ['deviceUniqueId', 'model', 'bindKey', 'sign']) {
      if (detail[key] is! String || (detail[key] as String).isEmpty) {
        throw ArgumentError('Incomplete OPlus binding response');
      }
    }
    final body = await _post(
      secondary
          ? 'v2/c2s/device/bindSecondaryDevice'
          : 'v2/c2s/device/bindDeviceWithRegisterWarranty',
      detail,
    );
    final ssoid = body is Map ? body['ssoid'] : null;
    if (ssoid is! String || ssoid.isEmpty) {
      throw const OPlusAccountException('oplus_account_response_invalid');
    }
    return ssoid;
  }

  void close() {
    _key = null;
    _keyOwner = null;
    _dio.close(force: true);
  }
}

// China-region wire compatibility profile from the supplied Health 6.11.10 APK.
// Shared protocol signing material; never include it in diagnostics.
class OPlusHealthCloudProfile {
  const OPlusHealthCloudProfile._();
  static String? get signingKey =>
      BuildCapabilities.current.oplusKeys?.healthSigningKey;
  static const appId = "M2QfBThPRpGcGovBva3ENX";

  static const baseUrl = 'https://sport.health.heytapmobi.com/sporthealth/';
  static const appKeyVersion = '1732499446015';
}
