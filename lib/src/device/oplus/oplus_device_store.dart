import 'dart:convert';

import 'package:oronbox/src/core/services/private_app_state.dart';
import 'package:oronbox/src/device/oplus/models/oplus_cloud_device.dart';

import 'protocol/generated/oaf_pairing.pb.dart' as pb;
import 'oplus_credentials.dart';

/// Node records are device credentials and survive account logout.
class OPlusDeviceStore {
  const OPlusDeviceStore();

  Future<List<OPlusCloudDevice>> load(String userId) async {
    final store = PrivateAppState.instance;
    await store.initialize();
    final raw = store.readString(PrivateAppState.oplusDeviceRecords);
    if (raw == null) return const [];
    final data = jsonDecode(raw);
    if (data is! Map || data[userId] == null) return const [];
    final rows = data[userId];
    if (rows is! List) {
      throw const FormatException('Invalid OPlus node records');
    }
    return rows
        .map(
          (row) =>
              OPlusCloudDevice.fromJson((row as Map).cast<String, Object?>()),
        )
        .toList(growable: false);
  }

  Future<pb.KscRecord?> loadLink(String address) async {
    final store = PrivateAppState.instance;
    await store.initialize();
    final raw = store.readString(PrivateAppState.oplusDeviceRecords);
    if (raw == null) return null;
    final data = jsonDecode(raw) as Map;
    final links = data['_links'];
    final entry = links is Map ? links[_address(address)] : null;
    final encoded = entry is Map ? entry['metadata'] : entry;
    return encoded is String ? OPlusCredentials.parse(encoded) : null;
  }

  Future<bool> linkIsBound(String address) async {
    final store = PrivateAppState.instance;
    await store.initialize();
    final raw = store.readString(PrivateAppState.oplusDeviceRecords);
    if (raw == null) return false;
    final links = (jsonDecode(raw) as Map)['_links'];
    final entry = links is Map ? links[_address(address)] : null;
    return entry is Map && entry['bound'] == true;
  }

  Future<void> saveLink(
    String address,
    pb.KscRecord record, {
    required bool Function() isCurrent,
    bool bound = false,
  }) async {
    if (record.localDeviceId.length != 6 ||
        record.remoteDeviceId.length != 6 ||
        record.alias.length != 6 ||
        record.ksc.length != 16) {
      throw const FormatException('Invalid OAF credentials');
    }
    final store = PrivateAppState.instance;
    await store.initialize();
    for (var attempt = 0; attempt < 3 && isCurrent(); attempt++) {
      final expected = store.readString(PrivateAppState.oplusDeviceRecords);
      final data = expected == null
          ? <String, Object?>{}
          : (jsonDecode(expected) as Map).cast<String, Object?>();
      final links = Map<String, Object?>.from(data['_links'] as Map? ?? {});
      links[_address(address)] = {
        'metadata': base64Encode(record.writeToBuffer()),
        'bound': bound,
      };
      data['_links'] = links;
      if (await store.update(
        {PrivateAppState.oplusDeviceRecords: jsonEncode(data)},
        when: (values) =>
            isCurrent() &&
            values[PrivateAppState.oplusDeviceRecords] == expected,
      )) {
        return;
      }
      if (isCurrent()) {
        await store.reload(key: PrivateAppState.oplusDeviceRecords);
      }
    }
    throw StateError('OAF credential write cancelled');
  }

  static String _address(String address) =>
      address.replaceAll(RegExp('[:-]'), '').toUpperCase();

  Future<bool> replace(
    String userId,
    List<OPlusCloudDevice> devices, {
    required bool Function() isCurrent,
  }) async {
    if (userId.isEmpty) throw ArgumentError('Missing account ID');
    final store = PrivateAppState.instance;
    await store.initialize();
    // Merge inside PrivateAppState's transaction to retain other account nodes.
    String? expected;
    for (var attempt = 0; attempt < 3 && isCurrent(); attempt++) {
      expected = store.readString(PrivateAppState.oplusDeviceRecords);
      final prior = expected == null
          ? <String, Object?>{}
          : (jsonDecode(expected) as Map).cast<String, Object?>();
      final existing = {
        for (final row in (prior[userId] as List? ?? const []))
          if (row is Map) row['deviceUniqueId']: row,
      };
      prior[userId] = devices.map((device) {
        final fields = Map<String, Object?>.from(device.fields);
        final metadata = existing[device.id]?['bleSecretMetadata'];
        if (device.linkMetadata.isEmpty && metadata is String) {
          fields['bleSecretMetadata'] = metadata;
        }
        return fields;
      }).toList();
      final committed = await store.update(
        {PrivateAppState.oplusDeviceRecords: jsonEncode(prior)},
        when: (values) =>
            isCurrent() &&
            values[PrivateAppState.oplusDeviceRecords] == expected,
      );
      if (committed) return true;
      if (isCurrent()) {
        await store.reload(key: PrivateAppState.oplusDeviceRecords);
      }
    }
    return false;
  }
}
