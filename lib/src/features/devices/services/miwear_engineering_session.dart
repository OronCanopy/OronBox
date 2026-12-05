import 'dart:async';
import 'dart:typed_data';

import 'miwear_engineering_transfer_files.dart';
import 'miwear_engineering_restart.dart';

import 'package:oronbox/src/device/core/bluetooth_platform.dart';
import 'package:oronbox/src/device/core/connect_type.dart';
import 'package:oronbox/src/device/core/entity.dart';
import 'package:oronbox/src/device/core/event_bus.dart';
import 'package:oronbox/src/device/core/system.dart';
import 'package:oronbox/src/device/xiaomi/engineering/miwear_engineering_system.dart';
import 'package:oronbox/src/device/xiaomi/engineering/engineering_operations.dart';
import 'package:oronbox/src/device/xiaomi/engineering/miwear_engineering_transport.dart';

class MiWearEngineeringSession {
  MiWearEngineeringSession(this.bluetooth, {required this.onChanged});
  final BluetoothPlatform bluetooth;
  final void Function(Map<String, Object?>) onChanged;
  DeviceEntity? _entity;
  final _events = DeviceEventBus();
  StreamSubscription<DeviceEvent>? _disconnect;
  final _devices = <String, BluetoothEndpoint>{};
  final _logs = <String>[];
  BluetoothEndpoint? _endpoint;
  String _phase = 'idle';
  double _progress = 0;
  int _totalBytes = 0;
  int _sentBytes = 0;
  double _bytesPerSecond = 0;
  Completer<void>? _scanStop;
  Future<void>? _scanFuture;
  String? _version;
  String? _battery;
  String? _psn;
  bool _closing = false;
  Future<void>? _closeFuture;
  int _generation = 0;
  bool _hasScanned = false;
  bool _waitingForEngineering = false;

  String? _operation;
  String _replyText = '';
  String? _operationTarget;
  final transferFiles = MiWearEngineeringTransferFiles();

  MiWearEngineeringRestart? _restart;

  Future<void> restartUnbound(
    String address,
    String name,
    Future<void> Function() prepare,
  ) async {
    if (busy || connected || _closing || _restart != null) {
      throw const MiWearEngineeringException(
        'engineering_busy',
        'engineering_busy',
      );
    }
    final generation = ++_generation;
    final restart = MiWearEngineeringRestart(bluetooth);
    _restart = restart;
    _set('connecting');
    try {
      await prepare();
      if (generation != _generation) {
        throw const MiWearEngineeringException('cancelled', 'cancelled');
      }
      await restart.run(address, name, (phase) {
        if (generation == _generation) _set(phase);
      });
      if (generation == _generation) expectRestart(engineering: true);
    } finally {
      _restart = null;
      if (generation == _generation && _phase != 'waiting') _set('idle');
    }
  }

  bool get connected => _entity != null;
  bool get busy =>
      (_operation != null ||
      ['scanning', 'connecting', 'uploading', 'restarting'].contains(_phase));
  Map<String, Object?> get snapshot => {
    'phase': _phase,
    'generation': _generation,
    'busy': busy,
    'operation': _operation,
    'reply': _replyText,
    'operationTarget': _operationTarget,
    'hasScanned': _hasScanned,
    'waitingForEngineering': _waitingForEngineering,
    'progress': _progress,
    'totalBytes': _totalBytes,
    'sentBytes': _sentBytes,
    'bytesPerSecond': _bytesPerSecond,
    'name': _endpoint?.name,
    'address': _endpoint?.address,
    'connected': connected,
    'version': _version,
    'battery': _battery,
    'psn': _psn,
    'devices': [
      for (final d in _devices.values)
        {'name': d.name, 'address': d.address, 'type': d.connectType.name},
    ],
    'logs': List<String>.of(_logs),
  };
  void _emit() => onChanged(snapshot);
  void _log(String text) {
    _logs.add('${DateTime.now().toIso8601String()} $text');
    _emit();
  }

  void _set(String phase) {
    _phase = phase;
    _emit();
  }

