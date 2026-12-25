import 'dart:async';
import 'dart:typed_data';

import 'package:oronbox/src/device/core/transport.dart';

import 'oplus_device_factory.dart';
import 'oplus_session_transport.dart';
import 'protocol/generated/device_management.pb.dart' as dm;
import 'systems/oplus_info_system.dart';

/// The auxiliary bearer owns run-mode updates for the lifetime of a node.
class OPlusNodeSession
    implements OPlusSessionTransport, TrafficReportingTransport {
  OPlusNodeSession(this.auxiliary, this.openMain, this.cancelMain);

  final OPlusSession auxiliary;
  final Future<OPlusSession> Function(void Function(OPlusSession)) openMain;
  final Future<void> Function() cancelMain;
  OPlusSession? _main, _opening;
  bool _connectingMain = false;
  final _messages = StreamController<OPlusMessage>.broadcast();
  final _incoming = StreamController<Uint8List>.broadcast();
  final _states = StreamController<bool>.broadcast();
  final _subscriptions = <StreamSubscription<dynamic>>[];
  final _mainSubscriptions = <StreamSubscription<dynamic>>[];
  Future<void> _transition = Future.value();
  Future<void>? _closing;
  bool _closed = false;
  int? _mode;

  OPlusSession get _active =>
      (_mode ?? 0) & 3 != 0 ? _main ?? auxiliary : auxiliary;
  @override
  bool get isReady =>
      !_closed &&
      auxiliary.isReady &&
      (((_mode ?? 0) & 3) == 0 || _main?.isReady == true);
  @override
  String get deviceId => auxiliary.deviceId;
  @override
  String get deviceName => auxiliary.deviceName;
  @override
  String get bluetoothAddress => auxiliary.bluetoothAddress;
  @override
  int get linkagePhone => auxiliary.linkagePhone;
  @override
  int get colorOsVersion => auxiliary.colorOsVersion;
  @override
  bool get alternateBatteryCommand => auxiliary.alternateBatteryCommand;
  @override
  Stream<OPlusMessage> get messages => _messages.stream;
  @override
  Stream<Uint8List> get incomingData => _incoming.stream;
  @override
  Stream<LinkTraffic> get traffic => auxiliary.traffic;
  @override
  Stream<bool> get connectionState => _states.stream;

  Future<void> start() async {
    _watch(auxiliary, _subscriptions);
    try {
      final initialMode = await auxiliary.requestWorkMode();
      if (_mode == null) _setMode(initialMode);
      await _settle();
      if (!isReady) throw StateError('OAF node closed');
    } catch (_) {
      await dispose();
      rethrow;
    }
  }

  void _watch(
    OPlusSession session,
    List<StreamSubscription<dynamic>> subscriptions,
  ) {
    subscriptions.add(
      session.messages.listen((message) {
        if (_closed) return;
        if (identical(session, auxiliary) &&
            message.service == 1 &&
            message.command == 35) {
          try {
            final mode = dm.WatchModeInfo.fromBuffer(message.payload);
            if (mode.hasWorkMode()) {
              _setMode(mode.workMode);
            }
          } catch (error, stack) {
            _fail(error, stack);
          }
        }
        _messages.add(message);
      }, onError: _fail),
    );
    subscriptions.add(
      session.incomingData.listen((data) {
        if (!_closed) _incoming.add(data);
      }, onError: _fail),
    );
    subscriptions.add(
      session.connectionState.listen(
        (connected) {
          if (!connected) _lost(session);
        },
        onError: _fail,
        onDone: () {
          _lost(session);
        },
      ),
    );
  }

  void _setMode(int mode) {
    if (_closed || _mode == mode) return;
    _mode = mode;
    _transition = _transition.then((_) async {
      if (_closed) return;
      if ((_mode! & 3) != 0) {
        if (_main != null) return;
        OPlusSession session;
        _connectingMain = true;
        try {
          session = await openMain((pending) {
            _opening = pending;
            if (_closed) unawaited(pending.dispose());
          });
        } catch (_) {
          if (_closed || (_mode! & 3) == 0) return;
          rethrow;
        } finally {
          _connectingMain = false;
          _opening = null;
        }
        if (_closed || (_mode! & 3) == 0) {
          await session.dispose();
          return;
        }
        _main = session;
        _watch(session, _mainSubscriptions);
      }
    });
    // A failed main bearer invalidates the node, as in the official handler.
    unawaited(_transition.then<void>((_) {}, onError: _fail));
  }

  void _lost(OPlusSession session) {
    if (_closed ||
        (!identical(session, auxiliary) && !identical(session, _main))) {
      return;
    }
    if (identical(session, auxiliary) || ((_mode ?? 0) & 3) != 0) {
      _fail(StateError('OAF bearer disconnected'));
    } else if (identical(session, _main)) {
      _main = null;
      final subscriptions = _mainSubscriptions.toList();
      _mainSubscriptions.clear();
      _transition = _transition.then((_) async {
        for (final subscription in subscriptions) {
          await subscription.cancel();
        }
        await session.dispose();
      });
      unawaited(_transition.then<void>((_) {}, onError: _fail));
    }
  }

  Future<void> _settle() async {
    while (true) {
      final pending = _transition;
      await pending;
      if (identical(pending, _transition)) return;
    }
  }

  Future<OPlusSession> activeSession() async {
    await _settle();
    if (!isReady) throw StateError('OAF node closed');
    return _active;
  }

  @override
  Future<void> sendMessage(OPlusMessage message) async {
    await _settle();
    if (!isReady) throw StateError('OAF node closed');
    await _active.sendMessage(message);
  }

  @override
  Future<void> send(Uint8List data) async {
    await _settle();
    if (!isReady) throw StateError('OAF node closed');
    await _active.send(data);
  }

  void _fail(Object error, [StackTrace? stack]) {
    if (_closed) return;
    unawaited(dispose());
  }

  @override
  Future<void> dispose() => _closing ??= _dispose();

  Future<void> _dispose() async {
    _closed = true;
    _states.add(false);
    for (final subscription in [..._subscriptions, ..._mainSubscriptions]) {
      await subscription.cancel();
    }
    if (_connectingMain) {
      await cancelMain();
    }
    await _opening?.dispose();
    await auxiliary.dispose();
    await _main?.dispose();
    await _transition.then<void>((_) {}, onError: (Object _) {});
    unawaited(_messages.close());
    unawaited(_incoming.close());
    unawaited(_states.close());
  }
}
