import 'dart:typed_data';

import 'package:fixnum/fixnum.dart';
import 'package:oronbox/src/device/core/system.dart';

import '../oplus_session_transport.dart';
import '../protocol/generated/recorder.pb.dart' as pb;
import 'oplus_request_system.dart';

class OPlusRecordingSystem extends System {
  OPlusRecordingSystem(this.active);
  final Future<OPlusSession> Function() active;
  final _records = <String, pb.RecordInfo>{};
  OPlusSession? _receiving;
  int _receiveGeneration = 0;

  Future<List<pb.RecordInfo>> list() async {
    final result = <String, pb.RecordInfo>{};
    final requests = entity.system<OPlusRequestSystem>()!;
    for (var page = 1; ; page++) {
      final response = pb.RecordListResponse.fromBuffer(
        await requests.exchange(
          43,
          1,
          pb.RecordListRequest(
            pageNo: page,
            pageSize: 20,
            timeStamp: Int64.ZERO,
          ).writeToBuffer(),
        ),
      );
      if (response.code != 0) {
        throw StateError('OPlus recording list rejected (${response.code})');
      }
      for (final item in response.recordInfoList) {
        if (!item.hasFileId() ||
            item.fileName.isEmpty ||
            !item.hasFileSize() ||
            item.fileSize < 0 ||
            result.containsKey(item.fileId.toString())) {
          throw const FormatException('Invalid OPlus recording list');
        }
        result[item.fileId.toString()] = item;
      }
      if (result.length >= response.totalSize) break;
      if (response.recordInfoList.isEmpty) {
        throw const FormatException('Incomplete OPlus recording list');
      }
    }
    _records
      ..clear()
      ..addAll(result);
    return result.values.toList(growable: false);
  }

  Future<Uint8List> download(
    String id, {
    void Function(double)? onProgress,
  }) async {
    final record = _records[id];
    if (record == null) throw StateError('OPlus recording no longer exists');
    if (_receiving != null) {
      throw StateError('OPlus recording download already active');
    }
    final generation = ++_receiveGeneration;
    final session = await active();
    if (generation != _receiveGeneration || _receiving != null) {
      throw StateError('OPlus recording download cancelled');
    }
    _receiving = session;
    try {
      await session.openService(143);
      if (!identical(_receiving, session)) {
        throw StateError('OPlus recording download cancelled');
      }
      return await session.fileReceiver.receive(
        name: record.fileName,
        size: record.fileSize,
        digest: record.fileMd5,
        onProgress: onProgress,
        request: () async {
          final response = pb.RecordResponse.fromBuffer(
            await entity.system<OPlusRequestSystem>()!.exchange(
              43,
              2,
              pb.RecordTransferRequest(fileId: record.fileId).writeToBuffer(),
            ),
          );
          if (response.code != 0) {
            throw StateError(
              'OPlus recording download rejected (${response.code})',
            );
          }
        },
      );
    } finally {
      if (identical(_receiving, session)) _receiving = null;
    }
  }

  Future<void> cancel() async {
    ++_receiveGeneration;
    final session = _receiving;
    _receiving = null;
    await session?.fileReceiver.cancel();
  }

  @override
  void onData(Uint8List data) {}
  @override
  Future<void> dispose() => cancel();
}
