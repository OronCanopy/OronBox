import 'dart:async';
import 'dart:convert';

import '../wasm/wasi_command_session.dart';
import 'script_runtime_assets.dart';

typedef JavaScriptHostCall = FutureOr<Object?> Function(
  String method,
  List<Object?> arguments,
);

/// ZeppOS uses the upstream interpreter with its existing async host contract.
/// Each owner has an independent command and Promise registry.
final class QuickJsWasmRuntime {
  WasiCommandSession? _session;
  StreamSubscription<Map<String, Object?>>? _events;
  Timer? _heartbeat;
  final _pending = <int, Completer<Object?>>{};
  int _nextId = 0;
  int _generation = 0;
  Map<String, Object?> get diagnostics => {
    'engine': 'quickjs-ng-wasi',
    'running': _session != null,
    'operations': _pending.length,
  };

  Future<void> start({
    required String owner,
    required String bootstrap,
    required JavaScriptHostCall hostCall,
  }) async {
    await close();
    final generation = _generation;
    final root = await ScriptRuntimeAssets.quickJs();
    final session = await WasiCommandSession.start(
      owner: owner,
      module: '$root/qjs.wasm',
      arguments: ['qjs', '-m', '/runtime/zeppos.mjs'],
      leases: [root],
      preopens: {'/runtime': root},
    );
    if (generation != _generation) {
      await session.close();
      throw StateError('QuickJS startup cancelled');
    }
    _session = session;
    _events = session.frames.listen(
      (frame) async {
        if (generation != _generation) return;
        if (frame['type'] == 'reply') {
          final request = _pending.remove(frame['id']);
          if (request == null) return;
          if (frame['ok'] == true) {
            request.complete(frame['payload']);
          } else {
            request.completeError(StateError(frame['error'].toString()));
          }
        } else if (frame['type'] == 'host') {
          Object? payload;
          Object? error;
          try {
            payload = await hostCall(
              frame['method'] as String,
              (frame['args'] as List).cast<Object?>(),
            );
          } catch (failure) {
            error = failure;
          }
          if (generation == _generation) {
            session.send({
              'type': 'host-result',
              'id': frame['id'],
              'ok': error == null,
              'payload': payload,
              if (error != null) 'error': error.toString(),
            });
          }
        }
      },
      onError: (Object error, StackTrace stack) {
        if (generation == _generation) {
          _fail(error, stack);
          unawaited(close());
        }
      },
      onDone: () {
        if (generation == _generation) {
          _fail(StateError('JavaScript runtime exited'));
          unawaited(close());
        }
      },
    );
    _heartbeat = Timer.periodic(const Duration(milliseconds: 20), (_) {
      if (identical(_session, session)) {
        try {
          session.send({'type': 'tick'});
        } catch (error) {
          _fail(error);
          unawaited(close());
        }
      }
    });
    try {
      if (bootstrap.isNotEmpty) await evaluate(bootstrap, name: 'bootstrap.js');
    } catch (_) {
      await close();
      rethrow;
    }
  }

  Future<Object?> evaluate(String source, {String name = 'script.js'}) {
    final session = _session;
    if (session == null) {
      return Future.error(StateError('JavaScript runtime closed'));
    }
    final id = ++_nextId;
    final pending = Completer<Object?>();
    _pending[id] = pending;
    try {
      session.send({'type': 'eval', 'id': id, 'source': source});
    } catch (error, stack) {
      _pending.remove(id);
      pending.completeError(error, stack);
    }
    return pending.future;
  }

  Future<Object?> invoke(
    String function, [
    List<Object?> arguments = const [],
  ]) => evaluate(
    'globalThis[${jsonEncode(function)}](...${jsonEncode(arguments)})',
  );

  void _fail(Object error, [StackTrace? stack]) {
    for (final pending in _pending.values) {
      pending.completeError(error, stack);
    }
    _pending.clear();
  }

  Future<void>? _closing;
  Future<void> close() =>
      _closing ??= _close().whenComplete(() => _closing = null);

  Future<void> _close() async {
    ++_generation;
    _heartbeat?.cancel();
    _heartbeat = null;
    final session = _session;
    _session = null;
    await _events?.cancel();
    _events = null;
    _fail(StateError('JavaScript runtime closed'));
    await session?.close();
  }
}
