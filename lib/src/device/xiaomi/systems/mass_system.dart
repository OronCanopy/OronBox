import 'dart:async';
import 'dart:collection';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto;
import 'package:oronbox/src/core/errors/coded_error.dart';
import 'package:oronbox/src/core/logging/logging_service.dart';
import 'package:oronbox/src/device/xiaomi/systems/xiaomi_system.dart';
import 'package:oronbox/src/device/core/device_state.dart';
import 'package:oronbox/src/device/xiaomi/protocol/generated/wear.pb.dart'
    as pb;
import 'package:oronbox/src/device/xiaomi/protocol/generated/wear_common.pbenum.dart'
    as pb_common;
import 'package:oronbox/src/device/xiaomi/protocol/generated/wear_mass.pb.dart';
import 'package:oronbox/src/device/xiaomi/protocol/packet/l2_packet.dart';
import 'package:oronbox/src/device/xiaomi/protocol/packet/mass_packet.dart';
import 'package:oronbox/src/device/xiaomi/protocol/transport/mass_transfer.dart';

typedef XiaomiMassSendExecutor = Future<void> Function({
  required Uint8List fileData,
  required MassDataType dataType,
  int? expectedSliceLength,
  void Function(SendMassCallbackData data)? onProgress,
});

class XiaomiMassSendQueue {
  XiaomiMassSendQueue({required this.execute});

  final XiaomiMassSendExecutor execute;
  final _pending = Queue<_MassSendJob>();
  final _inFlight = <String, _MassSendJob>{};
  bool _draining = false;

  Future<void> enqueue({
    required Uint8List fileData,
    required MassDataType dataType,
    int? expectedSliceLength,
    void Function(SendMassCallbackData data)? onProgress,
  }) {
    final data = Uint8List.fromList(fileData);
    // The same bytes can legitimately be sent as different MASS payloads.
    // The data type and negotiated slice size are part of the transfer
    // contract, so they must participate in coalescing as well.
    final key = [
      dataType.value,
      expectedSliceLength ?? -1,
      crypto.md5.convert(data),
    ].join(':');
    final existing = _inFlight[key];
    if (existing != null) {
      existing.listeners.add(onProgress);
      return existing.completer.future;
    }

    final job = _MassSendJob(
      key: key,
      fileData: data,
      dataType: dataType,
      expectedSliceLength: expectedSliceLength,
      onProgress: onProgress,
    );
    _inFlight[key] = job;
    _pending.add(job);
    _drain();
    return job.completer.future;
  }

  /// Fails all queued requests when the underlying link is no longer usable.
  ///
  /// The active transport operation is allowed to unwind through its normal
  /// error path, but its public future is completed immediately so callers do
  /// not wait for a transfer timeout after a disconnect.
  void abortPending([Object? reason, StackTrace? stackTrace]) {
    final error = reason ?? StateError('Xiaomi MASS transfer aborted');
    for (final job in _pending) {
      if (!job.completer.isCompleted) {
        job.completer.completeError(error, stackTrace ?? StackTrace.current);
      }
    }
    for (final job in _inFlight.values) {
      if (!job.completer.isCompleted) {
        job.completer.completeError(error, stackTrace ?? StackTrace.current);
      }
    }
    _pending.clear();
    _inFlight.clear();
  }

  void _drain() {
    if (_draining) return;
    _draining = true;
    unawaited(_drainAsync());
  }

  Future<void> _drainAsync() async {
    try {
      while (_pending.isNotEmpty) {
        final job = _pending.removeFirst();
        try {
          await execute(
            fileData: job.fileData,
            dataType: job.dataType,
            expectedSliceLength: job.expectedSliceLength,
            onProgress: job.emitProgress,
          );
          if (!job.completer.isCompleted) job.completer.complete();
        } catch (error, stackTrace) {
          if (!job.completer.isCompleted) {
            job.completer.completeError(error, stackTrace);
          }
        } finally {
          _inFlight.remove(job.key);
        }
      }
    } finally {
      _draining = false;
      if (_pending.isNotEmpty) _drain();
    }
  }
}

class _MassSendJob {
  _MassSendJob({
    required this.key,
    required this.fileData,
    required this.dataType,
    required this.expectedSliceLength,
    required void Function(SendMassCallbackData data)? onProgress,
  }) {
    listeners.add(onProgress);
  }

  final String key;
  final Uint8List fileData;
  final MassDataType dataType;
  final int? expectedSliceLength;
  final completer = Completer<void>();
  final listeners = <void Function(SendMassCallbackData data)?>[];

