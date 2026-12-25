import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Channel 100 carries JSON control messages. Data channels use byte credits.
class OafFileSender {
  OafFileSender({
    required this.container,
    required this.peer,
    required this.channels,
    required this.controlPackets,
    required this.write,
    this.serialize,
    this.nextChannel,
  });
  final Future<void> Function(Future<void> Function())? serialize;
  final int container, peer, channels;
  final int Function()? nextChannel;
  var _cancelled = Completer<void>();
  final Stream<Uint8List> controlPackets;
  final Future<void> Function(int channel, Uint8List bytes) write;
  final _pending = <int, StreamIterator<Map<String, dynamic>>>{};

  Future<void> cancel() async {
    _cancelled.complete();
    _cancelled = Completer<void>();
    final active = _transactions.values.toList();
    final current = _pending.values.toList();
    _pending.clear();
    _transactions.clear();
    for (final transfer in active) {
      try {
        await write(
          100,
          Uint8List.fromList(
            utf8.encode(
              jsonEncode({
                'msgId': 'filetransfer-cancel-req',
                'transId': transfer.id,
                'fileName': transfer.name,
                'reason': 0,
              }),
            ),
          ),
        ).timeout(const Duration(seconds: 2));
      } catch (_) {}
    }
    await Future.wait(current.map((events) => events.cancel()));
  }

  final _transactions = <int, ({int id, String name})>{};

  int _nextId = Random.secure().nextInt(0x7ffffffd) + 1;

  Future<void> send({
    int? channel,
    required String name,
    required String uri,
    required Uint8List bytes,
    void Function(double)? onProgress,
  }) async {
    final cancelled = _cancelled;
    Future<void> run() async {
      if (cancelled.isCompleted) throw StateError('OAF transfer cancelled');
      await _send(
        channel: channel ?? nextChannel?.call() ?? 101,
        name: name,
        uri: uri,
        bytes: bytes,
        onProgress: onProgress,
      );
    }

    await Future.any<void>([
      serialize?.call(run) ?? run(),
      cancelled.future.then((_) => throw StateError('OAF transfer cancelled')),
    ]);
  }

  Future<void> _send({
    required int channel,
    required String name,
    required String uri,
    required Uint8List bytes,
    void Function(double)? onProgress,
  }) async {
    if (bytes.isEmpty || name.isEmpty || name.contains(RegExp(r'[/\\\x00]'))) {
      throw const FormatException('Invalid OAF file');
    }
    if (channel < 101 ||
        channel >= 100 + channels ||
        _pending.containsKey(channel)) {
      throw StateError('OAF file channel unavailable');
    }
    final id = _nextId++;
    Future<void> control(String type, Map<String, Object> fields) => write(
      100,
      Uint8List.fromList(
        utf8.encode(
          jsonEncode({
            'msgId': 'filetransfer-$type',
            'transId': id,
            'fileName': name,
            ...fields,
          }),
        ),
      ),
    );
    final events = StreamIterator(
      controlPackets
          .map(
            (packet) => jsonDecode(utf8.decode(packet)) as Map<String, dynamic>,
          )
          .where((e) => e['transId'] == id),
    );
    _pending[channel] = events;
    _transactions[channel] = (id: id, name: name);
    var offset = 0;
    var window = 0;
    var setupAccepted = false;
    var completed = false;
    try {
      final elapsed = Stopwatch()..start();
      Future<bool>? initial = events.moveNext()..ignore();
      await control('setup-req', {
        'filePath': '',
        'fileSize': bytes.length,
        'peerId': '$peer',
        'containerId': '$container',
        'channelId': '$channel',
        'fileInfo': uri,
        'md5': md5.convert(bytes).toString(),
      });
      while (await (initial ?? events.moveNext()).timeout(
        const Duration(seconds: 30),
      )) {
        initial = null;
        if (elapsed.elapsed >= const Duration(minutes: 20)) {
          throw TimeoutException('OAF file transfer timed out');
        }
        if (_pending[channel] != events) {
          throw StateError('OAF transfer cancelled');
        }
        final event = events.current;

        int credits;
        switch (event['msgId']) {
          case 'filetransfer-setup-rsp':
            if (window != 0 ||
                event['result'] != 0 ||
                event['flowControlFlag'] != 2) {
              throw StateError('OAF setup rejected (${event["reason"]})');
            }
            setupAccepted = true;
            window = event['maxWindowSize'] as int;
            credits = window;
          case 'filetransfer-window-size':
            credits = event['windowSize'] as int;
          case 'filetransfer-receive-progress':
            continue;
          case 'filetransfer-complete-req':
            // The MCU sends an empty name. The transfer ID identifies the file.
            final returned = event['fileName'];
            if (offset != bytes.length ||
                (returned != '' && returned != name)) {
              throw const FormatException('Incomplete OAF file');
            }
            await control('complete-rsp', {'result': 0, 'reason': -1});
            completed = true;
            return;
          default:
            throw StateError('OAF transfer interrupted');
        }
        if (window < 2 || credits <= 0 || credits > window || window > 65535) {
          throw const FormatException('Invalid OAF file credit');
        }
        if (offset == bytes.length) continue;
        if (credits == 1) {
          throw const FormatException('Missing OAF data credit');
        }
        final end = min(bytes.length, offset + credits - 1);
        final data = Uint8List(end - offset + 1)..[0] = 1;
        data.setRange(1, data.length, bytes, offset);
        await write(channel, data);
        offset = end;
        onProgress?.call(offset / bytes.length);
      }
      throw StateError('OAF transfer link closed');
    } finally {
      if (setupAccepted && !completed && _pending[channel] == events) {
        try {
          await control('cancel-req', {
            'reason': 0,
          }).timeout(const Duration(seconds: 2));
        } catch (_) {}
      }
      if (_pending[channel] == events) {
        _pending.remove(channel);
        _transactions.remove(channel);
      }
      await events.cancel();
    }
  }
}