  Future<void> scan() {
    final stop = Completer<void>();
    if (busy || connected || _scanFuture != null || _closing) {
      throw const MiWearEngineeringException(
        'engineering_busy',
        'engineering_busy',
      );
    }
    _scanStop = stop;
    return _scanFuture = _scan(stop).whenComplete(() {
      _scanStop = null;
      _scanFuture = null;
    });
  }

  Future<void> _stopScan() async {
    final stop = _scanStop;
    if (stop == null) return;
    if (!stop.isCompleted) stop.complete();
    await _scanFuture;
  }

  Future<void> _scan(Completer<void> stop) async {
    final generation = ++_generation;
    _devices.clear();
    _hasScanned = true;
    _set('scanning');
    void remember(BluetoothEndpoint d) {
      if (generation != _generation) return;
      final isEngineeringEndpoint = d.connectType == ConnectType.ble
          ? d.serviceUuids.any(
              (uuid) =>
                  uuid.toLowerCase() ==
                  miwearEngineeringCharacteristic.serviceUuid,
            )
          : RegExp(r'-FAC-BT(?:-|$)', caseSensitive: false).hasMatch(d.name);
      if (!isEngineeringEndpoint) return;
      _devices['${d.connectType.name}:${d.address}'] = d;
      _emit();
    }

    final subscription = bluetooth.scanStream.listen(remember);
    try {
      await bluetooth.requestPermissions();
      if (stop.isCompleted) return;
      await bluetooth.startScan(BluetoothScanOptions.all());
      await stop.future.timeout(const Duration(seconds: 15), onTimeout: () {});
    } finally {
      try {
        for (final d in await bluetooth.stopScan()) {
          remember(d);
        }
      } finally {
        await subscription.cancel();
        if (generation == _generation) _set('idle');
      }
    }
  }

  Future<void> connect(
    String address,
    String type, {
    Future<void> Function()? prepareConnection,
  }) async {
    if ((busy && _phase != 'scanning') || connected || _closing) {
      throw const MiWearEngineeringException(
        'engineering_busy',
        'engineering_busy',
      );
    }
    final endpoint = _devices['$type:$address'];
    if (endpoint == null) {
      throw const MiWearEngineeringException(
        'engineering_device',
        'engineering_device',
      );
    }
    final generation = ++_generation;
    _endpoint = endpoint;
    _set('connecting');
    BluetoothConnection? connection;
    try {
      await _stopScan();
      if (generation != _generation) {
        throw const MiWearEngineeringException('cancelled', 'cancelled');
      }
      if (prepareConnection != null) {
        await prepareConnection();
        if (generation != _generation) {
          throw const MiWearEngineeringException('cancelled', 'cancelled');
        }
      }
      final ble = endpoint.connectType == ConnectType.ble;
      connection = await bluetooth.connect(
        endpoint.address,
        endpoint.name,
        BluetoothConnectOptions(
          connectType: endpoint.connectType,
          bleRequiredCharacteristics: ble
              ? const [miwearEngineeringCharacteristic]
              : const [],
          bleDesiredMtu: 247,
          bleAttemptPair: false,
          sppServiceUuid: '00001101-0000-1000-8000-00805f9b34fb',
          sppFallbackChannels: const [2],
        ),
      );
      if (generation != _generation) {
        throw const MiWearEngineeringException('cancelled', 'cancelled');
      }
      final entity = DeviceEntity(
        id: endpoint.address,
        kind: 'miwear-engineering',
        transport: MiWearEngineeringTransport(connection),
        eventBus: _events,
      );
      entity.setDispatcher(_EngineeringDispatcher());
      entity.registerSystem(
        MiWearEngineeringSystem(
          ble: ble,
          writeLength: ble ? connection.maxWriteLength ?? 20 : 1024,
          onLog: _log,
          onReply: (text) {
            _replyText = text;
            _emit();
          },
        ),
      );
      _entity = entity;
      _endpoint = endpoint;
      _disconnect = _events.stream.listen((event) {
        if (event is TransportDisconnected && !_closing) {
          final waiting = _phase == 'waiting';
          unawaited(close(phase: waiting ? 'waiting' : 'disconnected'));
        }
      });
      entity.startListening();
      if (ble) {
        await connection.subscribe(
          characteristic: miwearEngineeringCharacteristic,
        );
      }
      _set('connected');
      await refresh();
    } catch (_) {
      if (_entity != null) {
        await close();
      } else {
        await connection?.dispose();
        if (generation == _generation) {
          _endpoint = null;
          _set('idle');
        }
      }
      rethrow;
    }
  }

