import 'dart:typed_data';

import 'package:oronbox/src/core/logging/logging_service.dart';
import 'package:oronbox/src/device/core/system.dart';

import '../oplus_session_transport.dart';

class OPlusScreenshotSystem extends System {
  OPlusScreenshotSystem(this.active);
  static final _log = getLogger('OPlusScreenshotSystem');
  final Future<OPlusSession> Function() active;
  OPlusSession? _receiving;
  bool _busy = false, _closed = false;

  Future<Uint8List> capture() async {
    if (_busy || _closed) throw StateError('OPlus screenshot unavailable');
    _busy = true;
    try {
      final session = await active();
      if (_closed) throw StateError('OPlus screenshot disposed');
      _receiving = session;
      await session.openService(26);
      final captureResponse = session.messages.firstWhere(
        (message) => message.service == 26 && message.command == 1,
      );
      _log.info('screenshot request started');
      final bytes = await session.fileReceiver.receive(
        fileInfo: 'watch_screen_shot',
        reportProgress: true,
        request: () async {
          await session.sendMessage((
            service: 26,
            command: 3,
            payload: Uint8List(0),
          ));
          await captureResponse.timeout(const Duration(seconds: 10));
          await session.openService(103);
        },
      );
      _receiving = null;
      _log.info('screenshot file received: ${bytes.length} bytes');
      return bytes;
    } catch (error, stackTrace) {
      _log.warning('screenshot transfer failed', error, stackTrace);
      rethrow;
    } finally {
      _receiving = null;
      _busy = false;
    }
  }

  @override
  Future<void> dispose() async {
    _closed = true;
    await _receiving?.fileReceiver.cancel();
  }

  @override
  void onData(Uint8List data) {}
}
