import 'dart:async';
import 'dart:typed_data';

import 'package:oronbox/src/device/core/entity.dart';
import 'package:oronbox/src/device/core/event_bus.dart';
import 'package:oronbox/src/device/core/system.dart';

import '../oplus_device_factory.dart';
import '../protocol/generated/device_management.pb.dart' as pb;
import 'oplus_info_system.dart';

class OPlusFindDeviceSystem extends System {
  StreamSubscription<OPlusMessage>? _messages;
  StreamSubscription<TransportDisconnected>? _disconnect;
  Timer? _timer, _phoneTimer;
  bool _closed = false;

  @override
  void attach(DeviceEntity entity) {
    super.attach(entity);
    _messages = (entity.transport as OPlusSessionTransport).messages.listen((
      m,
    ) {
      if (m.service != 1) return;
      if (m.command == 15 && m.payload.length == 4) {
        if (_phoneTimer == null) {
          entity.emit(
            FindPhoneRequested(
              deviceId: entity.id,
              finding: true,
              oneShot: true,
            ),
          );
        }
        unawaited(_phoneReply(0));
        _phoneTimer ??= Timer(const Duration(seconds: 60), () {
          _phoneTimer = null;
          entity.emit(FindPhoneRequested(deviceId: entity.id, finding: false));
          unawaited(_phoneReply(1));
        });
      } else if ((m.command == 40 || m.command == 57) && m.payload.isEmpty) {
        _publish(false);
      }
    });
    _disconnect = entity.on<TransportDisconnected>().listen((_) {
      _publish(false);
      unawaited(dispose());
    });
  }

  Future<void> setFinding(bool finding) async {
    if (_closed) throw StateError('OPlus finder closed');
    await (entity.transport as OPlusSessionTransport).sendMessage((
      service: 1,
      command: 40,
      payload: finding
          ? pb.FindDevice(status: 1).writeToBuffer()
          : Uint8List(0),
    ));
    if (_closed) return;
    _publish(finding);
    if (finding) {
      _timer = Timer(const Duration(minutes: 3), () {
        unawaited(
          setFinding(false).catchError((Object _) {
            _publish(false);
          }),
        );
      });
    }
  }

  Future<void> _phoneReply(int result) async {
    if (_closed) return;
    try {
      await (entity.transport as OPlusSessionTransport).sendMessage((
        service: 1,
        command: 52,
        payload: result == 0
            ? Uint8List(0)
            : pb.FindDevice(status: result).writeToBuffer(),
      ));
    } catch (_) {
      // Disconnection releases the local alert through dispose.
    }
  }

  Future<void> setFindingPhone(bool finding) async {
    if (finding) return;
    _phoneTimer?.cancel();
    _phoneTimer = null;
    entity.emit(FindPhoneRequested(deviceId: entity.id, finding: false));
    await _phoneReply(1);
  }

  void _publish(bool finding) {
    if (_closed) return;
    _timer?.cancel();
    _timer = null;
    entity.eventBus.emit(
      FindWearableUpdated(deviceId: entity.id, finding: finding),
    );
  }

  @override
  void onData(Uint8List data) {}

  @override
  Future<void> dispose() async {
    if (_closed) return;
    _closed = true;
    _phoneTimer?.cancel();
    _phoneTimer = null;
    entity.emit(FindPhoneRequested(deviceId: entity.id, finding: false));
    _timer?.cancel();
    _timer = null;
    await _messages?.cancel();
    await _disconnect?.cancel();
    _messages = null;
    _disconnect = null;
  }
}
