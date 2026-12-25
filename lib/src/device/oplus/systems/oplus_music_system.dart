import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:oronbox/src/device/core/system.dart';
import 'package:oronbox/src/features/devices/models/device_transfer_models.dart';

import '../oplus_session_transport.dart';
import '../protocol/generated/music.pb.dart' as pb;
import '../protocol/oaf_file_transfer.dart';
import 'oplus_request_system.dart';

class OPlusMusicSystem extends System {
  OPlusMusicSystem(this.active);
  final Future<OPlusSession> Function() active;
  OafFileSender? _sender;
  Future<void> _tail = Future.value();
  bool _closed = false;
  final _cancelRequests = <void Function()>{};

  Future<T> _exclusive<T>(Future<T> Function() run) {
    final task = _tail.then((_) {
      if (_closed) throw StateError('OPlus music session closed');
      return run();
    });
    _tail = task.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return task;
  }

  Future<int> _service(OPlusSession session) async {
    final sid = session.supportsService(208) ? 208 : 8;
    if (!session.supportsService(sid)) {
      throw UnsupportedError('OPlus music service unavailable');
    }
    await session.openService(sid);
    return sid;
  }

  Future<List<T>> _query<T>(
    OPlusSession session,
    int sid,
    int command,
    (int, int, List<T>) Function(Uint8List) decode, [
    Uint8List? payload,
    Future<void> Function()? send,
  ]) async {
    if (_closed) throw StateError('OPlus music session closed');
    final result = Completer<List<T>>();
    void cancel() {
      if (!result.isCompleted) {
        result.completeError(StateError('OPlus music request cancelled'));
      }
    }

    _cancelRequests.add(cancel);
    final pages = <int, List<T>>{};
    int? count;
    final subscription = session.messages.listen(
      (m) {
        if (result.isCompleted || m.service != sid || m.command != command) {
          return;
        }
        try {
          final (total, index, items) = decode(m.payload);
          if (total < 1 ||
              index < 1 ||
              index > total ||
              (count != null && count != total) ||
              pages.containsKey(index)) {
            throw const FormatException('Invalid OPlus music page sequence');
          }
          count = total;
          pages[index] = items;
          if (pages.length == total) {
            result.complete([for (var i = 1; i <= total; i++) ...pages[i]!]);
          }
        } catch (e, s) {
          result.completeError(e, s);
        }
      },
      onDone: () {
        if (!result.isCompleted) {
          result.completeError(StateError('OPlus music link closed'));
        }
      },
    );
    try {
      final values = await Future.wait<Object>([
        result.future,
        (send?.call() ??
                session.sendMessage((
                  service: sid,
                  command: command,
                  payload: payload ?? Uint8List(0),
                )))
            .then((_) => true),
      ]).timeout(const Duration(seconds: 30));
      return values.first as List<T>;
    } finally {
      _cancelRequests.remove(cancel);
      await subscription.cancel();
    }
  }

  Future<List<pb.MusicFileInfo>> _songs(OPlusSession session, int sid) =>
      _query(session, sid, 13, (bytes) {
        final p = pb.RspMusicFiles.fromBuffer(bytes);
        return (p.packTotal, p.dataIndex, p.musicFiles);
      });

  Future<DeviceMusicLibrary> load() => _exclusive(() async {
    final session = await active();
    final sid = await _service(session);
    final songs = await _songs(session, sid);
    return DeviceMusicLibrary(
      songs: songs
          .map(
            (s) => DeviceMusicSong(
              id: utf8.encode(s.musicName),
              name: s.musicTitle.isEmpty ? s.musicName : s.musicTitle,
              size: 0,
              duration: 0,
              artist: s.musicArtist,
              album: s.musicAlbum,
            ),
          )
          .toList(),
      playlists: const [],
      playlistLimit: 0,
      supportsPlaylists: false,
    );
  });

  Future<void> upload(
    Uint8List bytes, {
    required String title,
    required String artist,
    String? album,
    void Function(double)? onProgress,
  }) => _exclusive(() async {
    final session = await active();
    final sid = await _service(session);
    final previous = await _songs(session, sid);
    final readiness = await entity.system<OPlusRequestSystem>()!.exchange(
      sid,
      10,
      pb.MusicSyncHeapInfo(fileTotal: 1).writeToBuffer(),
    );
    final code = pb.MusicTransErrorCode.fromBuffer(readiness).errorCode;
    if (code != 100000) {
      throw StateError('OPlus music transfer rejected ($code)');
    }
    final sender = _sender = await session.fileSender(108);
    final name = '${md5.convert(bytes)}.mp3';
    try {
      await sender.send(
        name: name,
        uri: 'media',
        bytes: bytes,
        onProgress: onProgress,
      );
      final updated = [
        ...previous.where((s) => s.musicName != name),
        pb.MusicFileInfo(
          musicName: name,
          musicTitle: title,
          musicArtist: artist,
          musicAlbum: album ?? '',
        ),
      ];
      final total = (updated.length + 3) ~/ 4;
      for (var i = 0; i < total; i++) {
        await session.sendMessage((
          service: sid,
          command: 11,
          payload: pb.SyncMusicFiles(
            packTotal: total,
            dataIndex: i + 1,
            musicFiles: updated.skip(i * 4).take(4),
          ).writeToBuffer(),
        ));
      }
      final songs = await _songs(session, sid);
      if (!songs.any((s) => s.musicName == name)) {
        throw StateError('OPlus music registration not confirmed');
      }
    } finally {
      await sender.cancel();
      _sender = null;
    }
  });

  Future<void> remove(List<int> id) => _exclusive(() async {
    final session = await active();
    final sid = await _service(session);
    final name = utf8.decode(id);
    final songs = await _songs(session, sid);
    final song = songs.where((s) => s.musicName == name).firstOrNull;
    if (song == null) throw StateError('OPlus music file no longer exists');
    await session.sendMessage((
      service: sid,
      command: 12,
      payload: pb.DelMusicFiles(
        packTotal: 1,
        dataIndex: 1,
        musicFiles: [song],
      ).writeToBuffer(),
    ));
    if ((await _songs(session, sid)).any((s) => s.musicName == name)) {
      throw StateError('OPlus music removal not confirmed');
    }
  });

  Future<void> cancel() async => _sender?.cancel();
  @override
  void onData(Uint8List data) {}
  @override
  Future<void> dispose() async {
    _closed = true;
    for (final pending in _cancelRequests.toList()) {
      pending();
    }
    await cancel();
  }
}
