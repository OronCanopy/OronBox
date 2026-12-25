import 'dart:async';
import 'dart:convert';
import 'dart:io' as io;
import 'dart:math';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:protobuf/protobuf.dart';

import '../oplus_device_factory.dart';
import 'generated/ota.pb.dart';

class OPlusFirmware {
  OPlusFirmware._(
    this.bytes,
    this.version,
    this.base,
    this.model,
    this.hardware,
  );
  final Uint8List bytes;
  final String version, base, model, hardware;

  static bool matches(List<int> bytes) =>
      bytes.length >= 8 && String.fromCharCodes(bytes, 0, 8) == 'OPW-PK0\x00';

  static final _version = RegExp(r'^([^_]+)_(\d+)\.[^.]+\.[^_]+_\d+_\d+$');

  static OPlusFirmware parse(Uint8List bytes) {
    if (!matches(bytes) ||
        bytes.length <= 512 ||
        ByteData.sublistView(bytes).getUint32(216, Endian.little) !=
            bytes.length - 512) {
      throw const FormatException('Invalid OPlus OTA size or header');
    }
    String field(int start) =>
        ascii.decode(bytes.sublist(start, start + 64)).split('\x00').first;
    final version = field(72);
    final match = _version.firstMatch(version);
    if (match == null) throw const FormatException('Invalid OPlus OTA version');
    return OPlusFirmware._(
      bytes,
      version,
      field(136).replaceFirst(RegExp(r'\.bin$'), ''),
      match[1]!,
      match[2]!,
    );
  }

  static ({ArchiveFile file, String version, String base})? archiveInfo(
    Archive archive,
  ) {
    final metadata = archive.findFile('META-INF/com/android/metadata');
    if (metadata == null || metadata.size > 65536) return null;
    final fields = {
      for (final line in const LineSplitter().convert(
        utf8.decode(metadata.content),
      ))
        if (line.contains('='))
          line.split('=').first: line.substring(line.indexOf('=') + 1),
    };
    if (!_version.hasMatch(fields['ota_version'] ?? '') ||
        !fields.containsKey('patch_type')) {
      return null;
    }
    final file = archive
        .where(
          (f) => f.isFile && !f.name.contains('/') && f.name.endsWith('.bin'),
        )
        .single;
    if (file.size <= 512 || file.size > 0xffffffff) {
      throw const FormatException('Invalid OTA file size');
    }
    final base = fields['from_version'] ?? '';
    if (fields['patch_type'] != (base.isEmpty ? '1' : '0')) {
      throw const FormatException('Invalid OPlus OTA patch type');
    }
    return (file: file, version: fields['ota_version']!, base: base);
  }

  static Future<OPlusFirmware> unpack(
    Uint8List bytes,
    void Function() check,
  ) async {
    if (matches(bytes)) return parse(bytes);
    final info = archiveInfo(
      ZipDecoder().decodeBytes(bytes, throwOnError: true),
    );
    if (info == null) throw const FormatException('Invalid OPlus OTA archive');
    final file = info.file;
    final raw = file.rawContent;
    final Uint8List bin;
    if (!kIsWeb &&
        raw is ZipFile &&
        file.compression == CompressionType.deflate) {
      // Inflate into one buffer. The archive and the BIN are both over 500 MiB.
      final compressed = raw.getRawContent();
      Stream<List<int>> chunks() async* {
        for (var i = 0; i < compressed.length; i += 1048576) {
          check();
          yield Uint8List.sublistView(
            compressed,
            i,
            min(i + 1048576, compressed.length),
          );
          await Future<void>.delayed(Duration.zero);
        }
      }

      bin = Uint8List(file.size);
      var offset = 0;
      await for (final part in chunks().transform(io.ZLibDecoder(raw: true))) {
        bin.setRange(offset, offset + part.length, part);
        offset += part.length;
      }
      if (offset != bin.length) {
        throw const FormatException('Truncated OPlus firmware');
      }
    } else {
      bin = file.content;
    }
    check();
    final image = parse(bin);
    image._zipCrc = file.crc32;
    if (image.version != info.version ||
        image.base != info.base ||
        image.bytes.length != info.file.size) {
      throw const FormatException('OPlus OTA metadata mismatch');
    }
    return image;
  }

