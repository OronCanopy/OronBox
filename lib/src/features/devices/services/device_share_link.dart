import 'package:oronbox/src/device/core/device_kind.dart';
import 'package:oronbox/src/device/core/device_profile.dart';
import 'package:oronbox/src/device/oplus/oplus_credentials.dart';
import 'package:oronbox/src/core/models/bt_models.dart';

class DeviceShareLink {
  const DeviceShareLink._();

  static Uri build(DeviceRecord device) {
    return Uri(
      scheme: 'https',
      host: 'oronbox.zxor.org',
      path: '/open',
      queryParameters: _parameters(device),
    );
  }

  static Uri buildDeepLink(DeviceRecord device) {
    return Uri(
      scheme: 'oronbox',
      host: 'open',
      queryParameters: _parameters(device),
    );
  }

  static Uri buildAstroBoxCompatible(DeviceRecord device) {
    return Uri(
      scheme: 'https',
      host: 'astrobox.online',
      path: '/open',
      queryParameters: _parameters(device),
    );
  }

  static Map<String, String> _parameters(DeviceRecord device) {
    final profile = device.profile;
    final kind = profile.kind;
    final transport = device.connectType.isEmpty
        ? profile.preferredConnectType.name
        : device.connectType.toLowerCase();
    return {
      'source': 'deviceQr',
      'name': device.name,
      'mac': (_formatMac(device.addr) ?? device.addr).replaceAll(':', ''),
      if (kind == DeviceKind.oplus) ...{
        'brand': 'oplus',
        'transport': transport,
        'authkey': OPlusCredentials.normalize(device.authkey ?? ''),
      } else ...{
        if (kind != null &&
            (kind == DeviceKind.zepp ||
                transport == 'ble' ||
                kind != DeviceKind.xiaomi)) ...{
          'kind': kind.name,
          'transport': transport,
        },
        if (device.authkey case final authkey? when authkey.isNotEmpty)
          'authkey': authkey,
      },
    };
  }

  static DeviceRecord? parse(String value) {
    final raw = value.trim();
    final question = raw.indexOf('?');
    final query = (question >= 0 ? raw.substring(question + 1) : raw)
        .split('#')
        .first;
    if (RegExp(r'%(?![0-9a-fA-F]{2})').hasMatch(query)) return null;
    try {
      final parameters = Uri.parse('?$query').queryParametersAll;
      for (final key in [
        'name',
        'addr',
        'mac',
        'authkey',
        'brand',
        'kind',
        'credential',
        'transport',
      ]) {
        if ((parameters[key]?.length ?? 0) > 1) return null;
      }
      final name = parameters['name']?.single.trim() ?? '';
      final addresses = <String>{};
      for (final field in ['addr', 'mac']) {
        final value = parameters[field]?.single;
        if (value == null) continue;
        final address = _formatMac(value);
        if (address == null) return null;
        addresses.add(address);
      }
      if (addresses.length != 1) return null;
      final addr = addresses.single;
      final brand = parameters['brand']?.single;
      if (brand != null && brand != 'oplus') return null;
      final kind = deviceKindFromString(parameters['kind']?.single ?? '');
      if (kind == DeviceKind.oplus || kind != null && brand != null) {
        return null;
      }
      if (brand == 'oplus') {
        final transport = parameters['transport']?.single ?? 'spp';
        final credential = parameters['authkey']?.single;
        if (name.isEmpty ||
            credential == null ||
            !['spp', 'ble'].contains(transport) ||
            parameters.containsKey('credential')) {
          return null;
        }
        return DeviceRecord(
          name: name,
          addr: addr,
          connectType: transport,
          kind: DeviceKind.oplus,
          authkey: OPlusCredentials.normalize(credential),
          disconnected: true,
        );
      }
      final transport = parameters['transport']?.single;
      if (parameters.containsKey('credential') ||
          transport != null &&
              (kind == null || !['spp', 'ble'].contains(transport))) {
        return null;
      }
      final authkey = parameters['authkey']?.single.trim() ?? '';
      if (name.isEmpty ||
          (authkey.isNotEmpty &&
              !RegExp(r'^[0-9a-fA-F]{32}$').hasMatch(authkey))) {
        return null;
      }
      final profile = DeviceRegistry.resolveIdentity(name: name, kind: kind);
      return DeviceRecord(
        name: name,
        kind: profile.kind,
        addr: addr,
        connectType: transport ?? profile.preferredConnectType.name,
        authkey: authkey,
        disconnected: true,
      );
    } on OPlusConnectionException {
      return null;
    } on FormatException {
      return null;
    }
  }

  static String? _formatMac(String value) {
    final raw = value.trim();
    if (!RegExp(
      r'^(?:[0-9a-fA-F]{12}|(?:[0-9a-fA-F]{2}:){5}[0-9a-fA-F]{2}|(?:[0-9a-fA-F]{2}-){5}[0-9a-fA-F]{2})$',
    ).hasMatch(raw)) {
      return null;
    }
    final compact = raw.replaceAll(RegExp('[:-]'), '').toUpperCase();
    return List.generate(
      6,
      (index) => compact.substring(index * 2, index * 2 + 2),
    ).join(':');
  }
}
