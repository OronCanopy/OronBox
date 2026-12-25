import 'dart:async';
import 'dart:developer' show Timeline;
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/services.dart' show MethodChannel;
import 'package:oronbox/src/core/logging/logging_service.dart';
import 'package:oronbox/src/device/core/ble_requirement.dart';
import 'package:oronbox/src/device/core/bluetooth_platform.dart';
import 'package:oronbox/src/device/core/connect_type.dart';
import 'package:oronbox/src/device/core/transport.dart';
import 'package:uuid/uuid.dart';

import 'oplus_credentials.dart';
import 'oplus_device_factory.dart';
import 'protocol/generated/accessory.pb.dart' as accessory;
import 'protocol/generated/oaf_pairing.pb.dart' as pb;
import 'protocol/generated/device_management.pb.dart' as dm;
import 'protocol/oaf_afp.dart';
import 'protocol/oaf_file_transfer.dart';
import 'protocol/oaf_file_receiver.dart';
import 'protocol/oaf_authentication.dart';
import 'protocol/oaf_service_protocol.dart';
import 'systems/oplus_info_system.dart';

/// One authenticated OAF connection and its negotiated DM channel.
class OPlusSession implements OPlusSessionTransport, TrafficReportingTransport {
  OPlusSession(
    this.connection, {
    required this.linkagePhone,
    required this.colorOsVersion,
    required this.alternateBatteryCommand,
    this.uuidType = 1,
    OPlusSession? auxiliary,
  }) : _ownsMeter = auxiliary == null,
       _trafficMeter = auxiliary?._trafficMeter ?? LinkTrafficMeter(),
       _frames = OafRfcommFrames(
         lengthBytes: connection.connectType == ConnectType.ble ? 1 : 2,
       );
  final BluetoothConnection connection;
  final LinkTrafficMeter _trafficMeter;
  final bool _ownsMeter;
  @override
  Stream<LinkTraffic> get traffic => _trafficMeter.stream;

  final OafRfcommFrames _frames;
  static const readCharacteristic = BleRequiredCharacteristic(
    serviceUuid: '0000bb15-0000-1000-8000-00805f9b34fb',
    characteristicUuid: '0000bb16-0000-1000-8000-00805f9b34fb',
    notificationDescriptorUuid: '0000bb18-0000-1000-8000-00805f9b34fb',
  );
  static const writeCharacteristic = BleRequiredCharacteristic(
    serviceUuid: '0000bb15-0000-1000-8000-00805f9b34fb',
    characteristicUuid: '0000bb17-0000-1000-8000-00805f9b34fb',
  );
  final int uuidType;
  BleRequiredCharacteristic get _readTarget => characteristic(uuidType, false);
  BleRequiredCharacteristic get _writeTarget => characteristic(uuidType, true);
  static BleRequiredCharacteristic characteristic(int uuidType, bool write) {
    if (uuidType != 0 && uuidType != 1) {
      throw ArgumentError('Invalid OAF UUID type');
    }
    final prefix = uuidType == 1 ? 'bb' : 'aa';
    return BleRequiredCharacteristic(
      serviceUuid: '0000${prefix}15-0000-1000-8000-00805f9b34fb',
      characteristicUuid:
          '0000$prefix${write ? '17' : '16'}-0000-1000-8000-00805f9b34fb',
      notificationDescriptorUuid: write
          ? null
          : '0000${prefix}18-0000-1000-8000-00805f9b34fb',
    );
  }

  final _packets = StreamController<Uint8List>();
  final _messages = StreamController<OPlusMessage>.broadcast();
  final _incoming = StreamController<Uint8List>.broadcast();
  final _states = StreamController<bool>.broadcast();
  StreamSubscription<Uint8List>? _dataSubscription;
  StreamSubscription<bool>? _connectionSubscription;
  late StreamIterator<Uint8List> _iterator;
  OafAfp? _afp;
  OafSessionCipher? _cipher;
  late final Map<int, int> _agents;
  final _channels = <int, List<int>>{};
  final _opening = <int, ({List<int> ids, Completer<void> done})>{};
  final _reserved = <int>{};
  int _incomingFileService = OafServiceProtocol.incomingFiles;

