part of 'miwear_engineering_system.dart';

class _EngineeringFileDownload {
  _EngineeringFileDownload({
    required this.ble,
    required this.writeLength,
    required this.transport,
    required this.write,
    required this.progress,
  });
  final bool ble;
  final int writeLength;
  final Transport transport;
  final void Function(Uint8List) write;
  final void Function(int, int) progress;
  void Function(Uint8List)? _receive;
  void Function()? _cancel;
  void onData(Uint8List data) => _receive?.call(data);
  void cancel() => _cancel?.call();

  Future<void> run(String path) async {
    final pending = <int>[];
    final done = Completer<void>();
    int? total;
    var received = 0;
    var retry = 0;
    Timer? timer;
    void fail(Object error, [StackTrace? stack]) {
      if (!done.isCompleted) done.completeError(error, stack);
    }

    void arm() {
      timer?.cancel();
      timer = Timer(
        const Duration(seconds: 10),
        () => fail(
          const MiWearEngineeringException(
            'engineering_timeout',
            'engineering_timeout',
          ),
        ),
      );
    }

    Future<void> send(String message) async {
      try {
        final bytes = Uint8List.fromList(utf8.encode(message));
        if (ble && bytes.length > writeLength) {
          throw const MiWearEngineeringException(
            'engineering_mtu',
            'engineering_mtu',
          );
        }
        await transport.send(bytes).timeout(const Duration(seconds: 10));
      } catch (error, stack) {
        fail(error, stack);
      }
    }

    _cancel = () =>
        fail(const MiWearEngineeringException('cancelled', 'cancelled'));
    _receive = (data) {
      if (done.isCompleted) return;
      try {
        arm();
        pending.addAll(data);
        while (pending.isNotEmpty && !done.isCompleted) {
          if (pending.first != 0x40) {
            if (pending.contains(0)) {
              throw MiWearEngineeringException(
                'engineering_response',
                'engineering_response',
                utf8.decode(pending, allowMalformed: true),
              );
            }
            return;
          }
          if (pending.length < 5) return;
          final length = ByteData.sublistView(
            Uint8List.fromList(pending.take(5).toList()),
          ).getUint32(1, Endian.big);
          if (total == null) {
            total = length;
            pending.removeRange(0, 5);
            progress(0, length);
            if (length == 0) done.complete();
            continue;
          }
          final logicalBlock = ble ? 4480 : 40960;
          if (length == 0 ||
              length > logicalBlock ||
              received + length > total!) {
            throw const MiWearEngineeringException(
              'engineering_response',
              'engineering_response',
            );
          }
          if (pending.length < length + 9) return;
          final block = Uint8List.fromList(pending.sublist(5, length + 5));
          final checksum = ByteData.sublistView(
            Uint8List.fromList(pending.sublist(length + 5, length + 9)),
          ).getUint32(0, Endian.big);
          pending.removeRange(0, length + 9);
          final sum = block.fold<int>(
            0,
            (sum, byte) => (sum + byte) & 0xffffffff,
          );
          if (sum != checksum) {
            if (received + length == total || retry++ >= 3) {
              throw const MiWearEngineeringException(
                'engineering_checksum',
                'engineering_checksum',
              );
            }
            unawaited(send('063'));
            return;
          }
          retry = 0;
          write(block);
          received += length;
          progress(received, total!);
          if (received == total) {
            done.complete();
          } else {
            unawaited(send('062'));
          }
        }
      } catch (error, stack) {
        fail(error, stack);
      }
    };
    // The request can produce the length header and first block inline.
    unawaited(done.future.then<void>((_) {}, onError: (Object _) {}));
    arm();
    try {
      await send('061$path');
      await done.future;
    } finally {
      timer?.cancel();
      _receive = null;
      _cancel = null;
    }
  }
}
