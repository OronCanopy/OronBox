import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as hash;
import 'package:dio/dio.dart';
import 'package:oronbox/src/core/errors/coded_error.dart';
import 'package:oronbox/src/core/network/app_http_transport.dart';
import 'package:oronbox/src/features/accounts/models/oplus_account_session.dart';
import 'package:oronbox/src/features/accounts/models/oplus_business_authorization.dart';
import 'package:oronbox/src/features/accounts/services/oplus_account_sdk_context.dart';
import 'package:pointycastle/asn1.dart';
import 'package:pointycastle/export.dart';
import 'package:uuid/uuid.dart';

class OPlusAccountException implements CodedError {
  const OPlusAccountException(this.code, {this.serverCode});
  @override
  final String code;
  final int? serverCode;
  @override
  String get message => '';
  @override
  Object? get details => serverCode == null ? null : {'serverCode': serverCode};
  @override
  String toString() => code;
  bool get expired =>
      serverCode == 401 ||
      serverCode == 4041 ||
      serverCode == 4042 ||
      serverCode == 4043 ||
      serverCode == 4045 ||
      serverCode == 3040 ||
      serverCode == 3041;
}

/// Account SDK transport. It does not sign the separate health-cloud API.
class OPlusAccountSdkClient {
  OPlusAccountSdkClient({
    Dio? dio,
    Random? random,
    RSAPublicKey? publicKey,
    DateTime Function()? now,
  }) : _dio =
           dio ??
           createAppHttpTransport(
             options: BaseOptions(
               baseUrl: OPlusAccountSdkContext.apiDomain.toString(),
               connectTimeout: const Duration(seconds: 20),
               receiveTimeout: const Duration(seconds: 30),
               followRedirects: false,
             ),
           ),
       _random = random ?? Random.secure(),
       _now = now ?? DateTime.now,
       _publicKey =
           publicKey ??
           _readPublicKey(OPlusAccountSdkContext.profile['rsaPublicKey']!);

  final Dio _dio;
  final Random _random;
  final DateTime Function() _now;
  RSAPublicKey _publicKey;
  Future<Map<String, Object?>>? _configuration;

  Future<Map<String, Object?>> initialize(OPlusAccountSdkContext context) =>
      _configuration ??=
          _post(
            'config/system-configurations',
            {'configType': 'OPEN_SDK', 'version': 0},
            context: context,
            authentication: const {},
          ).catchError((Object error, StackTrace stack) {
            _configuration = null;
            Error.throwWithStackTrace(error, stack);
          });

  static RSAPublicKey _readPublicKey(String hex) {
    final bytes = Uint8List.fromList([
      for (var i = 0; i < hex.length; i += 2)
        int.parse(hex.substring(i, i + 2), radix: 16),
    ]);
    final sequence = ASN1Parser(bytes).nextObject() as ASN1Sequence;
    final bits = sequence.elements![1] as ASN1BitString;
    final rsa =
        ASN1Parser(Uint8List.fromList(bits.stringValues!)).nextObject()
            as ASN1Sequence;
    final modulus = (rsa.elements![0] as ASN1Integer).integer!;
    final exponent = (rsa.elements![1] as ASN1Integer).integer!;
    // OAEP/SHA-1 must have room for the 32-byte AES key.
    if ((modulus.bitLength + 7) ~/ 8 < 74 || exponent <= BigInt.one) {
      throw const FormatException();
    }
    return RSAPublicKey(modulus, exponent);
  }

  Uint8List _bytes(int length) =>
      Uint8List.fromList(List.generate(length, (_) => _random.nextInt(256)));

  Uint8List _crypt(Uint8List bytes, Uint8List key, Uint8List iv) {
    final cipher = CTRStreamCipher(AESEngine())
      ..init(true, ParametersWithIV(KeyParameter(key), iv));
    return cipher.process(bytes);
  }

  String _wrap(Uint8List value) {
    final seed = _bytes(32);
    final random = FortunaRandom()..seed(KeyParameter(seed));
    final cipher = OAEPEncoding(RSAEngine())
      ..init(
        true,
        ParametersWithRandom(
          PublicKeyParameter<RSAPublicKey>(_publicKey),
          random,
        ),
      );
    return base64Encode(cipher.process(value));
  }