  MiWearEngineeringSystem get _system {
    final system = _entity?.system<MiWearEngineeringSystem>();
    if (system == null) {
      throw const MiWearEngineeringException(
        'engineering_disconnected',
        'engineering_disconnected',
      );
    }
    return system;
  }

  Future<void> refresh() async {
    _version = await _system.at('AT^SWVER=APP', 'SWVER=');
    _battery = await _system.at('AT^GETBATPERCENT', 'GETBATPERCENT=');
    if (!_version!.startsWith('SWVER=OK,') ||
        !_battery!.startsWith('GETBATPERCENT=OK,')) {
      throw const MiWearEngineeringException(
        'engineering_response',
        'engineering_response',
      );
    }
    _version = _version!.substring('SWVER=OK,'.length);
    _battery = _battery!.substring('GETBATPERCENT=OK,'.length);
    _emit();
  }

  Future<void> readPsn() async {
    _psn = await _system.readPsn();
    _emit();
  }

  Future<void> writePsn(String value) async {
    _psn = await _system.writePsn(value);
    _emit();
  }

  Future<T> _perform<T>(
    String operation,
    String target,
    Future<T> Function() action,
  ) async {
    if (busy || _closing) {
      throw const MiWearEngineeringException(
        'engineering_busy',
        'engineering_busy',
      );
    }
    final generation = _generation;
    _operation = operation;
    _replyText = '';
    _operationTarget = target.startsWith('AT^KEY') ? 'AT^KEY' : target;
    _progress = 0;
    _sentBytes = 0;
    _totalBytes = 0;
    _emit();
    try {
      return await action();
    } on MiWearEngineeringException catch (error) {
      if (error.code == 'engineering_timeout') {
        await close(phase: 'disconnected');
      }
      rethrow;
    } finally {
      if (generation == _generation) {
        _operation = null;
        _operationTarget = null;
        _emit();
      }
    }
  }

  Future<Map<String, Object?>> sendAt(
    String command, {
    String? expected,
    Duration? timeout = const Duration(seconds: 10),
  }) => _perform('command', command, () async {
    final match = RegExp(r'^AT\^([A-Z0-9_]+)').firstMatch(command);
    if (match == null) {
      throw const MiWearEngineeringException(
        'engineering_command',
        'engineering_command',
      );
    }
    final name = command.substring(3).split('=').first;
    if (const {'THREAD_START', 'THREAD_STOP', 'SET_ACC_SCALE'}.contains(name)) {
      await _system.sendOnly(command);
      return const EngineeringCommandReply('').toJson();
    }
    final lines = await _system.atLines(
      command,
      expected ?? engineeringResponsePrefix(name),
      timeout: timeout,
    );
    final reply = lines.join('\n');
    if (lines.any(engineeringResponseIsError)) {
      throw MiWearEngineeringException(
        'engineering_response',
        'engineering_response',
        reply,
      );
    }
    return EngineeringCommandReply(reply).toJson();
  });

  Future<List<Map<String, Object?>>> listPath(String path) => _perform(
    'listing',
    path,
    () async => [
      for (final entry in await _system.listDirectory(path)) entry.toJson(),
    ],
  );

  DateTime? _lastProgressUpdate;

  void _transferProgress(int sent, int total) {
    _sentBytes = sent;
    _totalBytes = total;
    _progress = total == 0 ? 1 : sent / total;
    final now = DateTime.now();
    if (sent == total ||
        _lastProgressUpdate == null ||
        now.difference(_lastProgressUpdate!).inMilliseconds >= 100) {
      _lastProgressUpdate = now;
      _emit();
    }
  }