  int? _zipCrc;

  Future<int> verify(String current, void Function() check) async {
    if (!current.startsWith('${model}_$hardware.') ||
        base.isNotEmpty && current != base) {
      throw const FormatException(
        'OPlus OTA hardware or base version mismatch',
      );
    }
    var crc = getCrc32(Uint8List.sublistView(bytes, 0, 512));
    Stream<Uint8List> payload() async* {
      for (var i = 512; i < bytes.length; i += 1048576) {
        await Future<void>.delayed(Duration.zero);
        check();
        final chunk = Uint8List.sublistView(
          bytes,
          i,
          min(i + 1048576, bytes.length),
        );
        crc = getCrc32(chunk, crc);
        yield chunk;
      }
    }

    final digest = await sha256.bind(payload()).first;
    if (digest.toString() !=
        ascii.decode(bytes.sublist(220, 284)).toLowerCase()) {
      throw const FormatException('OPlus OTA SHA-256 mismatch');
    }
    if (_zipCrc != null && crc != _zipCrc) {
      throw const FormatException('OPlus OTA ZIP CRC mismatch');
    }
    return crc;
  }
}

class OPlusOtaTransfer {
  OPlusOtaTransfer(this.session);
  final OPlusSessionTransport session;
  bool _cancelled = false;
  Completer<void>? _waiting;
  int _seed = 0, _timeout = 30000;

  void cancel() {
    if (_cancelled) return;
    _cancelled = true;
    _waiting?.complete();
  }

  void _check() {
    if (_cancelled || !session.isReady) {
      throw StateError('OPlus OTA disconnected or cancelled');
    }
  }

  Future<void> _send(int command, GeneratedMessage body) {
    _check();
    return session.sendMessage((
      service: 27,
      command: command,
      payload: body.writeToBuffer(),
    ));
  }

  Future<T> _ask<T>(
    int command,
    GeneratedMessage Function(int) request,
    T Function(List<int>) decode, {
    bool Function(T, int)? matches,
    int timeout = 0,
    int retries = 0,
  }) async {
    for (var attempt = 0; ; attempt++) {
      _check();
      final seed = command == 6 || command == 8 ? ++_seed : 0;
      final responses = StreamIterator(
        session.messages
            .where((m) => m.service == 27 && m.command == command + 1)
            .map((m) => decode(m.payload))
            .where((m) => matches?.call(m, seed) ?? true),
      );
      try {
        final cancelled = _waiting = Completer<void>();
        final wait = responses.moveNext();
        final result = await Future.any([
          Future.wait([
            wait,
            _send(command, request(seed)).then((_) => true),
          ], eagerError: true).then((r) => r.first),
          cancelled.future.then((_) => false),
        ]).timeout(Duration(milliseconds: timeout > 0 ? timeout : _timeout));
        if (!result) throw StateError('OPlus OTA closed at 27/$command');
        return responses.current;
      } on TimeoutException {
        if (attempt >= retries) {
          throw TimeoutException('OPlus OTA 27/${command + 1} timeout');
        }
      } finally {
        _waiting = null;
        await responses.cancel();
      }
    }
  }

  void _status(int command, int status, {bool ok = true}) {
    if (status != 0 || !ok) {
      throw StateError('OPlus OTA rejected at 27/$command (status $status)');
    }
  }

