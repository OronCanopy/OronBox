import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:pointycastle/asn1.dart';
import 'package:pointycastle/export.dart' hide Digest;
import 'package:oronbox/src/features/accounts/services/oplus_health_cloud_cipher.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/features/accounts/models/oplus_account_session.dart';
import 'package:oronbox/src/features/accounts/services/oplus_health_cloud_client.dart';

import '../../../support/oplus_sdk_test_server.dart';

class _Server implements HttpClientAdapter {
  static const cloudKey = '0123456789abcdef0123456789abcdef';
  static final pair = _pair();
  static AsymmetricKeyPair<RSAPublicKey, RSAPrivateKey> _pair() {
    final random = FortunaRandom()
      ..seed(KeyParameter(Uint8List.fromList(List.generate(32, (i) => i + 1))));
    final generator = RSAKeyGenerator()
      ..init(
        ParametersWithRandom(
          RSAKeyGeneratorParameters(BigInt.from(65537), 2048, 16),
          random,
        ),
      );
    final result = generator.generateKeyPair();
    return AsymmetricKeyPair(result.publicKey, result.privateKey);
  }

  static String get publicKey => base64Encode(
    ASN1Sequence(
      elements: [
        ASN1Sequence(
          elements: [
            ASN1ObjectIdentifier.fromIdentifierString('1.2.840.113549.1.1.1'),
            ASN1Null(),
          ],
        ),
        ASN1BitString(
          stringValues: ASN1Sequence(
            elements: [
              ASN1Integer(pair.publicKey.modulus),
              ASN1Integer(pair.publicKey.exponent),
            ],
          ).encode(),
        ),
      ],
    ).encode(),
  );
  final requests = <RequestOptions>[];
  Object? body = <Object?>[];
  int code = 0, exchanges = 0;
  bool rotate = false, tamper = false;
  String? fixtureCiphertext;
  String encrypt(Object? value, String key) {
    final iv = Uint8List.fromList(List.generate(16, (i) => i));
    final cipher = GCMBlockCipher(AESEngine())
      ..init(
        true,
        AEADParameters(
          KeyParameter(Uint8List.fromList(utf8.encode(key))),
          128,
          iv,
          Uint8List(0),
        ),
      );
    return base64Encode([
      ...iv,
      ...cipher.process(Uint8List.fromList(utf8.encode(jsonEncode(value)))),
    ]);
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? stream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (options.path.endsWith('/exchangeSymmetricKey')) {
      exchanges++;
      final rsa = PKCS1Encoding(RSAEngine())
        ..init(false, PrivateKeyParameter<RSAPrivateKey>(pair.privateKey));
      final plain = jsonDecode(
        utf8.decode(rsa.process(base64Decode(options.data as String))),
      ) as Map;
      expect(plain['encryptionAlgorithm'], 4);
      expect(plain['firstExchangeKey'], 1);
      expect(plain['mobileUniqueId'], '0000000000000000');
      final bootstrap = plain['symmetricKey'] as String;
      if (rotate && exchanges == 1) {
        return ResponseBody.fromString(
          jsonEncode({
            'errorCode': 22702,
            'body': encrypt({
              'publicKey': publicKey,
              'publicKeyVersion': 123,
            }, bootstrap),
          }),
          200,
        );
      }
      return ResponseBody.fromString(
        jsonEncode({
          'errorCode': 0,
          'body': encrypt({
            'symmetricKey': cloudKey,
            'encryptionAlgorithm': 4,
          }, bootstrap),
        }),
        200,
      );
    }
    var ciphertext = fixtureCiphertext ?? encrypt(body, cloudKey);
    if (tamper) {
      final bytes = base64Decode(ciphertext);
      bytes[bytes.length - 1] ^= 1;
      ciphertext = base64Encode(bytes);
    }
    return ResponseBody.fromString(
      jsonEncode({'errorCode': code, 'body': ciphertext}),
      200,
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late _Server server;
  late OPlusHealthCloudClient client;
  setUp(() {
    server = _Server();
    final dio = Dio(BaseOptions(baseUrl: 'https://fixture.test/sporthealth/'))
      ..httpClientAdapter = server;
    client = OPlusHealthCloudClient(
      authorization: () async => oplusTestBusiness(
        OPlusAccountSession.fromLoginResponse(oplusTestLogin()),
      ),
      dio: dio,
      signingKey: 'fixture-signing-key',
      exchangePublicKey: _Server.publicKey,
      nonce: () => 'fixture-nonce',
      now: () => DateTime.fromMillisecondsSinceEpoch(1234),
    );
  });
  tearDown(() => client.close());

  test(
    'signs the sorted cloud fields and excludes post-signature version fields',
    () async {
      server.body = {'key': 'fixture-challenge'};
      expect(await client.bindKey('fixture-device'), 'fixture-challenge');
      final request = server.requests.last;
      final headers = request.headers;
      const keys = [
        'app-package',
        'app-version',
        'appid',
        'lang',
        'nonce',
        'os-type',
        'risk-sign',
        'timestamp',
        'token',
        'token-auth-id',
      ];
      final canonical = keys.map((key) => '$key=${headers[key]}').join('&');
      final expected = base64Encode(
        Hmac(
          sha256,
          utf8.encode('fixture-signing-key'),
        ).convert(utf8.encode('$canonical${request.data}')).bytes,
      );
      expect(headers['signature'], expected);
      expect(headers['token'], 'fixture-business-access');
      expect(headers['token-auth-id'], 'fixture-device');
      expect(
        OPlusHealthCloudCipher.decrypt(
          _Server.cloudKey,
          request.data as String,
        ),
        {'deviceUniqueId': 'fixture-device'},
      );
      expect(request.followRedirects, false);
      expect(request.uri.path, '/sporthealth/v2/c2s/device/getBindKey');
    },
  );

  test('preserves cloud node metadata without inventing a bearer', () async {
    // AES-GCM vector generated independently with Java javax.crypto.
    server.fixtureCiphertext = 'AAECAwQFBgcICQoLDA0OD729sMStC7d2pduC5M17de6qerCxtsyXkjtgkgYC1mIMbqlhzv3cDyaoQiHcRC4EFEWpxfDufzle/EvBFvoeweBAVAUwIlqMwPY0Jnqc1jnarW/rAFYrXc8EsoW0vIRsz8y/SbphUkkIupl5d3ZzgQwexqLJ';
    final devices = await client.devices();
    expect(devices.single.linkMetadata, 'fixture-metadata');
    expect(devices.single.address, '');
    expect(server.requests.last.data, '');
    expect(server.exchanges, 1);
  });

  test(
    'rejects incomplete watch proof before sending a bind request',
    () async {
      await expectLater(
        client.bindDevice({'deviceUniqueId': 'device', 'model': 'model'}),
        throwsArgumentError,
      );
      expect(server.requests, isEmpty);
    },
  );

  test('requires cloud success and a binding owner', () async {
    final detail = {
      'deviceUniqueId': 'device',
      'model': 'model',
      'bindKey': 'challenge',
      'sign': 'proof',
    };
    server.body = {'ssoid': 'owner'};
    expect(await client.bindDevice(detail), 'owner');
    server.code = 10101;
    await expectLater(
      client.devices(),
      throwsA(
        predicate(
          (Object e) => e.toString() == 'oplus_account_authorization_failed',
        ),
      ),
    );
  });
  test(
    'coalesces exchange, rotates the public key and rejects a modified GCM tag',
    () async {
      server.rotate = true;
      await Future.wait([client.devices(), client.devices()]);
      expect(server.exchanges, 2);
      expect(server.requests.last.headers['app-key-version'], '123');
      server.tamper = true;
      await expectLater(
        client.devices(),
        throwsA(
          predicate(
            (Object error) =>
                error.toString() == 'oplus_account_response_invalid',
          ),
        ),
      );
      expect(server.exchanges, 2);
    },
  );
}
