import 'package:oronbox/src/device/core/ble_requirement.dart';
import 'package:oronbox/src/device/core/connect_type.dart';
import 'package:oronbox/src/device/core/device_kind.dart';
import 'package:oronbox/src/device/xiaomi/xiaomi_device_catalog.dart';
import 'package:oronbox/src/device/zeppos/zeppos_device_catalog.dart';

class DeviceProfile {
  const DeviceProfile({
    required this.id,
    required this.kind,
    required this.namePattern,
    required this.illustrationAsset,
    required this.preferredConnectType,
    required this.bleRequiredCharacteristics,
    this.fixedTransport = false,
    this.bleDesiredMtu = 517,
    this.supportsApps = true,
    this.supportsStorage = true,
    this.supportsMedia = true,
    this.bleAttemptPair = true,
    this.classicServiceUuid,
    this.classicFallbackChannels = const [5, 1],
  });

  final String id;
  final DeviceKind? kind;
  final RegExp namePattern;
  final String illustrationAsset;
  final ConnectType preferredConnectType;
  final bool fixedTransport;
  final List<BleRequiredCharacteristic> bleRequiredCharacteristics;
  final int? bleDesiredMtu;
  final bool supportsApps;
  final bool supportsStorage;
  final bool supportsMedia;
  final bool bleAttemptPair;
  final String? classicServiceUuid;
  final List<int> classicFallbackChannels;

  String transportFor(String requested) => fixedTransport || requested.isEmpty
      ? preferredConnectType.name
      : requested;

  bool matches(String name) => namePattern.hasMatch(name);
}

class DeviceRegistry {
  const DeviceRegistry._();

  static const _roundWatchAsset = 'assets/images/devices/round-watch.svg';
  static const _capsuleBandAsset = 'assets/images/devices/capsule-band.svg';
  static const _wideSquareBandAsset =
      'assets/images/devices/wide-square-band.svg';

  static final List<DeviceProfile> profiles = [
    DeviceProfile(
      id: 'xiaomi-band-8',
      supportsApps: false,
      supportsStorage: false,
      supportsMedia: false,
      kind: DeviceKind.xiaomi,
      fixedTransport: true,
      namePattern: RegExp(
        r'^(?:Xiaomi Smart Band 8(?: (?:NFC|Disney))?(?: [A-Z0-9]{4})?|小米手环8(?: NFC)?)$',
        caseSensitive: false,
      ),
      illustrationAsset: _capsuleBandAsset,
      preferredConnectType: ConnectType.ble,
      bleRequiredCharacteristics: xiaomiBleV1RequiredCharacteristics,
      bleDesiredMtu: 512,
      bleAttemptPair: false,
    ),
    DeviceProfile(
      id: 'redmi-band',
      kind: DeviceKind.xiaomi,
      fixedTransport: true,
      bleRequiredCharacteristics: xiaomiRequiredBleCharacteristics,
      namePattern: RegExp(r'Redmi Band \w', caseSensitive: false),
      illustrationAsset: 'assets/images/devices/narrow-square-band.svg',
      preferredConnectType: ConnectType.spp,
    ),
    DeviceProfile(
      id: 'redmi-watch',
      kind: DeviceKind.xiaomi,
      fixedTransport: true,
      bleRequiredCharacteristics: xiaomiRequiredBleCharacteristics,
      namePattern: RegExp(r'Redmi Watch \w', caseSensitive: false),
      illustrationAsset: 'assets/images/devices/square-watch.svg',
      preferredConnectType: ConnectType.spp,
    ),
    DeviceProfile(
      id: 'xiaomi-band-pro',
      kind: DeviceKind.xiaomi,
      fixedTransport: true,
      bleRequiredCharacteristics: xiaomiRequiredBleCharacteristics,
      namePattern: RegExp(
        r'Xiaomi Smart Band \w\w? Pro .{4}|小米手环\w\w? Pro',
        caseSensitive: false,
      ),
      illustrationAsset: 'assets/images/devices/wide-square-band.svg',
      preferredConnectType: ConnectType.spp,
    ),
    DeviceProfile(
      id: 'xiaomi-band',
      kind: DeviceKind.xiaomi,
      fixedTransport: true,
      bleRequiredCharacteristics: xiaomiRequiredBleCharacteristics,
      namePattern: RegExp(
        r'Xiaomi Smart Band \w\w? ?\S{4}?|小米手环\w\w?',
        caseSensitive: false,
      ),
      illustrationAsset: 'assets/images/devices/capsule-band.svg',
      preferredConnectType: ConnectType.spp,
    ),
    DeviceProfile(
      id: 'xiaomi-watch-s',
      kind: DeviceKind.xiaomi,
      fixedTransport: true,
      bleRequiredCharacteristics: xiaomiRequiredBleCharacteristics,
      namePattern: RegExp(
        r'Xiaomi Watch S\w(?: Pro)? (?:eSIM )?\S{4}',
        caseSensitive: false,
      ),
      illustrationAsset: _roundWatchAsset,
      preferredConnectType: ConnectType.spp,
    ),
    DeviceProfile(
      id: 'zeppos',
      supportsStorage: false,
      kind: DeviceKind.zepp,
      namePattern: RegExp(
        r'(Amazfit|Zepp|Mi Band 7|Amazfit Band 7|Amazfit GTR|Amazfit GTS|Amazfit T-Rex|Amazfit Balance|Amazfit Active|Amazfit Cheetah|Amazfit Bip)',
        caseSensitive: false,
      ),
      illustrationAsset: _roundWatchAsset,
      preferredConnectType: ConnectType.ble,
      bleRequiredCharacteristics: [
        BleRequiredCharacteristic(
          serviceUuid: '00001530-0000-3512-2118-0009af100700',
          characteristicUuid: '00000017-0000-3512-2118-0009af100700',
          label: 'zeppos chunked 2021 read',
        ),
        BleRequiredCharacteristic(
          serviceUuid: '00001530-0000-3512-2118-0009af100700',
          characteristicUuid: '00000016-0000-3512-2118-0009af100700',
          label: 'zeppos chunked 2021 write',
        ),
      ],
      // Gadgetbridge starts the protocol encoder at MTU 23; it does not ask
      // the operating system to negotiate MTU 23 before authentication.
      bleDesiredMtu: null,
      // ZeppOS performs its own endpoint 0x0082 authkey handshake. A system
      // bond is not a prerequisite and can leave UniversalBle.pair hanging.
      bleAttemptPair: false,
      classicServiceUuid: '00000022-0000-3512-2118-0009af100700',
      // BTBR is discovered through its Zepp OS service UUID. Guessed RFCOMM
      // channels belong to unrelated SPP implementations and only turn one
      // failed BTBR attempt into a long sequence of timeouts.
      classicFallbackChannels: const [],
    ),
  ];

