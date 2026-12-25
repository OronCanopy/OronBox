import 'dart:async';
import 'dart:typed_data';

import 'package:oronbox/src/device/core/entity.dart';
import 'package:oronbox/src/device/core/event_bus.dart';
import 'package:oronbox/src/device/core/protocol_request_system.dart';

import '../oplus_device_factory.dart';
import '../oplus_session_transport.dart';
import 'oplus_info_system.dart';

class OPlusRequestSystem extends ProtocolRequestSystem {
  OPlusRequestSystem(this.active);
  final Future<OPlusSession> Function() active;
  StreamSubscription<OPlusMessage>? _messages;

  @override
  void attach(DeviceEntity entity) {
    super.attach(entity);
    _messages = (entity.transport as OPlusSessionTransport).messages.listen((
      m,
    ) {
      entity.eventBus.emit(
        ProtocolPacketReceived(
          deviceId: entity.id,
          protocol: 'oplus',
          channel: (m.service << 16) | m.command,
          payload: m.payload,
        ),
      );
    });
  }

  Future<Uint8List> exchange(
    int service,
    int command,
    Uint8List payload,
  ) async {
    final session = await active();
    if (!session.supportsService(service)) {
      throw UnsupportedError('OPlus service $service unavailable');
    }
    return request(
      channel: (service << 16) | command,
      send: () => session.sendMessage((
        service: service,
        command: command,
        payload: payload,
      )),
      timeout: const Duration(seconds: 10),
    );
  }

  @override
  Future<void> dispose() async {
    await super.dispose();
    await _messages?.cancel();
    _messages = null;
  }
}