  Future<void> uploadFile(String id, String path) =>
      _perform('upload', path, () async {
        final file = transferFiles.file(id);
        try {
          await _system.uploadFile(
            path,
            file.openRead(),
            await file.length(),
            _transferProgress,
          );
        } catch (_) {
          await close(phase: 'disconnected');
          rethrow;
        } finally {
          await transferFiles.release(id);
        }
      });

  Future<Map<String, Object?>> downloadFile(String path) =>
      _perform('download', path, () async {
        final result = await transferFiles.create();
        final id = result['id']! as String;
        final sink = transferFiles.file(id).openWrite();
        var success = false;
        try {
          await _system.downloadFile(path, sink.add, _transferProgress);
          await sink.flush();
          success = true;
          return {...result, 'length': _totalBytes};
        } catch (_) {
          await close(phase: 'disconnected');
          rethrow;
        } finally {
          await sink.close();
          if (!success) await transferFiles.release(id);
        }
      });

  Future<void> install(Uint8List bytes) async {
    final system = _system;
    if (busy) {
      throw const MiWearEngineeringException(
        'engineering_busy',
        'engineering_busy',
      );
    }
    _waitingForEngineering = false;
    _progress = 0;
    _totalBytes = bytes.length;
    _sentBytes = 0;
    _bytesPerSecond = 0;
    _set('uploading');
    final clock = Stopwatch()..start();
    final samples = <(int, int)>[(0, 0)];
    try {
      await system.uploadFirmware(bytes, (value) {
        _progress = value;
        _sentBytes = (value * _totalBytes).round();
        final now = clock.elapsedMilliseconds;
        if (value < 1 && now - samples.last.$1 < 250) return;
        samples.add((now, _sentBytes));
        while (samples.length > 2 && now - samples[1].$1 >= 2000) {
          samples.removeAt(0);
        }
        final elapsed = now - samples.first.$1;
        _bytesPerSecond = elapsed == 0
            ? 0
            : (_sentBytes - samples.first.$2) * 1000 / elapsed;
        _emit();
      });
      _set('restarting');
      final reply = await system.at('AT^OTA_UPDATE', 'OTA_UPDATE=');
      if (reply != 'OTA_UPDATE=OK') {
        throw const MiWearEngineeringException(
          'engineering_response',
          'engineering_response',
        );
      }
      await close(phase: 'waiting');
    } catch (_) {
      // A failed raw transfer must not be reused as an AT command channel.
      await close(phase: 'failed');
      rethrow;
    }
  }

  Future<void> returnToUser() async {
    final reply = await _system.at('AT^JUMP=APP', 'JUMP=');
    if (reply != 'JUMP=OK') {
      throw const MiWearEngineeringException(
        'engineering_response',
        'engineering_response',
      );
    }
    _waitingForEngineering = false;
    _totalBytes = 0;
    await close(phase: 'waiting');
  }

  void expectRestart({required bool engineering}) {
    _totalBytes = 0;
    _waitingForEngineering = engineering;
    _set('waiting');
  }

  Future<void> close({String phase = 'idle'}) {
    final active = _closeFuture;
    if (active != null) return active;
    final operation = _close(phase);
    _closeFuture = operation;
    operation.then<void>(
      (_) {
        _closeFuture = null;
      },
      onError: (Object _) {
        _closeFuture = null;
      },
    );
    return operation;
  }

  Future<void> _close(String phase) async {
    _closing = true;
    _restart?.cancel();
    ++_generation;
    final entity = _entity;
    _entity = null;
    entity?.system<MiWearEngineeringSystem>()?.cancel();
    try {
      await _disconnect?.cancel();
      _disconnect = null;
      try {
        await _stopScan();
      } finally {
        try {
          await entity?.dispose();
        } finally {
          if (entity != null) await bluetooth.disconnect(entity.id);
        }
      }
    } finally {
      _closing = false;
      _operation = null;
      _operationTarget = null;
      if (phase != 'waiting') _endpoint = null;
      _set(phase);
    }
  }

  Future<void> dispose() async {
    await close();
    await transferFiles.dispose();
    _events.dispose();
  }
}

class _EngineeringDispatcher extends Dispatcher {}