  static DeviceProfile resolve(String name) {
    for (final profile in profiles) {
      if (profile.matches(name)) return profile;
    }
    return unknown;
  }

  // Old records and external resource keys encoded the platform in codename.
  static ({DeviceKind? kind, String? code}) decodeCode(String? value) {
    final code = value?.trim();
    if (code == null || code.isEmpty) return (kind: null, code: null);
    if (code.startsWith('oplus:')) return (kind: DeviceKind.oplus, code: null);
    if (code.startsWith('zepp:')) {
      return (kind: DeviceKind.zepp, code: code.substring(5));
    }
    return (kind: null, code: code);
  }

  static Map<String, dynamic> decodeRecord(Map<String, dynamic> json) {
    final legacy = decodeCode(json['codename'] as String?);
    final explicit = deviceKindFromString(json['kind']?.toString() ?? '');
    if (json['kind'] != null && explicit == null ||
        explicit != null && legacy.kind != null && explicit != legacy.kind) {
      throw const FormatException('Invalid device platform');
    }
    final name = json['name'] as String;
    final kind =
        explicit ??
        legacy.kind ??
        (name == 'Web Serial' &&
                json['connectType'] == 'spp' &&
                (json['addr'] as String).startsWith('web-serial:')
            ? DeviceKind.xiaomi
            : resolveIdentity(name: name, codename: legacy.code).kind);
    return {...json, 'kind': kind?.name, 'codename': legacy.code};
  }

  static ZeppOsDeviceCatalogEntry? zeppEntry(String name, String? code) {
    if (code != null) {
      for (final device in zeppOsDeviceCatalog) {
        if (device.id == code) return device;
      }
    }
    return zeppOsDeviceForBluetoothName(name);
  }

