import 'dart:typed_data';

import 'package:oronbox/src/device/core/system.dart';

import '../protocol/generated/device_management.pb.dart' as dm;
import '../protocol/generated/music.pb.dart' as music;
import 'oplus_request_system.dart';

class OPlusSettingsSystem extends System {
  Future<Uint8List> _exchange(int service, int command, Uint8List data) =>
      entity.system<OPlusRequestSystem>()!.exchange(service, command, data);

  Future<dm.SettingsCenter> readCenter({required bool quick}) async =>
      dm.SettingsCenter.fromBuffer(
        await _exchange(1, quick ? 74 : 47, Uint8List(0)),
      );

  Future<dm.SettingsCenter> setCenter({
    required bool quick,
    required List<({int id, int state})> items,
  }) async {
    final prior = await readCenter(quick: quick);
    final records = {for (final item in prior.data) item.id: item};
    if (records.length != items.length ||
        items.map((i) => i.id).toSet().length != items.length ||
        items.any(
          (i) => !records.containsKey(i.id) || (i.state != 0 && i.state != 1),
        )) {
      throw ArgumentError('Settings must retain all device entries');
    }
    for (var index = 0; index < items.length; index++) {
      final item = items[index];
      final fixed = quick ? item.id == 0 || item.id == 25 : item.id == 5;
      if (fixed && item.state != records[item.id]!.state ||
          quick && item.id == 0 && index != 0) {
        throw ArgumentError('Fixed device setting cannot change');
      }
    }
    final update = prior.deepCopy()..data.clear();
    update.data.addAll(
      items.map((item) => records[item.id]!.deepCopy()..state = item.state),
    );
    final reply = dm.CommonError.fromBuffer(
      await _exchange(1, quick ? 75 : 48, update.writeToBuffer()),
    );
    if (!reply.hasErrorCode() || reply.errorCode != 100000) {
      throw StateError('OPlus settings rejected (${reply.errorCode})');
    }
    final confirmed = await readCenter(quick: quick);
    if (confirmed.data.length != items.length ||
        List.generate(
          items.length,
          (i) =>
              confirmed.data[i].id != items[i].id ||
              confirmed.data[i].state != items[i].state,
        ).contains(true)) {
      throw StateError('OPlus settings readback mismatch');
    }
    return confirmed;
  }

  Future<bool> musicControl([bool? enabled]) async {
    if (enabled != null) {
      await _exchange(
        8,
        16,
        music.DeviceMusicControlConfig(
          type: 1,
          showControlView: enabled,
        ).writeToBuffer(),
      );
    }
    final reply = music.DeviceMusicControlConfig.fromBuffer(
      await _exchange(
        8,
        16,
        music.DeviceMusicControlConfig(type: 0).writeToBuffer(),
      ),
    );
    if (!reply.hasShowControlView() ||
        enabled != null && reply.showControlView != enabled) {
      throw StateError('OPlus music control readback mismatch');
    }
    return reply.showControlView;
  }

  @override
  void onData(Uint8List data) {}
}
