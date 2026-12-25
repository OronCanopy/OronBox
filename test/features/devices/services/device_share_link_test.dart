import 'package:oronbox/src/device/core/device_kind.dart';

import 'dart:convert';

import 'package:oronbox/src/device/oplus/oplus_credentials.dart';
import 'package:oronbox/src/device/oplus/protocol/generated/oaf_pairing.pb.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/core/models/bt_models.dart';
import 'package:oronbox/src/features/devices/services/device_share_link.dart';

void main() {
  test(
    'OPlus QR retains full case-sensitive reconnect credentials and brand',
    () {
      final credential = base64Encode(
        KscRecord(
          remoteDeviceId: List.filled(6, 1),
          localDeviceId: List.filled(6, 2),
          alias: List.filled(6, 3),
          ksc: List.filled(16, 4),
        ).writeToBuffer(),
      );
      final device = DeviceRecord(
        name: 'Fixture watch',
        addr: 'AA:BB:CC:DD:EE:FF',
        connectType: 'spp',
        kind: DeviceKind.oplus,
        codename: 'fixture-model',
        authkey: credential,
      );
      final link = DeviceShareLink.build(device);
      final imported = DeviceShareLink.parse(link.toString())!;
      expect(imported.kind, DeviceKind.oplus);
      expect(imported.codename, isNull);
      expect(imported.authkey, credential);
      expect(imported.connectType, 'spp');
      final cloudLink = DeviceShareLink.build(device.copyWith(connectType: ''));
      expect(DeviceShareLink.parse(cloudLink.toString())?.connectType, 'spp');
      expect(OPlusCredentials.parse(credential).ksc, List.filled(16, 4));
      expect(DeviceShareLink.parse('$link&brand=oplus'), isNull);
      expect(
        DeviceShareLink.parse(
          link
              .replace(
                queryParameters: {
                  ...link.queryParameters,
                  'authkey': '00' * 16,
                },
              )
              .toString(),
        ),
        isNull,
      );
      expect(
        DeviceShareLink.parse(
          DeviceShareLink.buildAstroBoxCompatible(device).toString(),
        )?.authkey,
        credential,
      );
      expect(
        () => OPlusCredentials.parse(base64Encode(List.filled(42, 0))),
        throwsA(isA<OPlusConnectionException>()),
      );
    },
  );
  test('renamed Zepp devices keep their platform across legacy storage and sharing', () {
    final device = DeviceRecord.fromJson({
      'name': 'Xiaomi Smart Band 8',
      'addr': 'AA:BB:CC:DD:EE:FF',
      'connectType': 'ble',
      'codename': 'zepp:balance',
      'authkey': '01' * 16,
    });
    expect(device.codename, 'balance');
    expect(device.toJson()['kind'], 'zepp');
    expect(device.externalCodename, 'zepp:balance');
    final link = DeviceShareLink.build(device);
    final parsed = DeviceShareLink.parse(link.toString())!;
    expect(parsed.profile.kind, DeviceKind.zepp);
    expect(parsed.connectType, 'ble');
    final legacy = DeviceShareLink.parse(
      'name=Amazfit%20Balance&mac=aabbccddeeff',
    );
    expect(legacy?.connectType, 'ble');
    expect(DeviceShareLink.parse('$link&kind=xiaomi'), isNull);
    expect(
      DeviceRecord.fromJson({
        ...device.toJson(),
        'kind': 'xiaomi',
        'codename': 'm66',
        'name': 'Amazfit Balance',
      }).profile.kind,
      DeviceKind.xiaomi,
    );
  });

  const parameters =
      'source=deviceQr&name=Xiaomi%20Watch%20S5&mac=aabbccddeeff&authkey=0123456789abcdef0123456789abcdef';
  test('recognizes the shared parameter contract independently of the URL', () {
    for (final prefix in [
      'https://astrobox.online/open?',
      'https://oronbox.zxor.org/open?',
      'https://another.example/share?',
      'otherapp://device/import?',
      '?',
      '',
    ]) {
      final device = DeviceShareLink.parse('$prefix$parameters');
      expect(device?.addr, 'AA:BB:CC:DD:EE:FF', reason: prefix);
      expect(device?.name, 'Xiaomi Watch S5');
      expect(device?.authkey, '0123456789abcdef0123456789abcdef');
    }
  });
  test('accepts addr sharing without requiring source or kind', () {
    const fields =
        'name=%E5%B0%8F%E7%B1%B3%E6%89%8B%E7%8E%AF10+NFC%E7%89%88+++&addr=AA%3ABB%3ACC%3ADD%3AEE%3AFF&authkey=0123456789abcdef0123456789abcdef';
    for (final prefix in [
      'https://abox.run/open?source=device&kind=Xiaomi&',
      'https://unrelated.example/anything?',
      '?source=anything&source=ignored&kind=ignored&',
      '',
    ]) {
      final device = DeviceShareLink.parse('$prefix$fields');
      expect(device?.name, '小米手环10 NFC版');
      expect(device?.addr, 'AA:BB:CC:DD:EE:FF');
      expect(device?.authkey, '0123456789abcdef0123456789abcdef');
    }
  });

  test(
    'rejects ambiguous or malformed credentials and unrelated QR values',
    () {
      for (final value in [
        parameters.replaceFirst('aabbccddeeff', 'not-a-mac'),
        parameters.replaceFirst('0123456789abcdef0123456789abcdef', 'invalid'),
        '$parameters&mac=112233445566',
        'https://example.com/ordinary',
        '?source=deviceQr&name=%&mac=aabbccddeeff',
        parameters.replaceFirst('Xiaomi%20Watch%20S5', '%20'),
      ]) {
        expect(DeviceShareLink.parse(value), isNull);
      }
    },
  );
  test(
    'accepts a device without a shared key and ignores unrelated fields',
    () {
      final device = DeviceShareLink.parse(
        '?source=deviceQr&name=Watch&mac=aabbccddeeff&other=ignored',
      );
      expect(device?.addr, 'AA:BB:CC:DD:EE:FF');
      expect(device?.authkey, isEmpty);
    },
  );
  test(
    'accepts equivalent address aliases and rejects conflicting addresses',
    () {
      expect(
        DeviceShareLink.parse('$parameters&addr=aa-bb-cc-dd-ee-ff')?.addr,
        'AA:BB:CC:DD:EE:FF',
      );
      expect(
        DeviceShareLink.parse('$parameters&addr=11:22:33:44:55:66'),
        isNull,
      );
    },
  );

  test('round-trips MAC aliases through all share links', () {
    const device = DeviceRecord(
      name: '手表 & Test',
      addr: 'aa-bb-cc-dd-ee-ff',
      connectType: 'spp',
      authkey: '0123456789abcdef0123456789abcdef',
    );
    for (final mac in ['aa-bb-cc-dd-ee-ff', 'AA:BB:CC:DD:EE:FF']) {
      final shared = device.copyWith(addr: mac);
      for (final link in [
        DeviceShareLink.build(shared),
        DeviceShareLink.buildDeepLink(shared),
        DeviceShareLink.buildAstroBoxCompatible(shared),
      ]) {
        expect(link.queryParameters['mac'], 'AABBCCDDEEFF');
        final parsed = DeviceShareLink.parse(
          link.toString().replaceFirst('AABBCCDDEEFF', mac),
        );
        expect(parsed?.name, device.name);
        expect(parsed?.addr, 'AA:BB:CC:DD:EE:FF');
      }
    }
  });
}