  static DeviceProfile resolveIdentity({
    required String name,
    String? codename,
    DeviceKind? kind,
  }) {
    final legacy = decodeCode(codename);
    kind ??= legacy.kind;
    if (kind == DeviceKind.oplus) return oplus;
    final code = legacy.code;
    final knownXiaomi = kind == DeviceKind.zepp
        ? null
        : xiaomiWearableIdentityForCodename(code);
    final zepp = kind == DeviceKind.xiaomi || knownXiaomi != null
        ? null
        : zeppEntry(name, code);
    if (kind == DeviceKind.zepp || kind == null && zepp != null) {
      return zepp == null ? _profileById('zeppos') : _zeppOsProfile(zepp);
    }
    final identity =
        knownXiaomi ??
        normalizeXiaomiWearableIdentity(code) ??
        normalizeXiaomiWearableIdentity(name);
    if (identity != null) {
      if (identity.protocol == XiaomiWearableProtocol.bleV1) {
        return _profileById('xiaomi-band-8');
      }
      final family = _resolveFamily(identity.family);
      return family.kind == null ? _genericXiaomi : family;
    }
    final profile = resolve(name);
    if (kind == DeviceKind.xiaomi && profile.kind != kind) {
      return _genericXiaomi;
    }
    return profile;
  }

  static DeviceProfile _resolveFamily(XiaomiWearableFamily family) {
    return switch (family) {
      XiaomiWearableFamily.band => _profileById('xiaomi-band'),
      XiaomiWearableFamily.bandPro => _profileById('xiaomi-band-pro'),
      XiaomiWearableFamily.redmiWatch => _profileById('redmi-watch'),
      XiaomiWearableFamily.xiaomiWatch => _profileById('xiaomi-watch-s'),
      XiaomiWearableFamily.unknown => unknown,
    };
  }

  static DeviceProfile _zeppOsProfile(ZeppOsDeviceCatalogEntry device) {
    final base = _profileById('zeppos');
    return DeviceProfile(
      id: base.id,
      supportsStorage: base.supportsStorage,
      supportsApps: base.supportsApps,
      supportsMedia: base.supportsMedia,
      kind: base.kind,
      namePattern: base.namePattern,
      illustrationAsset: switch (device.illustration) {
        ZeppOsDeviceIllustration.watch => _roundWatchAsset,
        ZeppOsDeviceIllustration.band => _capsuleBandAsset,
        ZeppOsDeviceIllustration.bandPro => _wideSquareBandAsset,
      },
      preferredConnectType: base.preferredConnectType,
      bleRequiredCharacteristics: base.bleRequiredCharacteristics,
      bleDesiredMtu: base.bleDesiredMtu,
      bleAttemptPair: base.bleAttemptPair,
      classicServiceUuid: base.classicServiceUuid,
      classicFallbackChannels: base.classicFallbackChannels,
    );
  }

  static DeviceProfile _profileById(String id) {
    return profiles.firstWhere((profile) => profile.id == id);
  }

  static final oplus = DeviceProfile(
    id: 'oplus',
    kind: DeviceKind.oplus,
    namePattern: RegExp(r'(?!)'),
    illustrationAsset: _roundWatchAsset,
    preferredConnectType: ConnectType.spp,
    bleRequiredCharacteristics: const [],
    bleAttemptPair: false,
    classicFallbackChannels: const [],
  );

  static DeviceProfile resolveAdvertisement(
    String name,
    Iterable<String> services, {
    DeviceKind? previous,
  }) {
    final zepp = _profileById('zeppos');
    final uuid = zepp.bleRequiredCharacteristics.first.serviceUuid.replaceAll(
      '-',
      '',
    );
    final advertised = services.any((value) {
      final compact = value.replaceAll('-', '').toLowerCase();
      return compact == uuid ||
          compact == uuid.substring(0, 8) ||
          compact == uuid.substring(4, 8);
    });
    return resolveIdentity(
      name: name,
      kind: advertised ? DeviceKind.zepp : previous,
    );
  }

  static bool supportsZeppGatt(
    bool Function(BleRequiredCharacteristic) supports,
  ) => _profileById('zeppos').bleRequiredCharacteristics.every(supports);

  static final _genericXiaomi = DeviceProfile(
    id: 'xiaomi',
    bleRequiredCharacteristics: xiaomiRequiredBleCharacteristics,
    kind: DeviceKind.xiaomi,
    namePattern: RegExp(r'(?!)'),
    illustrationAsset: _roundWatchAsset,
    preferredConnectType: ConnectType.spp,
  );

  static final unknown = DeviceProfile(
    id: 'unknown',
    kind: null,
    namePattern: RegExp(r'.*'),
    illustrationAsset: _roundWatchAsset,
    preferredConnectType: ConnectType.spp,
    // Unknown BLE devices must be connected far enough to discover services;
    // their protocol is selected from actual characteristics afterwards.
    bleRequiredCharacteristics: const [],
  );
}
