import 'dart:async';
import 'dart:convert';

import 'package:wasm_abp/wasm_abp.dart';

import '../logging/logging_service.dart';
import '../storage/app_data_lock_io.dart';
import 'wasm_compilation_cache.dart';
import 'wasm_compatibility.dart';

/// Owns one command and its output subscription. Business wire protocols live
/// in their adapters, not in the native engine or the presentation layer.
final class WasiCommandSession {
  WasiCommandSession._(
    this._command,
    this.owner,
    this.decodeFrames,
    this._leases,
  );
  final WasmCommand _command;
  final String owner;
  final bool decodeFrames;
  final List<Future<void> Function()> _leases;
  final _frames = StreamController<Map<String, Object?>>.broadcast();
  Timer? _poll;
  bool _closed = false;
  Stream<Map<String, Object?>> get frames => _frames.stream;

  static Future<WasiCommandSession> start({
    required String owner,
    required String module,
    required List<String> arguments,
    Map<String, String> environment = const {},
    Map<String, String> preopens = const {},
    List<String> writable = const [],
    bool decodeFrames = true,
    List<String> leases = const [],
  }) => WasmCompatibility.shared.run('core', () async {
    await WasmCompilationCache.prepare();
    final releases = <Future<void> Function()>[];
    try {
      for (final path in leases.toSet()) {
        releases.add(
          (await acquireAppDataLock('$path/.usage', wait: true, shared: true))!,
        );
      }
      final command = await WasmCommand.start(
        module: module,
        arguments: arguments,
        environment: environment,
        preopens: preopens,
        writable: writable,
      );
      final session = WasiCommandSession._(
        command,
        owner,
        decodeFrames,
        releases,
      );
      session._poll = Timer.periodic(
        const Duration(milliseconds: 10),
        (_) => session._drain(),
      );
      return session;
    } catch (_) {
      for (final release in releases.reversed) {
        await release();
      }
      rethrow;
    }
  });

  void send(Map<String, Object?> message) {
    if (_closed) throw StateError('Command session is closed');
    _command.send(message);
  }

  void _drain() {
    if (_closed) return;
    try {
      for (final event in _command.poll()) {
        switch (event['type']) {
          case 'stdout':
            _frames.add(
              decodeFrames
                  ? (jsonDecode(event['line'] as String) as Map)
                        .cast<String, Object?>()
                  : event,
            );
          case 'stderr':
            getLogger('WASI.$owner').info(event['line']);
          case 'exit':
            if (event['error'] != null) {
              _frames.addError(StateError(event['error'].toString()));
            }
            _frames.add(event);
            unawaited(close());
        }
      }
    } catch (error, stack) {
      _frames.addError(error, stack);
      unawaited(close());
    }
  }

  Future<void>? _closing;
  Future<void> close() => _closing ??= _close();

  Future<void> _close() async {
    if (_closed) return;
    _closed = true;
    _poll?.cancel();
    _poll = null;
    try {
      await _command.close();
    } finally {
      for (final release in _leases.reversed) {
        await release();
      }
      await _frames.close();
    }
  }
}