  void emitProgress(SendMassCallbackData data) {
    for (final listener in List<void Function(SendMassCallbackData data)?>.from(
      listeners,
    )) {
      if (listener == null) continue;
      try {
        listener(data);
      } catch (_) {
        // A progress consumer must not abort the transport operation.
      }
    }
  }
}

class XiaomiMassPrepareException extends ProtocolException
    implements CodedError {
  const XiaomiMassPrepareException(super.message);

  @override
  String get code => message;

  @override
  Object? get details => null;
}

class XiaomiMassSystem extends XiaomiSystem {
  static final _log = getLogger('XiaomiMassSystem');

  late final XiaomiMassSendQueue _sendQueue = XiaomiMassSendQueue(
    execute:
        ({
          required fileData,
          required dataType,
          expectedSliceLength,
          onProgress,
        }) => _sendFileNow(
          fileData: fileData,
          dataType: dataType,
          expectedSliceLength: expectedSliceLength,
          onProgress: onProgress,
        ),
  );

  late final MassTransfer _transfer = MassTransfer(
    sendPbPacket: component.sendPbPacket,
    sar: component.sar,
    requestPool: component.requestPool,
    deviceAddr: entity.id,
    tracer: component.protocolTracer,
  );

  Future<void> sendFile({
    required Uint8List fileData,
    required MassDataType dataType,
    int? expectedSliceLength,
    void Function(SendMassCallbackData data)? onProgress,
  }) async {
    return _sendQueue.enqueue(
      fileData: fileData,
      dataType: dataType,
      expectedSliceLength: expectedSliceLength,
      onProgress: onProgress,
    );
  }

  void abortPending([Object? reason, StackTrace? stackTrace]) {
    _sendQueue.abortPending(reason, stackTrace);
  }

  @override
  Future<void> dispose() async {
    _sendQueue.abortPending(StateError('Xiaomi MASS system disposed'));
    await super.dispose();
  }

  Future<void> _sendFileNow({
    required Uint8List fileData,
    required MassDataType dataType,
    int? expectedSliceLength,
    void Function(SendMassCallbackData data)? onProgress,
  }) async {
    if (component.sppV1 || component.bleV1) {
      return _sendV1File(
        fileData: fileData,
        dataType: dataType,
        expectedSliceLength: expectedSliceLength,
        onProgress: onProgress,
      );
    }
    return _transfer.sendFileWithKnownSliceLength(
      fileData: fileData,
      dataType: dataType,
      expectedSliceLength: expectedSliceLength,
      onProgress: onProgress,
    );
  }

  Future<void> _sendV1File({
    required Uint8List fileData,
    required MassDataType dataType,
    int? expectedSliceLength,
    void Function(SendMassCallbackData data)? onProgress,
  }) async {
    final md5 = Uint8List.fromList(crypto.md5.convert(fileData).bytes);
    final reply = await component.requestPool.request<pb.WearPacket>(
      packet: pb.WearPacket(
        type: pb.WearPacket_Type.MASS,
        id: Mass_MassID.PREPARE.value,
        mass: Mass(
          prepareRequest: PrepareRequest(
            dataType: dataType.value,
            dataId: md5,
            dataLength: fileData.length,
          ),
        ),
      ),
      typeMatcher: (packet) =>
          packet.type == pb.WearPacket_Type.MASS &&
          packet.id == Mass_MassID.PREPARE.value &&
          (packet.hasMass() ||
              packet.hasErrorCode() ||
              packet.unknownFields.hasField(100)),
      responseMapper: (packet) => packet,
      timeout: const Duration(seconds: 10),
    );
    final response = _v1PrepareResponse(reply);
    final resume = response?.remainedDataLength ?? 0;
    if (resume < 0 || resume > fileData.length) {
      throw const ProtocolException('Invalid Xiaomi v1 resume position');
    }
    final negotiated = response != null && response.hasExpectedSliceLength()
        ? response.expectedSliceLength
        : null;
    // BLE V1 uses the MASS reply on success and the original install
    // segment length only when the prepare command is unsupported.
    final segmentLength = response == null ? expectedSliceLength : negotiated;
    final chunkSize = component.bleV1
        ? (segmentLength != null && segmentLength > 0 ? segmentLength : 4096)
        : expectedSliceLength ?? negotiated ?? 2048;
    final packet = MassPacket.build(fileData, dataType, md5: md5);
    final partSize = chunkSize - 4;
    final total = packet.fragmentCount(partSize, sentLength: resume);
    var current = 0;
    for (final fragment in packet.fragments(
      fragmentSize: partSize,
      sentLength: resume,
      preserveOriginalLength: component.bleV1,
    )) {
      current++;
      final chunk = BytesBuilder()
        ..addByte(total & 0xff)
        ..addByte((total >> 8) & 0xff)
        ..addByte(current & 0xff)
        ..addByte((current >> 8) & 0xff)
        ..add(fragment);
      if (component.bleV1) {
        await component.bleV1Link.sendUpload(chunk.toBytes());
      } else {
        await component.sendSppV1MassChunk(chunk.toBytes());
      }
      onProgress?.call(
        SendMassCallbackData(
          progress: fileData.isEmpty
              ? 1
              : (resume + (fileData.length - resume) * current / total) /
                    fileData.length,
          totalParts: total,
          currentPartNum: current,
          actualDataPayloadLen: fragment.length,
        ),
      );
    }
  }