  List<int> _allocate(int count) {
    final rng = Random.secure();
    final ids = <int>[];
    while (ids.length < count) {
      final id = 32 + rng.nextInt(992);
      if (_reserved.add(id)) ids.add(id);
    }
    return ids;
  }

  bool supportsService(int service) => isReady && _agents.containsKey(service);

  bool _ownsChannels(int service, List<int> channels) {
    if (channels.isEmpty) return false;
    for (final entry in _channels.entries) {
      if (entry.key != service && entry.value.any(channels.contains)) {
        return false;
      }
    }
    return true;
  }

  Future<void> openService(int service) async {
    if (!isReady) throw StateError('OAF session closed');
    final existing = _channels[service];
    if (existing != null && _ownsChannels(service, existing)) return;
    if (existing != null) {
      _channels.remove(service);
    }
    final remote = _agents[service];
    if (remote == null) throw OafServiceUnavailable();
    final pending = _opening[service];
    if (pending != null) return pending.done.future;
    final fileTransfer =
        service == OafServiceProtocol.files ||
        service == OafServiceProtocol.incomingFiles;
    final ids = _allocate(fileTransfer ? 6 : 1);
    final done = Completer<void>();
    _opening[service] = (ids: ids, done: done);
    try {
      await Future.wait<void>([
        done.future,
        _sendAfp(1, OafServiceProtocol.openRequest(service, remote, ids)),
      ], eagerError: true).timeout(const Duration(seconds: 10));
    } finally {
      _opening.remove(service);
      _reserved.removeAll(
        ids.where((id) => !(_channels[service]?.contains(id) ?? false)),
      );
    }
  }

  Future<void> _openIncoming(Uint8List packet) async {
    final result = OafServiceProtocol.incomingChannels(packet, _agents);
    final service = result.service;
    _agents[service] ??= result.remote;
    final pending = _opening[service];
    final incomingFileOpen =
        service == OafServiceProtocol.incomingFiles ||
        service == OafServiceProtocol.files && pending == null;
    // The watch may renegotiate its receiving file sessions for each transfer.
    if (_channels.containsKey(service) && !incomingFileOpen) {
      return;
    }
    if (service != OafServiceProtocol.files &&
        (pending != null ||
            (!_ready && service == OafServiceProtocol.localAgent))) {
      return;
    }
    if (result.ids.any(
      (id) => _reserved.contains(id) && !(pending?.ids.contains(id) ?? false),
    )) {
      throw const FormatException('OAF session already in use');
    }
    if (incomingFileOpen) {
      _reserved.removeAll(_channels[service] ?? const <int>[]);
      _incomingFileService = service;
    }
    _reserved.addAll(result.ids);
    _channels[service] = result.ids;
    await _sendAfp(1, result.reply);
    if (pending != null && !pending.done.isCompleted) pending.done.complete();
  }

  void _opened(Uint8List packet) {
    if (packet.length < 5 || packet.first != 2) return;
    final service = packet[1] << 8 | packet[2];
    final pending = _opening[service];
    if (pending == null || pending.done.isCompleted) return;
    try {
      final count = OafServiceProtocol.acceptOpen(
        packet,
        service,
        _agents[service]!,
        pending.ids,
      );
      _channels[service] = pending.ids.take(count).toList();
      pending.done.complete();
    } catch (error) {
      pending.done.completeError(error);
    }
  }

  late final fileReceiver = OafFileReceiver(
    packets: messages
        .where((m) => m.service == _incomingFileService)
        .map((m) => (m.command, m.payload)),
    channels: () => _channels[_incomingFileService]?.length ?? 0,
    write: (channel, bytes) => sendMessage((
      service: _incomingFileService,
      command: channel,
      payload: bytes,
    )),
  );

  int _fileCursor = 0;
  Future<void> _fileQueue = Future.value();
  Future<void> _serializeFile(Future<void> Function() operation) {
    final task = _fileQueue.then((_) {
      if (_closed) throw StateError('OAF session closed');
      return operation();
    });
    _fileQueue = task.catchError((Object _) {});
    return task;
  }