  Future<void> install(
    Uint8List bytes,
    String current,
    void Function(double)? progress,
  ) async {
    final image = await OPlusFirmware.unpack(bytes, _check);
    final crc = await image.verify(current, _check);
    final info = await _ask(
      1,
      (_) => RequestInfo(
        model: image.model,
        hwId: image.hardware,
        pkgVersion: image.version,
        cmdTimeout: _timeout,
        isAuto: false,
      ),
      ResponseInfo.fromBuffer,
    );
    _status(2, info.statusType, ok: info.permitted && info.protoVersion == 0);
    if (info.deviceCmdTimeout > 0) _timeout = info.deviceCmdTimeout;
    final file = info.fileInfos.where((f) => f.fd == 1).singleOrNull;
    if (file == null) {
      throw StateError('OPlus OTA file unavailable (fd 1)');
    }
    // The official client skips an ERROR_FILE entry and proceeds to A10.
    // It does not treat that entry as a transport failure.
    if (file.status != 2 &&
        (file.status != 0 || file.curVersion != image.version)) {
      final offset = file.status == 1 && file.updVersion == image.version
          ? file.updOffset
          : 0;
      if (offset > image.bytes.length ||
          info.frameBufferSize == 0 ||
          file.dataVerifyCnt == 0) {
        throw StateError('Invalid OPlus OTA transfer parameters');
      }
      final accepted = await _ask(
        3,
        (_) => Negotiate(
          fd: 1,
          updVersion: image.version,
          updOffset: offset,
          updTotalSize: image.bytes.length,
        ),
        Negotiated.fromBuffer,
        matches: (r, _) => r.fd == 1,
      );
      if (accepted.status == 0) {
        await _transfer(
          image.bytes,
          offset,
          info.frameBufferSize,
          file,
          progress,
        );
        final verified = await _ask(
          8,
          (seed) => VerifyFile(fd: 1, fileCrc: crc, verifySeed: seed),
          FileResult.fromBuffer,
          matches: (r, s) => r.fd == 1 && r.verifySeed == s,
          timeout: accepted.fileVerifyTimeout,
          retries: accepted.fileVerifyRetryCount,
        );
        if (!verified.status) {
          _status(9, verified.statusType);
        }
      } else if (accepted.statusType != 0) {
        _status(4, accepted.statusType);
      }
    }
    final finished = await _ask(
      10,
      (_) => Finish(pkgVersion: info.pkgVersion),
      Finished.fromBuffer,
    );
    _status(11, finished.statusType);
    progress?.call(1);
  }

  Future<void> _transfer(
    Uint8List bytes,
    int offset,
    int frame,
    FileInfo file,
    void Function(double)? progress,
  ) async {
    var high = offset, stalled = 0;
    while (offset < bytes.length) {
      var end = offset;
      for (var i = 0; i < file.dataVerifyCnt && end < bytes.length; i++) {
        final next = min(end + frame, bytes.length);
        await _send(
          5,
          FileData(
            fd: 1,
            fileOffset: end,
            fileData: Uint8List.sublistView(bytes, end, next),
          ),
        );
        end = next;
        if (file.dataUpdInterval > 0 &&
            end < bytes.length &&
            i + 1 < file.dataVerifyCnt) {
          await Future<void>.delayed(
            Duration(milliseconds: file.dataUpdInterval),
          );
        }
      }
      final crc = getCrc32(Uint8List.sublistView(bytes, offset, end));
      final result = await _ask(
        6,
        (seed) => VerifyData(
          fd: 1,
          verifyOffset: offset,
          verifySize: end - offset,
          verifyCrc: crc,
          verifySeed: seed,
        ),
        DataResult.fromBuffer,
        matches: (r, s) => r.fd == 1 && r.verifySeed == s,
        timeout: file.dataVerifyTimeout,
        retries: file.dataVerifyRetryCount,
      );
      if (!result.status) {
        _status(7, result.statusType);
      }
      final next = result.nextFileOffset;
      if (next > end || !result.status && next == bytes.length) {
        throw StateError('Invalid OPlus OTA verify offset');
      }
      if (next <= high) {
        if (next <= offset && ++stalled > 3) {
          throw StateError('OPlus OTA stalled at $next');
        }
        if (next == offset) {
          await Future<void>.delayed(const Duration(seconds: 5));
        }
      } else {
        high = next;
        stalled = 0;
        if (next < bytes.length) progress?.call(next / bytes.length);
      }
      offset = next;
    }
  }
}