  PrepareResponse? _v1PrepareResponse(pb.WearPacket reply) {
    // MiFitness falls back only for an unsupported command. Status 1
    // inside PrepareResponse means BUSY and must never start an upload.
    if (reply.hasErrorCode() || reply.unknownFields.hasField(100)) {
      final code =
          reply.unknownFields.getField(100)?.varints.lastOrNull?.toInt() ??
          reply.errorCode.value;
      if (component.bleV1 && code == pb_common.ErrorCode.NOT_SUPPORT.value) {
        return null;
      }
      final error = pb_common.ErrorCode.valueOf(code);
      _log.warning('[${entity.id}] MASS prepare errorCode=$code ($error)');
      throw XiaomiMassPrepareException(switch (error) {
        pb_common.ErrorCode.BUSY_IN_OTA ||
        pb_common.ErrorCode.BUSY_IN_UPLOAD_LOG ||
        pb_common.ErrorCode.BUSY_IN_A2DP => 'device_busy',
        pb_common.ErrorCode.NOT_SUPPORT => 'unsupported',
        _ => 'file_transfer_failed',
      });
    }
    if (!reply.mass.hasPrepareResponse()) {
      _log.warning('[${entity.id}] MASS prepare missing response');
      throw const XiaomiMassPrepareException('file_transfer_failed');
    }
    final response = reply.mass.prepareResponse;
    // Newer device status codes (including 9 and 10) are not in wear_common.
    final status =
        response.unknownFields.getField(2)?.varints.lastOrNull?.toInt() ??
        (response.hasPrepareStatus() ? response.prepareStatus.value : null);
    if (status != pb_common.PrepareStatus.READY.value) {
      final reason = status == null
          ? null
          : pb_common.PrepareStatus.valueOf(status);
      _log.warning('[${entity.id}] MASS prepare status=$status ($reason)');
      throw XiaomiMassPrepareException(switch (reason) {
        pb_common.PrepareStatus.BUSY => 'device_busy',
        pb_common.PrepareStatus.DUPLICATED => 'file_already_exists',
        pb_common.PrepareStatus.LOW_STORAGE => 'install_low_storage',
        pb_common.PrepareStatus.LOW_BATTERY => 'install_low_battery',
        pb_common.PrepareStatus.OP_NOT_SUPPORT => 'unsupported',
        pb_common.PrepareStatus.EXCEED_QUANTITY_LIMIT =>
          'install_quantity_limit',
        pb_common.PrepareStatus.NETWORK_ERROR => 'network_error',
        _ => 'file_transfer_failed',
      });
    }
    return response;
  }

  Future<ReverseMassReceiveResult> beginReverseMassReceive(
    L2Channel channel, {
    required void Function(ReceiveMassCallbackData) progressCb,
  }) {
    return _transfer.beginReverseMassReceive(channel, progressCb: progressCb);
  }

  Future<ReverseMassReceiveResult> beginReverseMassReceiveMulti(
    List<L2Channel> channels, {
    required void Function(ReceiveMassCallbackData) progressCb,
  }) {
    return _transfer.beginReverseMassReceiveMulti(
      channels,
      progressCb: progressCb,
    );
  }

  void clearReverseMassWait(L2Channel channel) {
    _transfer.clearReverseMassWait(channel);
  }

  void cancelReverseMassReceive(L2Channel channel) {
    _transfer.cancelReverseMassReceive(channel);
  }

  @override
  void onLayer2Packet(L2Channel channel, L2OpCode opcode, Uint8List payload) {
    if (channel == L2Channel.pb) {
      return;
    }
    if (_transfer.reverseMassWaits.containsKey(channel.value)) {
      _transfer.handleReverseMassPayload(channel, payload);
    }
  }
}
