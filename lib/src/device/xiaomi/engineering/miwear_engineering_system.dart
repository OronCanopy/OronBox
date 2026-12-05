import 'package:archive/archive.dart' show getCrc32;
import 'package:oronbox/src/core/errors/coded_error.dart';

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:oronbox/src/device/core/system.dart';
import 'package:oronbox/src/device/core/transport.dart';

part 'engineering_file_download.dart';

class MiWearEngineeringSystem extends System {
  static const maxPsnLength = 20;

  MiWearEngineeringSystem({
    required this.ble,
    required this.writeLength,
    this.bleWriteWindow = 4,
    this.onLog,
    this.onReply,
  });

  final bool ble;
  final int writeLength;
  final int bleWriteWindow;
  final void Function(String)? onLog;
  final void Function(String)? onReply;
  final _buffer = <int>[];
  Completer<String>? _reply;
  String? _expected;
  bool _cancelled = false;
  bool _disposed = false;
  bool _busy = false;
  bool _collectLines = false;
  bool _sensitive = false;
  void Function(Uint8List)? _binaryReceiver;
  void Function()? _cancelBinary;
  final _lines = <String>[];

  @override
  void onData(Uint8List data) {
    if (_disposed) return;
    final receiver = _binaryReceiver;
    if (receiver != null) {
      receiver(data);
      return;
    }
    if (_reply == null) {
      onLog?.call(utf8.decode(data, allowMalformed: true));
      return;
    }
    _buffer.addAll(data);
    if (_expected == 'upload') {
      final text = ascii
          .decode(_buffer, allowInvalid: true)
          .replaceAll('\x00', '');
      final match = RegExp(r'(?:^|[^0-9])(3[0-4][01])(?=$|[^0-9])')
          .firstMatch(text);
      if (match != null) _complete(match.group(1)!);
      return;
    }
    var finished = false;
    while (_reply != null) {
      final end = _buffer.indexOf(10);
      if (end < 0) {
        if (finished) _complete(_lines.join('\n'));
        return;
      }
      final line = utf8
          .decode(_buffer.sublist(0, end), allowMalformed: true)
          .replaceAll('\x00', '')
          .trimRight();
      _buffer.removeRange(0, end + 1);
      if (_collectLines) {
        _lines.add(line);
        onReply?.call(_lines.join('\n'));
        if (line
                .replaceAll(RegExp(r'\s*=\s*'), '=')
                .startsWith(
                  (_expected ?? '').replaceAll(RegExp(r'\s*=\s*'), '='),
                ) ||
            engineeringResponseIsError(line)) {
          finished = true;
        }
        continue;
      }
      if (_expected != null && line.startsWith(_expected!)) {
        _complete(line);
      } else if (line.contains('ERROR') || line.contains('unknown cmd')) {
        _fail('engineering_response');
      }
    }
  }

  void _complete(String text) {
    if (!_sensitive && text != '310' && text != '311') onLog?.call(text);
    final reply = _reply;
    _reply = null;
    _buffer.clear();
    reply?.complete(text);
  }

  void _fail(String code) {
    final reply = _reply;
    final output = [
      ..._lines,
      if (_buffer.isNotEmpty) utf8.decode(_buffer, allowMalformed: true),
    ].join('\n');
    _reply = null;
    _buffer.clear();
    reply?.completeError(MiWearEngineeringException(code, code, output));
  }

  void cancel() {
    _cancelled = true;
    _cancelBinary?.call();
    _fail('cancelled');
  }

  void _check() {
    if (_disposed || _cancelled || entity.isDisposed) {
      throw const MiWearEngineeringException('cancelled', 'cancelled');
    }
  }

  Future<T> _exclusive<T>(Future<T> Function() action) async {
    if (_busy) {
      throw const MiWearEngineeringException(
        'engineering_busy',
        'engineering_busy',
      );
    }
    _check();
    _busy = true;
    try {
      return await action();
    } finally {
      _busy = false;
    }
  }

