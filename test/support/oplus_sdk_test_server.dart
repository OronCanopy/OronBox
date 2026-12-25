import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as hash;
import 'package:dio/dio.dart';
import 'package:oronbox/src/features/accounts/models/oplus_account_session.dart';
import 'package:oronbox/src/features/accounts/models/oplus_business_authorization.dart';
import 'package:oronbox/src/features/accounts/services/oplus_account_sdk_context.dart';
import 'package:pointycastle/asn1.dart';
import 'package:pointycastle/export.dart';

Map<String, Object?> oplusTestLogin({String user = 'fixture-user'}) => {
  'ssoid': user,
  'deviceId': 'fixture-device',
  'countryCode': 'CN',
  'userName': 'Fixture',
  'accountToken': {
    'idToken': 'fixture-id',
    'accessToken': 'fixture-access',
    'refreshToken': 'fixture-refresh',
  },
};

Map<String, Object?> oplusTestBusinessResponse({
  int? expires,
  String token = 'fixture-business-access',
}) => {
  'v3BizTokenResp': {
    'idToken': 'fixture-business-id',
    'accessToken': token,
    'refreshToken': 'fixture-business-refresh',
    'accessTokenExp': expires ?? DateTime.utc(2100).millisecondsSinceEpoch,
    'refreshTokenExp': DateTime.utc(2101).millisecondsSinceEpoch,
    'accessTokenRfAdv': 60,
    'refreshTokenRfAdv': 120,
  },
};

OPlusBusinessAuthorization oplusTestBusiness(
  OPlusAccountSession session, {
  int? expires,
  String token = 'fixture-business-access',
}) => OPlusBusinessAuthorization.fromSdkResponse(
  oplusTestBusinessResponse(expires: expires, token: token),
  userId: session.userId,
  deviceId: session.deviceId,
);

typedef OPlusSdkTestRequest = ({
  RequestOptions options,
  Map<String, Object?> body,
});

/// Independently decrypts the wire envelope and acts as the SDK server.
class OPlusSdkTestServer implements HttpClientAdapter {
  OPlusSdkTestServer({this.rotateKey = false});
  final bool rotateKey;
  final wireRequests = <RequestOptions>[];
  final requests = <OPlusSdkTestRequest>[];
  FutureOr<Map<String, Object?>> Function(OPlusSdkTestRequest)? onRequest;
  bool closed = false;

  static final pair = _keyPair();
  static AsymmetricKeyPair<RSAPublicKey, RSAPrivateKey> _keyPair() {
    final random = FortunaRandom()
      ..seed(KeyParameter(Uint8List.fromList(List.generate(32, (i) => i + 1))));
    final generator = RSAKeyGenerator()
      ..init(
        ParametersWithRandom(
          RSAKeyGeneratorParameters(BigInt.from(65537), 1024, 16),
          random,
        ),
      );
    final keys = generator.generateKeyPair();
    return AsymmetricKeyPair(keys.publicKey, keys.privateKey);
  }

  static Uint8List get publicDer {
    final rsa = ASN1Sequence(
      elements: [
        ASN1Integer(pair.publicKey.modulus),
        ASN1Integer(pair.publicKey.exponent),
      ],
    ).encode();
    return ASN1Sequence(
      elements: [
        ASN1Sequence(
          elements: [
            ASN1ObjectIdentifier.fromIdentifierString('1.2.840.113549.1.1.1'),
            ASN1Null(),
          ],
        ),
        ASN1BitString(stringValues: rsa),
      ],
    ).encode();
  }

  Uint8List _unwrap(String value) {
    final cipher = OAEPEncoding(RSAEngine())
      ..init(false, PrivateKeyParameter<RSAPrivateKey>(pair.privateKey));
    return cipher.process(base64Decode(value));
  }

  Uint8List _aes(Uint8List data, Uint8List key, Uint8List iv) =>
      (CTRStreamCipher(
        AESEngine(),
      )..init(true, ParametersWithIV(KeyParameter(key), iv))).process(data);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    wireRequests.add(options);
    if (rotateKey && wireRequests.length == 1) {
      return ResponseBody.fromString(base64Encode(publicDer), 222);
    }
    final parts = (options.data as String).split('.');
    if (parts.length != 3) throw StateError('SDK envelope rejected');
    final key = _unwrap(parts[0]);
    final iv = _unwrap(parts[1]);
    final plaintext = utf8.decode(_aes(base64Decode(parts[2]), key, iv));
    final canonical =
        'requestBody=${hash.md5.convert(utf8.encode(plaintext))}'
        '&requestTime=${options.headers['X-RequestTime']}&signAlgorithm=HMAC1_SK${OPlusAccountSdkContext.profile['sdkAppKey']}';
    final expected = base64Encode(
      hash.Hmac(
        hash.sha1,
        utf8.encode(OPlusAccountSdkContext.profile['sdkTransportKey']!),
      ).convert(utf8.encode(canonical)).bytes,
    );
    if (options.headers['X-Sign'] != expected)
      throw StateError('SDK signature rejected');
    final request = (
      options: options,
      body: (jsonDecode(plaintext) as Map).cast<String, Object?>(),
    );
    requests.add(request);
    final result =
        await onRequest?.call(request) ??
        {
          'code': 200,
          'data': {'version': 1, 'SdkConfig': <String, Object?>{}},
        };
    final encrypted = base64Encode(
      _aes(Uint8List.fromList(utf8.encode(jsonEncode(result))), key, iv),
    );
    return ResponseBody.fromString(
      encrypted,
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) => closed = true;
}