  Future<OafFileSender> fileSender(int service) async {
    const files = OafServiceProtocol.files;
    await openService(service);
    await openService(files);
    final count = _channels[files]!.length;
    if (count < 2) throw StateError('OAF file channel unavailable');
    return OafFileSender(
      serialize: _serializeFile,
      nextChannel: () => 101 + (_fileCursor++ % (count - 1)),
      container: service,
      peer: _agents[service]!,
      channels: count,
      controlPackets: messages
          .where((m) => m.service == files && m.command == 100)
          .map((m) => m.payload),
      write: (channel, bytes) =>
          sendMessage((service: files, command: channel, payload: bytes)),
    );
  }

  bool _started = false, _closed = false, _ready = false;
  int _workModeRequestSequence = 0;
  Future<void> _writes = Future.value();
  Future<void> _linkWrites = Future.value();
  static const _classicQueries = {
    4,
    5,
    7,
    8,
    15,
    40,
    52,
    56,
    57,
    20,
    29,
    35,
    49,
    132,
    135,
    141,
    147,
  };
  static const _timeout = Duration(seconds: 30);
  @override
  bool get isReady => _ready && !_closed;
  String get failureCode => _failureCode;
  String _failureCode = 'oplus_authentication_failed';

  @override
  String get deviceId => connection.deviceId;
  @override
  String get deviceName => connection.deviceName;
  @override
  String get bluetoothAddress => connection.deviceId;
  @override
  final int linkagePhone;
  @override
  final int colorOsVersion;
  @override
  final bool alternateBatteryCommand;
  @override
  Stream<OPlusMessage> get messages => _messages.stream;
  @override
  Stream<Uint8List> get incomingData => _incoming.stream;
  @override
  Stream<bool> get connectionState => _states.stream;

  Future<int> requestWorkMode() async {
    final requestSequence = ++_workModeRequestSequence;
    final response = Completer<int>();
    final subscription = messages.listen(
      (message) {
        if (message.service != 1 ||
            message.command != 35 ||
            response.isCompleted) {
          return;
        }
        try {
          final mode = dm.WatchModeInfo.fromBuffer(message.payload);
          if (mode.hasWorkMode() &&
              (mode.requestSeq == 0 || mode.requestSeq == requestSequence)) {
            response.complete(mode.workMode);
          }
        } catch (_) {
          response.completeError(
            const FormatException('Invalid OAF watch mode'),
          );
        }
      },
      onDone: () {
        if (!response.isCompleted) {
          response.completeError(StateError('OAF session closed'));
        }
      },
    );
    try {
      final result = await Future.wait<Object>([
        response.future,
        sendMessage((
          service: 1,
          command: 35,
          payload: dm.WatchModeInfo(
            requestSeq: requestSequence,
            paringSequence: 1,
            phoneType: 1,
          ).writeToBuffer(),
        )).then((_) => true),
      ], eagerError: true).timeout(const Duration(seconds: 10));
      return result.first as int;
    } catch (_) {
      throw const OPlusConnectionException('oplus_mode_failed');
    } finally {
      await subscription.cancel();
    }
  }

  static const _systemInfo = MethodChannel(
    'org.oroncanopy.oronbox/system_info',
  );