  Future<String> _exchange(
    Uint8List data,
    String expected, {
    Duration? timeout = const Duration(seconds: 10),
  }) async {
    _check();
    _buffer.clear();
    _expected = expected;
    final reply = _reply = Completer<String>();
    // Attach timeout handling before the write, which can disconnect inline.
    final response = timeout == null
        ? reply.future
        : reply.future.timeout(
            timeout,
            onTimeout: () => throw MiWearEngineeringException(
              'engineering_timeout',
              'engineering_timeout',
              [
                ..._lines,
                utf8.decode(_buffer, allowMalformed: true),
              ].join('\n'),
            ),
          );
    unawaited(response.then<void>((_) {}, onError: (Object _) {}));
    try {
      if (expected != 'upload' && data.length > writeLength && ble) {
        throw const MiWearEngineeringException(
          'engineering_mtu',
          'engineering_mtu',
        );
      }
      final window = ble && expected == 'upload' ? bleWriteWindow : 1;
      final writes = <Future<void>>[];
      for (var offset = 0; offset < data.length; offset += writeLength) {
        _check();
        final end = (offset + writeLength).clamp(0, data.length);
        final part = Uint8List.sublistView(data, offset, end);
        final transport = entity.transport;
        final Future<void> send;
        if (ble && expected == 'upload' && transport is WriteModeTransport) {
          send = (transport as WriteModeTransport).sendWithResponse(
            part,
            withResponse: false,
          );
        } else {
          send = transport.send(part);
        }
        final write = send.timeout(
          const Duration(seconds: 10),
          onTimeout: () {
            throw const MiWearEngineeringException(
              'engineering_timeout',
              'engineering_timeout',
            );
          },
        );
        writes.add(write);
        if (writes.length >= window) {
          await Future.wait(writes);
          writes.clear();
        }
      }
      if (writes.isNotEmpty) await Future.wait(writes);
      return await response;
    } finally {
      if (identical(_reply, reply)) _reply = null;
      if (!reply.isCompleted) reply.complete('');
      _buffer.clear();
    }
  }

  Future<String> _at(
    String command,
    String expected, {
    Duration? timeout = const Duration(seconds: 10),
  }) {
    _sensitive = RegExp(r'^AT\^KEY(?:[?=]|$)').hasMatch(command);
    if (!_sensitive) onLog?.call(command);
    return _exchange(
      Uint8List.fromList(utf8.encode('00$command')),
      expected,
      timeout: timeout,
    );
  }

  Future<void> sendOnly(String command) => _exclusive(() async {
    _check();
    final data = Uint8List.fromList(utf8.encode('00$command'));
    if (ble && data.length > writeLength) {
      throw const MiWearEngineeringException(
        'engineering_mtu',
        'engineering_mtu',
      );
    }
    await entity.transport.send(data).timeout(const Duration(seconds: 10));
  });

  Future<String> at(String command, String expected) =>
      _exclusive(() => _at(command, expected));

  Future<List<String>> atLines(
    String command,
    String expected, {
    Duration? timeout = const Duration(seconds: 10),
  }) => _exclusive(() => _atLines(command, expected, timeout: timeout));

  Future<List<String>> _atLines(
    String command,
    String expected, {
    Duration? timeout = const Duration(seconds: 10),
  }) async {
    _collectLines = true;
    _lines.clear();
    try {
      final reply = await _at(command, expected, timeout: timeout);
      return reply.split('\n').where((line) => line.isNotEmpty).toList();
    } finally {
      _collectLines = false;
      _lines.clear();
    }
  }

  Future<List<EngineeringFileEntry>> listDirectory(String path) async {
    final lines = await atLines('AT^LS=$path', '^LS=OK');
    if (lines.lastOrNull != '^LS=OK') {
      throw MiWearEngineeringException(
        'engineering_response',
        'engineering_response',
        lines.join('\n'),
      );
    }
    return [
      for (final line in lines.take(lines.length - 1))
        if (line.startsWith('F /') || line.startsWith('/'))
          EngineeringFileEntry(
            path: line.startsWith('F ') ? line.substring(2) : line,
            file: line.startsWith('F '),
          ),
    ];
  }

  Future<void> downloadFile(
    String path,
    void Function(Uint8List) write,
    void Function(int, int) progress,
  ) => _exclusive(() async {
    _check();
    final download = _EngineeringFileDownload(
      ble: ble,
      writeLength: writeLength,
      transport: entity.transport,
      write: write,
      progress: progress,
    );
    _binaryReceiver = download.onData;
    _cancelBinary = download.cancel;
    try {
      await download.run(path);
    } finally {
      _binaryReceiver = null;
      _cancelBinary = null;
    }
  });

  Future<String> readPsn() => _exclusive(() async {
    final response = await _at('AT^PSN?', 'PSN=');
    const prefix = 'PSN=OK,';
    if (!response.startsWith(prefix)) {
      throw const MiWearEngineeringException(
        'engineering_response',
        'engineering_response',
      );
    }
    return response.substring(prefix.length);
  });

