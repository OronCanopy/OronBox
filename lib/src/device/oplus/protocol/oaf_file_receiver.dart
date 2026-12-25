import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

class OafFileReceiver {
  OafFileReceiver({
    required this.packets,
    required this.write,
    required this.channels,
  });
  final Stream<(int, Uint8List)> packets;
  final Future<void> Function(int, Uint8List) write;
  final int Function() channels;
  StreamIterator<(int, Uint8List)>? _events;
  Completer<void>? _drained;
  int? _transaction;
  String? _name;

  Future<void> _control(String kind, Map<String, Object> fields) => write(
    100,
    Uint8List.fromList(
      utf8.encode(
        jsonEncode({
          'msgId': 'filetransfer-$kind',
          'transId': _transaction,
          'fileName': _name,
          ...fields,
        }),
      ),
    ),
  );

  Future<Uint8List> receive({
    String? name,
    int? size,
    String digest = '',
    String? fileInfo,
    bool reportProgress = false,
    required Future<void> Function() request,
    void Function(double)? onProgress,
  }) async {
    if (_events != null) throw StateError('OAF receive already active');
    if ((size != null && size < 0) ||
        (name == null ? fileInfo == null : name.isEmpty)) {
      throw const FormatException('Invalid OAF receive request');
    }
    final events = StreamIterator(packets);
    _events = events;
    final drained = _drained = Completer<void>();
    _name = name;
    final buffer = BytesBuilder(copy: false);
    var channel = -1;
    var completing = false;
    var expectedDigest = digest.toLowerCase();
    var packetsReceived = 0;
    try {
      final initial = events.moveNext()..ignore();
      final requestFailed = Completer<bool>();
      requestFailed.future.ignore();
      final requested = Future<void>.sync(request);
      requested.then<void>(
        (_) {},
        onError: (Object error, StackTrace stack) {
          if (!requestFailed.isCompleted) {
            requestFailed.completeError(error, stack);
          }
        },
      );
      Future<bool>? next = initial;
      while (await Future.any([next ?? events.moveNext(), requestFailed.future])
          .timeout(const Duration(seconds: 30))) {
        next = null;
        final (port, packet) = events.current;
        if (port == 100) {
          final event = jsonDecode(utf8.decode(packet)) as Map<String, dynamic>;
          if (event['msgId'] == 'filetransfer-setup-req' &&
              _transaction == null) {
            if (name != null && event['fileName'] != name ||
                fileInfo != null && event['fileInfo'] != fileInfo) {
              continue;
            }
            final id = event['transId'],
                target = int.tryParse('${event['channelId']}');
            if (id is! int ||
                target == null ||
                target < 101 ||
                target >= 100 + channels() ||
                event['fileName'] is! String ||
                (event['fileName'] as String).isEmpty ||
                event['fileSize'] is! int ||
                (event['fileSize'] as int) < 0 ||
                size != null && event['fileSize'] != size) {
              throw const FormatException('Invalid OAF incoming file metadata');
            }
            final offered = event['md5'];
            if (offered is String &&
                offered.isNotEmpty &&
                digest.isNotEmpty &&
                offered.toLowerCase() != digest.toLowerCase()) {
              throw const FormatException('OAF incoming file digest differs');
            }
            if (expectedDigest.isEmpty && offered is String) {
              expectedDigest = offered.toLowerCase();
            }
            size ??= event['fileSize'] as int;
            _name = event['fileName'] as String;
            _transaction = id;
            channel = target;
            await _control('setup-rsp', {
              'result': 0,
              'reason': -1,
              'flowControlFlag': reportProgress ? -1 : 2,
              'maxWindowSize': reportProgress ? 0 : 16384,
            });
          } else if (event['transId'] == _transaction && _transaction != null) {
            switch (event['msgId']) {
              case 'filetransfer-complete-rsp':
                if (!completing || event['result'] != 0) {
                  throw StateError('OAF receive completion rejected');
                }
                final bytes = buffer.takeBytes();
                await requested;
                return bytes;
              case 'filetransfer-cancel-req':
                await _control('cancel-rsp', {'result': 0, 'reason': -1});
                throw StateError('OAF incoming file cancelled by peer');
              case 'filetransfer-error':
                throw StateError(
                  'OAF incoming file failed (${event['reason']})',
                );
              case 'filetransfer-appalive-req':
                await _control('appalive-rsp', {'result': 0, 'reason': -1});
            }
          }
        } else if (port == channel) {
          if (completing ||
              packet.isEmpty ||
              packet.first & 1 != 1 ||
              buffer.length + packet.length - 1 > size!) {
            throw const FormatException('Invalid OAF incoming file data');
          }
          buffer.add(Uint8List.sublistView(packet, 1));
          onProgress?.call(size == 0 ? 1 : buffer.length / size);
          if (reportProgress) {
            if (++packetsReceived % 5 == 0 || buffer.length == size) {
              await _control('receive-progress', {'progress': buffer.length});
            }
          } else if (buffer.length < size) {
            await _control('window-size', {'windowSize': packet.length});
          }
        }
        if (_transaction != null && buffer.length == size && !completing) {
          if (expectedDigest.isNotEmpty &&
              md5.convert(buffer.toBytes()).toString() != expectedDigest) {
            throw const FormatException('OAF received file checksum failed');
          }
          completing = true;
          await _control('complete-req', {});
        }
      }
      throw StateError('OAF incoming file stream closed');
    } catch (_) {
      if (_transaction != null) {
        try {
          await _control('cancel-req', {
            'reason': 0,
          }).timeout(const Duration(seconds: 2));
        } catch (_) {}
      }
      rethrow;
    } finally {
      await events.cancel();
      _events = null;
      _transaction = null;
      _name = null;
      drained.complete();
      _drained = null;
    }
  }

  Future<void> cancel() async {
    final drained = _drained;
    await _events?.cancel();
    await drained?.future;
  }
}
