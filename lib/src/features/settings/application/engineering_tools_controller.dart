import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:cross_file/cross_file.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oronbox/src/commands/command_protocol.dart';
import 'package:oronbox/src/device/xiaomi/engineering/engineering_operations.dart';
import 'package:oronbox/src/host/application_host_provider.dart';

class EngineeringOperationResult {
  const EngineeringOperationResult({
    required this.request,
    required this.output,
    this.error,
    this.value,
  });
  final String request;
  final String output;
  final Object? error;
  final String? value;
}

class EngineeringToolsState {
  const EngineeringToolsState({
    this.session = const {},
    this.results = const {},
    this.working = false,
  });
  final Map<String, Object?> session;
  final Map<String, EngineeringOperationResult> results;
  final bool working;
  bool get connected => session['connected'] == true;
  bool get busy => working || session['busy'] == true;
}

final engineeringToolsProvider =
    NotifierProvider.autoDispose<
      EngineeringToolsController,
      EngineeringToolsState
    >(EngineeringToolsController.new);

class EngineeringToolsController extends Notifier<EngineeringToolsState> {
  int _cancellation = 0;
  bool _working = false;
  int _sessionRevision = 0;

  late OronBoxCommandBus _host;

  @override
  EngineeringToolsState build() {
    _host = ref.watch(applicationHostProvider);
    final subscription = _host.events.listen((event) {
      if (event.event == 'miwear.engineering.state' && ref.mounted) {
        _sessionRevision++;
        final changed = state.session['generation'] != event.data['generation'];
        state = EngineeringToolsState(
          session: event.data,
          results: changed ? const {} : state.results,
          working: state.working,
        );
      }
    });
    ref.onDispose(() {
      _cancellation++;
      if (_working) {
        unawaited(
          _host
              .execute(
                const OronBoxCommand(method: 'miwear.engineering.cancel'),
              )
              .then<void>((_) {}, onError: (Object _) {}),
        );
      }
      unawaited(subscription.cancel());
    });
    unawaited(_loadStatus());
    return const EngineeringToolsState();
  }

  Future<void> _loadStatus() async {
    final revision = _sessionRevision;
    final result = await _host.execute(
      const OronBoxCommand(method: 'miwear.engineering.status'),
    );
    if (ref.mounted &&
        revision == _sessionRevision &&
        result.ok &&
        result.value is Map) {
      state = EngineeringToolsState(
        session: Map<String, Object?>.from(result.value as Map),
        results: state.results,
        working: state.working,
      );
    }
  }

  Future<Object?> request(
    String method, [
    Map<String, Object?> params = const {},
  ]) async {
    final result = await _host.execute(
      OronBoxCommand(method: 'miwear.engineering.$method', params: params),
    );
    if (!result.ok) {
      throw result.error!;
    }
    return result.value;
  }

  Future<T> perform<T>(Future<T> Function() action) async {
    if (state.busy) {
      throw const CommandError('engineering_busy', 'engineering_busy');
    }
    _working = true;
    state = EngineeringToolsState(
      session: state.session,
      results: state.results,
      working: true,
    );
    try {
      return await action();
    } finally {
      _working = false;
      if (ref.mounted) {
        state = EngineeringToolsState(
          session: state.session,
          results: state.results,
        );
      }
    }
  }

  Future<void> execute(
    EngineeringOperation operation,
    String? parameter, {
    int timeoutSeconds = 10,
  }) => perform(() async {
    final generation = state.session['generation'];
    final command = operation.encode(parameter);
    String output;
    Object? failure;
    String? value;
    try {
      final result = await request('at', {
        'command': command,
        'timeoutSeconds': timeoutSeconds,
      });
      output = (result as Map)['reply']?.toString() ?? '';
      value = result['value']?.toString();
    } catch (error) {
      failure = error;
      output = error is CommandError ? error.details?.toString() ?? '' : '';
    }
    if (ref.mounted && state.session['generation'] == generation) {
      state = EngineeringToolsState(
        session: state.session,
        working: state.working,
        results: {
          ...state.results,
          operation.id: EngineeringOperationResult(
            request: command,
            output: output,
            error: failure,
            value: value,
          ),
        },
      );
    } else if (ref.mounted && failure != null) {
      throw failure;
    }
  });

  Future<List<Map<String, Object?>>> list(String path) async {
    final generation = state.session['generation'];
    final result = await request('ls', {'path': path}) as Map;
    if (ref.mounted &&
        generation != null &&
        state.session['generation'] != generation) {
      throw const CommandError('cancelled', 'cancelled');
    }
    return [
      for (final entry in result['entries'] as List)
        Map<String, Object?>.from(entry as Map),
    ];
  }

  Future<String> fileCommand(String command, String path) async {
    final result = await request('at', {'command': '$command=$path'}) as Map;
    return result['reply']?.toString() ?? '';
  }

  Future<void> upload(XFile file, String path) => perform(() async {
    final cancellation = _cancellation;
    final staged = await request('file.create') as Map;
    final id = staged['id'] as String;
    try {
      await for (final chunk in file.openRead()) {
        if (cancellation != _cancellation) {
          throw const CommandError('cancelled', 'cancelled');
        }
        for (var offset = 0; offset < chunk.length; offset += 64 * 1024) {
          await request('file.append', {
            'id': id,
            'bytes': base64Encode(
              chunk.sublist(
                offset,
                (offset + 64 * 1024).clamp(0, chunk.length),
              ),
            ),
          });
        }
      }
      if (cancellation != _cancellation) {
        throw const CommandError('cancelled', 'cancelled');
      }
      await request('file.upload', {'id': id, 'path': path});
    } finally {
      await request('file.release', {'id': id});
    }
  });

  Future<Uint8List> download(String path) => perform(() async {
    final result = await request('file.download', {'path': path}) as Map;
    final id = result['id'] as String;
    final bytes = BytesBuilder(copy: false);
    try {
      while (true) {
        final part = await request('file.read', {
          'id': id,
          'offset': bytes.length,
        }) as Map;
        bytes.add(base64Decode(part['bytes'] as String));
        if (part['end'] == true) break;
      }
      return bytes.takeBytes();
    } finally {
      await request('file.release', {'id': id});
    }
  });

  Future<void> stop() async {
    _cancellation++;
    await request('cancel');
  }
}