  Future<String> writePsn(String value) => _exclusive(() async {
    _validatePsn(value);
    final response = await _at('AT^PSN=$value', 'PSN=');
    if (!response.startsWith('PSN=OK')) {
      throw const MiWearEngineeringException(
        'engineering_response',
        'engineering_response',
      );
    }
    final readback = await _at('AT^PSN?', 'PSN=');
    const prefix = 'PSN=OK,';
    if (!readback.startsWith(prefix)) {
      throw const MiWearEngineeringException(
        'engineering_response',
        'engineering_response',
      );
    }
    final actual = readback.substring(prefix.length);
    if (actual != value) {
      throw const MiWearEngineeringException(
        'engineering_response',
        'engineering_response',
      );
    }
    return actual;
  });

  static void _validatePsn(String value) {
    if (value.isEmpty || value.length > maxPsnLength) {
      throw const MiWearEngineeringException(
        'engineering_psn',
        'engineering_psn',
      );
    }
    if (value.codeUnits.any((code) => code < 0x20 || code > 0x7e)) {
      throw const MiWearEngineeringException(
        'engineering_psn',
        'engineering_psn',
      );
    }
  }

  Future<void> uploadFirmware(
    Uint8List bytes,
    void Function(double) progress,
  ) => uploadFile(
    '/data/ota/b283_ota.bin',
    Stream.value(bytes),
    bytes.length,
    (sent, total) => progress(total == 0 ? 1 : sent / total),
    label: 'OTA',
  );

  Future<void> uploadFile(
    String path,
    Stream<List<int>> source,
    int length,
    void Function(int, int) progress, {
    String label = 'FILE',
  }) => _exclusive(() async {
    Future<void> control(String message, String expected) async {
      onLog?.call(message);
      final reply = await _exchange(
        Uint8List.fromList(ascii.encode(message)),
        'upload',
      );
      if (reply != expected) {
        throw const MiWearEngineeringException(
          'engineering_response',
          'engineering_response',
        );
      }
    }

    // Metadata must reach the firmware's read-based parser in one write.
    final metadata = '33$label,$path,$length';
    if (ble && utf8.encode(metadata).length > writeLength) {
      throw const MiWearEngineeringException(
        'engineering_mtu',
        'engineering_mtu',
      );
    }
    await control('300', '300');
    await control(metadata, '330');
    final blockSize = ble ? 4480 : 9900;
    var sent = 0;
    final pending = <int>[];
    Future<void> block(List<int> data) async {
      final bytes = Uint8List(data.length + 4)..setAll(0, data);
      ByteData.sublistView(bytes)
          .setUint32(data.length, getCrc32(data), Endian.little);
      for (var retry = 0; ; retry++) {
        final reply = await _exchange(bytes, 'upload');
        if (reply == '310') break;
        if (reply != '311' || retry >= 29) {
          throw const MiWearEngineeringException(
            'engineering_response',
            'engineering_response',
          );
        }
      }
      sent += data.length;
      progress(sent, length);
    }

    await for (final chunk in source) {
      _check();
      pending.addAll(chunk);
      while (pending.length >= blockSize) {
        await block(pending.sublist(0, blockSize));
        pending.removeRange(0, blockSize);
      }
    }
    if (pending.isNotEmpty || length == 0) await block(pending);
    if (sent != length) {
      throw const MiWearEngineeringException(
        'engineering_response',
        'engineering_response',
      );
    }
    await control('32', '320');
  });

  @override
  Future<void> dispose() async {
    _disposed = true;
    cancel();
  }
}

class MiWearEngineeringException implements CodedError {
  const MiWearEngineeringException(this.code, this.message, [this.details]);
  @override
  final String code;
  @override
  final String message;
  @override
  final Object? details;
  @override
  String toString() => message;
}

class EngineeringFileEntry {
  const EngineeringFileEntry({required this.path, required this.file});
  final String path;
  final bool file;
  String get name =>
      path.split('/').where((part) => part.isNotEmpty).lastOrNull ?? path;
  Map<String, Object?> toJson() => {
    'path': path,
    'name': name,
    'type': file ? 'file' : 'unknown',
  };
}

class EngineeringCommandReply {
  const EngineeringCommandReply(this.text);
  final String text;

  String? get value {
    for (final line in text.split('\n')) {
      final match = RegExp(r'^\^?[A-Z0-9_]+\s*=\s*OK,(.*)$').firstMatch(line);
      if (match != null) return match.group(1);
    }
    return null;
  }

  Map<String, Object?> toJson() => {'reply': text, 'value': value};
}

bool engineeringResponseIsError(String line) =>
    RegExp(
      r'^(?:\^?[A-Z0-9_]+\s*=\s*)?(?:ERROR|ERR|FAIL)(?:[, :]|$)',
      caseSensitive: false,
    ).hasMatch(line) ||
    line.toLowerCase().contains('unknown cmd') ||
    line.startsWith('parameter ERROR');