  static Future<int> _elapsedSeconds() async {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      final millis = await _systemInfo.invokeMethod<int>('elapsedRealtime');
      if (millis == null) throw StateError('Missing elapsed realtime');
      return millis ~/ Duration.millisecondsPerSecond;
    }
    return Timeline.now ~/ Duration.microsecondsPerSecond;
  }

  Future<void> start(pb.KscRecord record) async {
    if (_started || _closed) {
      throw StateError('Invalid OAF session start');
    }
    _started = true;
    _iterator = StreamIterator(_packets.stream);
    if (connection.connectType == ConnectType.spp) {
      _dataSubscription = connection.incomingData.listen(
        _receiveBytes,
        onError: _fail,
        onDone: () => _fail(StateError('OAF link closed')),
      );
    }
    _connectionSubscription = connection.connectionState.listen((connected) {
      if (!connected) _fail(StateError('OAF link disconnected'));
    }, onError: _fail);
    var stage = 'credentials';
    int? responseLength, responseStatus;
    try {
      if (record.localDeviceId.length != 6 ||
          record.remoteDeviceId.length != 6 ||
          record.alias.length != 6 ||
          record.ksc.length != 16) {
        throw const FormatException('Invalid OAF reconnect credentials');
      }
      stage = 'endpoint';
      if (connection.connectType == ConnectType.ble) {
        await connection.subscribe(
          characteristic: _readTarget,
          onData: _receiveBytes,
        );
      }
      final peerId = const Uuid().v4();
      bool waitForQuery;
      final host = !kIsWeb && defaultTargetPlatform == TargetPlatform.android
          ? await _systemInfo.invokeMapMethod<String, String>('deviceIdentity')
          : null;
      for (var attempt = 0; ; attempt++) {
        if (attempt >= 3) {
          throw const FormatException('Repeated OAF endpoint probe');
        }
        final endpoint = OafServiceProtocol.endpoint(
          await _nextPacket(),
          peerId,
          product: host?['model'],
          manufacturer: host?['manufacturer'],
          ble: connection.connectType == ConnectType.ble,
        );
        await _write(endpoint.response);
        if (!endpoint.negotiated) continue;
        waitForQuery = endpoint.waitForQuery;
        _afp = OafAfp(maxPayloadLength: endpoint.maxPayloadLength);
        break;
      }
      stage = 'authentication';
      final elapsedSeconds = await _elapsedSeconds();
      final auth = OafAuthentication(
        deviceId: record.localDeviceId,
        alias: record.alias,
        ksc: record.ksc,
        elapsedSeconds: elapsedSeconds,
      );
      await _write(auth.request());
      final response = await _nextPacket();
      responseLength = response.length;
      if (response.length >= 3 && response[0] == 17 && response[1] == 1) {
        responseStatus = response[2];
      }
      await _write(auth.confirm(response));
      _cipher = auth.cipher;
      stage = 'service_discovery';
      if (waitForQuery) {
        final query = await _nextAfp().timeout(const Duration(seconds: 10));
        if (query.$1 != 2) {
          throw const FormatException('Expected OAF discovery query');
        }
        await _sendAfp(2, OafServiceProtocol.discoveryReply(query.$2));
      }
      await _sendAfp(2, OafServiceProtocol.discoveryRequest());
      Map<int, int>? remote;
      while (remote == null) {
        final packet = await _nextAfp();
        if (packet.$1 == 2 && packet.$2.first == 1) {
          await _sendAfp(2, OafServiceProtocol.discoveryReply(packet.$2));
        } else if (packet.$1 == 2 && packet.$2.first == 2) {
          remote = OafServiceProtocol.discoveryResponse(packet.$2);
        } else {
          throw const FormatException('Unexpected OAF discovery message');
        }
      }
      stage = 'service_open';
      _agents = remote;
      final session = _allocate(1);
      await _sendAfp(1, OafServiceProtocol.openRequest(1, remote[1]!, session));
      var receivedConfig = false;
      while (true) {
        final opened = await _nextAfp();
        if (!receivedConfig &&
            opened.$1 == 1 &&
            OafServiceProtocol.isGlobalConfigReply(opened.$2)) {
          receivedConfig = true;
          continue;
        }
        if (opened.$1 == 2 && opened.$2.first == 1) {
          await _sendAfp(2, OafServiceProtocol.discoveryReply(opened.$2));
          continue;
        }
        if (opened.$1 != 1) {
          throw const FormatException('Unexpected OAF service response');
        }
        if (opened.$2.first == 1) {
          await _openIncoming(opened.$2);
          continue;
        }
        OafServiceProtocol.acceptOpen(opened.$2, 1, remote[1]!, session);
        break;
      }
      _channels[1] = session;
      _ready = true;
      _states.add(true);
      unawaited(_receive());
    } catch (error) {
      _failureCode = switch (stage) {
        'credentials' => 'oplus_credentials_invalid',
        'endpoint' => 'oplus_protocol_negotiation_failed',
        'service_discovery' ||
        'service_open' => 'oplus_service_negotiation_failed',
        _ => 'oplus_authentication_failed',
      };
      logDiagnostic(
        getLogger('OPlusSession'),
        Level.WARNING,
        'OAF session setup failed',
        fields: {
          'stage': stage,
          if (stage == 'authentication') ...{
            'responseLength': ?responseLength,
            'responseStatus': ?responseStatus,
          },
          'uuidType': uuidType,
          'bearer': connection.connectType.name,
          'errorType': error.runtimeType.toString(),
          if (error is FormatException && error.message.isNotEmpty)
            'reason': error.message,
        },
      );
      await dispose();
      rethrow;
    }
  }

  void _receiveBytes(Uint8List bytes) {
    if (_closed) return;
    try {
      _trafficMeter.addDownload(bytes.length);
      _frames.add(bytes);
      Uint8List? packet;
      while ((packet = _frames.take()) != null) {
        _packets.add(packet!);
      }
    } catch (error, stack) {
      _fail(error, stack);
    }
  }

  Future<Uint8List> _nextPacket() async {
    if (_closed ||
        !await (_ready
            ? _iterator.moveNext()
            : _iterator.moveNext().timeout(_timeout))) {
      throw StateError('OAF session closed');
    }
    return _iterator.current;
  }

  Future<(int, Uint8List)> _nextAfp() async {
    while (true) {
      final packet = _afp!.decode(await _nextPacket());
      if (packet?.acknowledgment case final ack?) await _write(ack);
      if (packet != null && packet.payload.isNotEmpty) {
        return (packet.session, packet.payload);
      }
    }
  }

  Future<void> _sendAfp(int session, List<int> payload) async {
    for (final frame in _afp!.encode(session, payload)) {
      await _write(frame);
    }
  }

  Future<void> _write(List<int> packet) {
    final framed = _frames.encode(packet);
    final operation = _linkWrites.then((_) async {
      if (_closed) throw StateError('OAF session closed');
      if (connection.connectType == ConnectType.ble) return _writeBle(framed);
      await connection.send(framed);
      _trafficMeter.addUpload(framed.length);
    });
    _linkWrites = operation.catchError((Object _) {});
    return operation;
  }

  Future<void> _writeBle(Uint8List bytes) async {
    final capacity = connection.maxWriteLength ?? 20;
    if (capacity <= 0) throw StateError('Invalid OAF write capacity');
    for (var offset = 0; offset < bytes.length; offset += capacity) {
      final chunk = Uint8List.sublistView(
        bytes,
        offset,
        (offset + capacity).clamp(0, bytes.length),
      );
      await connection.send(
        chunk,
        characteristic: _writeTarget,
        withResponse: true,
      );
      _trafficMeter.addUpload(chunk.length);
    }
  }

  Future<void> _receive() async {
    try {
      while (!_closed) {
        final packet = await _nextAfp();
        if (packet.$1 == 2 && packet.$2.first == 1) {
          await _sendAfp(2, OafServiceProtocol.discoveryReply(packet.$2));
          continue;
        }
        if (packet.$1 == 1) {
          if (packet.$2.first == 1) {
            await _openIncoming(packet.$2);
            continue;
          }
          if (packet.$2.first == 2) {
            _opened(packet.$2);
            continue;
          }
          if (OafServiceProtocol.isGlobalConfigReply(packet.$2)) continue;
          throw const FormatException('Unexpected OAF control message');
        }
        final service = _channels.keys
            .where((key) => _channels[key]!.contains(packet.$1))
            .firstOrNull;
        if (service == null) {
          throw const FormatException('Unexpected OAF session');
        }
        final envelope = packet.$2;
        final data = switch (envelope.first) {
          0 when connection.connectType == ConnectType.spp =>
            Uint8List.sublistView(envelope, 1),
          4 => _cipher!.decrypt(envelope.sublist(1)),
          _ => throw const FormatException('Unsupported OAF business envelope'),
        };
        if (service == OafServiceProtocol.files ||
            service == OafServiceProtocol.incomingFiles) {
          final index = _channels[service]!.indexOf(packet.$1);
          _messages.add((
            service: service,
            command: 100 + index,
            payload: data,
          ));
          continue;
        }
        if (data.isEmpty || (data[0] == 255 && data.length < 3)) {
          throw const FormatException('Invalid OAF command');
        }
        final command = data[0] == 255 ? data[1] | data[2] << 8 : data[0];
        if (service == 1 &&
            envelope.first == 0 &&
            !_classicQueries.contains(command)) {
          if (command == 99) {
            throw const FormatException('Unprotected OAF binding response');
          }
          continue;
        }
        if (service == 1 && command == 132 && data.length == 1) {
          final size =
              PlatformDispatcher.instance.views.firstOrNull?.physicalSize;
          if (size != null && !size.isEmpty) {
            unawaited(
              sendMessage((
                service: 1,
                command: 132,
                payload: dm.PhoneDisplay(
                  width: size.width.round(),
                  height: size.height.round(),
                ).writeToBuffer(),
              )).catchError(_fail),
            );
          }
          continue;
        }
        if (service == 13 && command == 22) {
          final header = accessory.FaceMessage.fromBuffer(data.sublist(1))
              .header;
          if (!header.ack && header.command == 22 && header.anchor.isNotEmpty) {
            unawaited(
              sendMessage((
                service: service,
                command: command,
                payload: accessory.FaceMessage(
                  header: accessory.Header(
                    anchor: header.anchor,
                    command: command,
                    version: 1,
                    ack: true,
                  ),
                ).writeToBuffer(),
              )).catchError(_fail),
            );
          }
          continue;
        }
        if (service == 1) _incoming.add(data);
        _messages.add((
          service: service,
          command: command,
          payload: Uint8List.fromList(data.sublist(data[0] == 255 ? 3 : 1)),
        ));
      }
    } catch (error, stack) {
      _fail(error, stack);
    }
  }

  @override
  Future<void> sendMessage(OPlusMessage message) {
    if (!_ready ||
        _closed ||
        !OafServiceProtocol.profiles.containsKey(message.service) ||
        message.command < 0 ||
        message.command > 65535) {
      throw StateError('Invalid OAF business request');
    }
    final data = Uint8List.fromList([
      if (message.service != OafServiceProtocol.files &&
          message.service != OafServiceProtocol.incomingFiles)
        if (message.command < 255)
          message.command
        else ...[
          255,
          message.command & 255,
          message.command >> 8,
        ],
      ...message.payload,
    ]);
    final operation = _writes.then((_) async {
      if (_closed) throw StateError('OAF session closed');
      await openService(message.service);
      final channels = _channels[message.service];
      if (channels == null ||
          channels.isEmpty ||
          !_ownsChannels(message.service, channels)) {
        throw StateError('OAF service channel unavailable');
      }
      final index =
          (message.service == OafServiceProtocol.files ||
              message.service == OafServiceProtocol.incomingFiles)
          ? message.command - 100
          : 0;
      if (index < 0 || index >= channels.length) {
        throw StateError('OAF service channel unavailable');
      }
      final session = channels[index];
      // Classic DM uses ordinary frames for queries. Keep binding and BLE protected.
      final secure =
          connection.connectType != ConnectType.spp ||
          (message.service == 1 && !_classicQueries.contains(message.command));
      await _sendAfp(
        session,
        secure ? [4, ..._cipher!.encrypt(data)] : [0, ...data],
      );
    });
    _writes = operation.catchError((Object _) {});
    return operation;
  }

  @override
  Future<void> send(Uint8List data) =>
      Future.error(UnsupportedError('Use OAF service messages'));

  void _fail(Object error, [StackTrace? stack]) {
    if (_closed) return;
    if (!_ready) _packets.addError(error, stack);
    unawaited(dispose());
  }

  @override
  Future<void> dispose() async {
    if (_closed) return;
    _closed = true;
    _ready = false;
    for (final entry in _opening.values) {
      if (!entry.done.isCompleted) {
        entry.done.completeError(StateError('OAF session closed'));
      }
    }
    _states.add(false);
    await fileReceiver.cancel();
    if (_ownsMeter) await _trafficMeter.dispose();
    await _dataSubscription?.cancel();
    await _connectionSubscription?.cancel();
    if (_started) await _iterator.cancel();
    await connection.dispose();
    _frames.clear();
    _afp?.clear();
    // A pre-subscription failure leaves this single-subscription stream unlistened.
    unawaited(_packets.close());
    await Future.wait([_messages.close(), _incoming.close(), _states.close()]);
  }
}