  Future<Map<String, Object?>> _post(
    String path,
    Map<String, Object?> body, {
    required OPlusAccountSdkContext context,
    required Map<String, String> authentication,
  }) async {
    final plaintext = jsonEncode(body);
    // AcHeader signs plaintext before EncryptV1 replaces the request body.
    for (var attempt = 0; attempt < 2; attempt++) {
      final key = _bytes(32);
      final iv = _bytes(16);
      final time = _now().millisecondsSinceEpoch.toString();
      final profile = OPlusAccountSdkContext.profile;
      final canonical =
          'requestBody=${hash.md5.convert(utf8.encode(plaintext))}'
          '&requestTime=$time&signAlgorithm=HMAC1_SK${profile['sdkAppKey']}';
      final signature = base64Encode(
        hash.Hmac(
          hash.sha1,
          utf8.encode(profile['sdkTransportKey']!),
        ).convert(utf8.encode(canonical)).bytes,
      );
      try {
        final encrypted =
            '${_wrap(key)}.${_wrap(iv)}.${base64Encode(_crypt(Uint8List.fromList(utf8.encode(plaintext)), key, iv))}';
        final response = await _dio.post<String>(
          path,
          data: encrypted,
          options: Options(
            responseType: ResponseType.plain,
            followRedirects: false,
            contentType: 'application/json; charset=UTF-8',
            headers: {
              ...context.headers(
                '${profile['businessAppId']}_request_${time}_${const Uuid().v4().replaceAll('-', '').substring(0, 8)}',
              ),
              ...authentication,
              'X-Sign-Key': profile['sdkAppKey'],
              'X-Sign-Algorithm': 'HMAC1_SK',
              'X-RequestTime': time,
              'X-Sign': signature,
              'X-Envelope-Version': 'V1',
              'Accept-Language': context.locale,
              'X-LanguageTag': context.locale,
            },
          ),
        );
        final raw = response.data;
        if (raw == null) throw const FormatException();
        if (response.statusCode == 222 && attempt == 0) {
          final bytes = base64Decode(raw);
          _publicKey = _readPublicKey(
            bytes.map((v) => v.toRadixString(16).padLeft(2, '0')).join(),
          );
          continue;
        }
        final decodedText = response.statusCode == 233
            ? raw
            : utf8.decode(_crypt(base64Decode(raw), key, iv));
        final decoded = jsonDecode(decodedText);
        if (decoded is! Map<String, dynamic> || decoded['code'] is! int) {
          throw const FormatException();
        }
        if (decoded['code'] != 200) {
          throw OPlusAccountException(
            'oplus_account_authorization_failed',
            serverCode: decoded['code'] as int,
          );
        }
        final data = decoded['data'];
        if (data is! Map<String, dynamic>) throw const FormatException();
        return data;
      } on DioException catch (error) {
        throw OPlusAccountException(
          'oplus_account_network_failed',
          serverCode: error.response?.statusCode,
        );
      } on FormatException {
        throw const OPlusAccountException('oplus_account_response_invalid');
      } on ArgumentError {
        throw const OPlusAccountException('oplus_account_response_invalid');
      } on TypeError {
        throw const OPlusAccountException('oplus_account_response_invalid');
      } on UnsupportedASN1TagException {
        throw const OPlusAccountException('oplus_account_response_invalid');
      }
    }
    throw const OPlusAccountException('oplus_account_response_invalid');
  }

  Future<OPlusBusinessAuthorization> authorize(
    OPlusAccountSession session,
    OPlusAccountSdkContext context,
  ) async {
    await initialize(context);
    final data = await _post(
      'authorization/v1/token/authorize',
      {'envInfo': context.environment()},
      context: context,
      authentication: {'X-AcIdToken': session.idToken},
    );
    try {
      return OPlusBusinessAuthorization.fromSdkResponse(
        data,
        userId: session.userId,
        deviceId: session.deviceId,
      );
    } on FormatException {
      throw const OPlusAccountException('oplus_account_response_invalid');
    }
  }

  Future<OPlusAccountSession> refresh(
    OPlusAccountSession session,
    OPlusAccountSdkContext context,
  ) async {
    await initialize(context);
    final data = await _post(
      'authorization/v1/token/refresh',
      {
        'ssoid': session.userId,
        'packages': [OPlusAccountSdkContext.profile['businessPackage']],
        'envInfo': context.environment(),
      },
      context: context,
      authentication: {
        'X-Token': session.accessToken,
        'X-AcRefreshToken': session.refreshToken,
        if (session.primaryToken.isNotEmpty)
          'X-AcPrimaryToken': session.primaryToken,
        if (session.refreshTicket.isNotEmpty)
          'X-AcRefreshTicket': session.refreshTicket,
      },
    );
    try {
      final token = data['v3TokenResp'];
      if (token is! Map) throw const FormatException();
      return OPlusAccountSession.fromLoginResponse({
        ...session.toJson(),
        'accountToken': token,
        if (data['deviceId'] is String &&
            (data['deviceId'] as String).isNotEmpty)
          'deviceId': data['deviceId'],
        if (data['secondaryTokenMap'] != null)
          'secondaryTokenMap': data['secondaryTokenMap'],
      });
    } on FormatException {
      throw const OPlusAccountException('oplus_account_response_invalid');
    }
  }

  void close() => _dio.close(force: true);
}
