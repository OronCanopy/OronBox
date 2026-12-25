import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/device/oplus/protocol/oaf_file_receiver.dart';

void main() {
  test('incoming file verifies content and completion, and releases after cancellation', () async {
    final packets = StreamController<(int, Uint8List)>.broadcast();
    final commands = <Map<String, dynamic>>[];
    final data = Uint8List.fromList([1, 2, 3, 4]);
    void control(Map<String, Object> value) =>
        packets.add((100, Uint8List.fromList(utf8.encode(jsonEncode(value)))));
    final receiver = OafFileReceiver(
      packets: packets.stream,
      channels: () => 3,
      write: (channel, bytes) async {
        expect(channel, 100);
        final m = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
        commands.add(m);
        if (m['msgId'] == 'filetransfer-setup-rsp') {
          packets.add((101, Uint8List.fromList([1, ...data.take(2)])));
        } else if (m['msgId'] == 'filetransfer-window-size') {
          expect(m['windowSize'], 3);
          packets.add((101, Uint8List.fromList([1, ...data.skip(2)])));
        } else if (m['msgId'] == 'filetransfer-complete-req') {
          control({
            'msgId': 'filetransfer-complete-rsp',
            'transId': 7,
            'result': 0,
          });
        }
      },
    );
    Future<void> request() async => control({
      'msgId': 'filetransfer-setup-req',
      'transId': 7,
      'fileName': 'note.opus',
      'fileSize': 4,
      'channelId': '101',
      'md5': md5.convert(data).toString(),
    });
    final bytes = await receiver.receive(
      name: 'note.opus',
      size: 4,
      digest: md5.convert(data).toString(),
      request: request,
    );
    expect(bytes, data);
    expect(commands.map((m) => m['msgId']), [
      'filetransfer-setup-rsp',
      'filetransfer-window-size',
      'filetransfer-complete-req',
    ]);
    await expectLater(
      receiver.receive(
        name: 'note.opus',
        size: 4,
        digest: 'wrong',
        request: request,
      ),
      throwsFormatException,
    );
    final pending = receiver.receive(
      name: 'other.opus',
      size: 1,
      digest: '',
      request: () async {},
    );
    final cancelled = expectLater(pending, throwsStateError);
    await receiver.cancel();
    await cancelled;
    expect(
      await receiver.receive(
        name: 'note.opus',
        size: 4,
        digest: md5.convert(data).toString(),
        request: request,
      ),
      data,
    );
    await packets.close();
  });
}
