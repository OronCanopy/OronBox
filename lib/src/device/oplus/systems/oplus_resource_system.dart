import 'dart:async';
import 'dart:typed_data';

import 'package:oronbox/src/core/logging/logging_service.dart';
import 'package:oronbox/src/core/models/bt_models.dart';
import 'package:oronbox/src/device/core/entity.dart';
import 'package:oronbox/src/device/core/event_bus.dart';
import 'package:oronbox/src/device/core/system.dart';
import 'package:protobuf/protobuf.dart' show InvalidProtocolBufferException;
import 'package:uuid/uuid.dart';

import '../oplus_credentials.dart';
import '../oplus_device_factory.dart';
import '../oplus_session_transport.dart';
import '../protocol/generated/accessory.pb.dart' as pb;
import '../protocol/generated/device_management.pb.dart' as dm;
import '../protocol/oplus_package.dart';
import '../protocol/oplus_ota.dart';
import '../protocol/glyphix_mas.dart';
import '../protocol/oaf_file_transfer.dart';
import 'oplus_network_system.dart';

class OPlusResourceSystem extends System {
  OPlusResourceSystem(this.active);
  final Future<OPlusSession> Function() active;
  bool _installing = false, _manageable = false;
  bool get _busy => _installing || _removing != null;
  final _systemApps = <String, String>{};
  Map<String, GlyphixApp> _glyphixApps = {};
  static const _systemCapacity = 100;
  final _registered = <String>{};
  int _revision = 0;
  String? _removing;
  OafFileSender? _sender;
  OPlusOtaTransfer? _ota;
  StreamSubscription<void>? _changes;
  int _transferGeneration = 0;
  @override
  void attach(DeviceEntity entity) {
    super.attach(entity);
    final transport = entity.transport as OPlusSessionTransport;
    _changes = transport.messages
        .where((m) => m.service == 267 && m.command == 6)
        .listen((m) {
          try {
            final message = pb.AppMessage.fromBuffer(m.payload);
            final change = message.body.change;
            if (message.header.command != 6 ||
                message.header.ack ||
                change.type < 1 ||
                change.type > 3 ||
                change.app.packageName.isEmpty ||
                entity.isDisposed) {
              return;
            }
            final id = change.app.packageName;
            if (_removing == id && change.type == 2) return;
            if (change.type == 2) {
              _revision++;
              _glyphixApps.remove(id);
              _systemApps.remove(id);
              _registered.remove(id);
            } else {
              _systemApps[id] = change.app.version;
              _registered.add(id);
            }
            if (!_busy) unawaited(_refreshChangedApps());
          } on InvalidProtocolBufferException {
            return;
          }
        });
  }

  Future<void> _refreshChangedApps() async {
    try {
      final updated = await apps();
      if (!entity.isDisposed && !_busy) {
        entity.emit(AppListUpdated(deviceId: entity.id, apps: updated));
      }
    } catch (error) {
      getLogger('OPlusResourceSystem')
          .fine('Application refresh failed: ${error.runtimeType}');
    }
  }

  Future<void> cancelTransfers() async {
    _revision++;
    _transferGeneration++;
    _installing = false;
    _removing = null;
    _ota?.cancel();
    _ota = null;
    final sender = _sender;
    _sender = null;
    await sender?.cancel();
  }

  @override
  Future<void> dispose() async {
    await _changes?.cancel();
    await cancelTransfers();
  }

  Future<void> uninstallApp(
    String name, {
    void Function()? onWatchSelectionRequired,
  }) async {
    if (_busy) throw StateError('OPlus transfer busy');
    if (!_known(name)) throw UnsupportedError('unknown application');
    _revision++;
    _removing = name;
    try {
      const unconfirmed = OPlusConnectionException(
        'oplus_uninstall_unconfirmed',
      );
      final session = await active();
      final mas = _mas(session);
      final system = await _systemList(session);
      final direct = !system.containsKey(name);
      if (direct) {
        // A full system list can hide a registered app.
        if (mas == null || system.length >= _systemCapacity) throw unconfirmed;
        final inventory = await mas.appInventory(fresh: true);
        if (!inventory.containsKey(name) || _registered.contains(name)) {
          throw unconfirmed;
        }
        await mas.uninstallBundle(name);
      } else {
        _registered.add(name);
        await _requestSystemRemoval(session, name, onWatchSelectionRequired);
      }
      final current = await active();
      final currentMas = _mas(current);
      if (direct && !identical(mas, currentMas)) throw unconfirmed;
      final remaining = await _systemList(current);
      if (remaining.containsKey(name) || remaining.length >= _systemCapacity) {
        throw unconfirmed;
      }
      if (currentMas == null &&
          (mas != null || _manageable || current.supportsService(102))) {
        throw unconfirmed;
      }
      final glyphix = await currentMas?.appInventory(fresh: true);
      if (glyphix?.containsKey(name) == true ||
          direct && _registered.contains(name)) {
        throw unconfirmed;
      }
      await currentMas?.updatePlugin(name, null, null);
      if (direct) await mas!.removeDesktopIcon(name);
      _revision++;
      _registered.remove(name);
      _updateInventory(remaining, glyphix);
      if (_changes != null && !entity.isDisposed) {
        entity.emit(AppListUpdated(deviceId: entity.id, apps: _visibleApps()));
      }
    } finally {
      _removing = null;
    }
  }

  Future<void> _requestSystemRemoval(
    OPlusSession session,
    String name,
    void Function()? onWatchSelectionRequired,
  ) async {
    // The system picker owns selection and confirmation. DM141 only opens it.
    final messages = _changes == null
        ? session.messages
        : (entity.transport as OPlusSessionTransport).messages;
    final events = messages.where(
      (m) =>
          m.service == 1 && m.command == 141 ||
          m.service == 267 && m.command == 6,
    );
    try {
      await _reply(
        events.where((m) {
          if (m.service == 1) {
            final reply = dm.PullAppResponse.fromBuffer(m.payload);
            if (reply.result != 0) {
              throw const OPlusConnectionException('oplus_app_manager_failed');
            }
            onWatchSelectionRequired?.call();
            onWatchSelectionRequired = null;
            return false;
          }
          final event = pb.AppMessage.fromBuffer(m.payload);
          final change = event.body.change;
          return event.header.command == 6 &&
              !event.header.ack &&
              change.type == 2 &&
              change.app.packageName == name;
        }),
        () => session.sendMessage((
          service: 1,
          command: 141,
          payload: dm.PullAppRequest(
            appName: 'ota',
            winName: 'ota_app_list',
          ).writeToBuffer(),
        )),
        timeout: const Duration(seconds: 90),
      );
    } on TimeoutException {
      // A lost notification is recoverable only from a fresh complete inventory.
    }
  }

  GlyphixMas? _mas(OPlusSession session) => _changes == null
      ? null
      : entity.system<OPlusNetworkSystem>()?.glyphix(session);

  bool _known(String id) =>
      _manageable ? _glyphixApps.containsKey(id) : _systemApps.containsKey(id);

  Future<void> launchApp(String name) async {
    if (!_known(name)) throw UnsupportedError('unknown application');
    final mas = _mas(await active());
    if (mas == null) throw UnsupportedError('unsupported');
    await mas.launch(name);
  }

  AppInfo _appInfo(String id) {
    final app = _glyphixApps[id];
    return AppInfo(
      canRemove: _manageable,
      packageName: id,
      appName: app?.name ?? id,
      versionCode:
          int.tryParse(app?.version ?? '') ??
          int.tryParse(_systemApps[id] ?? '') ??
          0,
    );
  }

  static Future<T> _reply<T>(
    Stream<T> events,
    Future<void> Function() send, {
    Duration timeout = const Duration(seconds: 15),
  }) async {
    final iterator = StreamIterator(events);
    try {
      final result = await Future.wait([
        iterator.moveNext(),
        Future.sync(send).then((_) => true),
      ], eagerError: true).timeout(timeout);
      if (!result.first) throw StateError('OAF service closed');
      return iterator.current;
    } finally {
      await iterator.cancel();
    }
  }

  static Stream<pb.AppMessage> _apps(OPlusSession session, int command) =>
      session.messages
          .where((m) => m.service == 267 && m.command == command)
          .map((m) => pb.AppMessage.fromBuffer(m.payload))
          .where((m) => m.header.command == command);

  static Future<pb.AppBody> _appRequest(
    OPlusSession session,
    int command, [
    pb.AppBody? body,
  ]) async {
    final header = pb.AppHeader(
      anchor: const Uuid().v4().replaceAll("-", ""),
      command: command,
      version: 1,
    );
    final pages = <pb.App>[];
    final names = <String>{};
    int? total;
    final response = await _reply(
      _apps(session, command).where((m) {
        if (m.header.anchor != header.anchor) return false;
        if (command != 3) return true;
        final page = m.body.list;
        total ??= page.total;
        if (!m.body.hasList() ||
            total != page.total ||
            page.count != page.items.length ||
            page.items.any(
              (app) => app.packageName.isEmpty || !names.add(app.packageName),
            ) ||
            pages.length + page.count > page.total ||
            (page.count == 0 && page.total != 0)) {
          throw const FormatException('Invalid OPlus application page');
        }
        pages.addAll(page.items);
        return pages.length == page.total;
      }),
      () => session.sendMessage((
        service: 267,
        command: command,
        payload: pb.AppMessage(header: header, body: body).writeToBuffer(),
      )),
    );
    if (command == 3) {
      return pb.AppBody(
        list: pb.Apps(total: total, items: pages),
      );
    }
    return response.body;
  }

  Future<Map<String, String>> _systemList(OPlusSession session) async {
    final body = await _appRequest(session, 3);
    return {for (final app in body.list.items) app.packageName: app.version};
  }

  void _updateInventory(
    Map<String, String>? system,
    Map<String, GlyphixApp>? glyphix,
  ) {
    if (system != null) {
      _systemApps
        ..clear()
        ..addAll(system);
      _registered.addAll(system.keys);
    }
    if (glyphix != null) _glyphixApps = glyphix;
    if (system != null && system.length < _systemCapacity && glyphix != null) {
      _registered.removeWhere(
        (id) => !system.containsKey(id) && !glyphix.containsKey(id),
      );
    }
  }

  // 267/3 also contains native launcher entries. MAS owns the quick-app list.
  List<AppInfo> _visibleApps() =>
      (_manageable ? _glyphixApps.keys : _systemApps.keys)
          .map(_appInfo)
          .toList();

  void _installed(String package, Map<String, String>? system) {
    entity.emit(
      InstalledAppChanged(
        deviceId: entity.id,
        app: _appInfo(package),
        removed: false,
        restartRequired:
            system != null &&
            system.length < _systemCapacity &&
            !system.containsKey(package),
      ),
    );
  }

  Future<List<AppInfo>> apps({
    bool background = false,
    String? installedPackage,
  }) async {
    if (_busy) return _visibleApps();
    final revision = ++_revision;
    final session = await active();
    final mas = _mas(session);
    Map<String, String>? system;
    Map<String, GlyphixApp>? glyphix;
    // Keep the last snapshot of a failed source. Deletion always reads both afresh.
    try {
      system = await _systemList(session);
    } catch (_) {
      if (mas == null) rethrow;
    }
    if (revision != _revision) return _visibleApps();
    _manageable = session.supportsService(102);
    if (background && mas != null) {
      _updateInventory(system, null);
      unawaited(_completeInventory(session, mas, revision));
      return _visibleApps();
    }
    if (mas != null) {
      try {
        glyphix = await mas.appInventory();
      } catch (_) {
        if (system == null) rethrow;
      }
    }
    if (revision == _revision) {
      _updateInventory(system, glyphix);
      if (installedPackage != null &&
          glyphix?.containsKey(installedPackage) == true) {
        _installed(installedPackage, system);
      }
    }
    return _visibleApps();
  }

  Future<void> _completeInventory(
    OPlusSession session,
    GlyphixMas mas,
    int revision,
  ) async {
    try {
      final apps = await mas.appInventory();
      if (entity.isDisposed || revision != _revision || _mas(session) != mas) {
        return;
      }
      _updateInventory(null, apps);
      entity.emit(AppListUpdated(deviceId: entity.id, apps: _visibleApps()));
    } catch (error) {
      getLogger('OPlusResourceSystem')
          .fine('MAS inventory unavailable: ${error.runtimeType}');
    }
  }

  static Stream<pb.FaceMessage> _faces(OPlusSession session, int command) =>
      session.messages
          .where((m) => m.service == 13 && m.command == command)
          .map((m) => pb.FaceMessage.fromBuffer(m.payload))
          .where((m) => m.header.command == command);

  static Future<void> _sendFace(
    OPlusSession session,
    pb.Header header, [
    pb.FaceBody? body,
  ]) => session.sendMessage((
    service: 13,
    command: header.command,
    payload: pb.FaceMessage(header: header, body: body).writeToBuffer(),
  ));

  static Future<void> _ack(OPlusSession session, pb.FaceMessage message) =>
      _sendFace(
        session,
        pb.Header(
          anchor: message.header.anchor,
          command: message.header.command,
          version: 1,
          ack: true,
        ),
      );

  static Future<pb.FaceBody> _faceRequest(
    OPlusSession session,
    int command,
    int reply,
    pb.FaceBody body,
  ) async {
    final header = pb.Header(
      anchor: const Uuid().v4().substring(0, 8),
      command: command,
      version: 1,
    );
    final message = await _reply(
      session.messages
          .where(
            (m) =>
                m.service == 13 && (m.command == command || m.command == reply),
          )
          .map((m) => pb.FaceMessage.fromBuffer(m.payload))
          .where((m) {
            final h = m.header;
            return h.anchor == header.anchor &&
                (h.command == reply && h.ack == (command == reply) ||
                    h.command == command && h.ack && h.error != 0);
          }),
      () => _sendFace(session, header, body),
    );
    if (!message.header.ack) await _ack(session, message);
    if (message.header.error != 0) {
      throw StateError('OPlus watchface error ${message.header.error}');
    }
    return message.body;
  }

  Future<List<WatchfaceInfo>> faces() async {
    final result = await _faceRequest(
      await active(),
      2,
      3,
      pb.FaceBody(sync: pb.SyncMode(force: true)),
    );
    if (!result.hasList()) {
      throw const FormatException('Missing OPlus watchface list');
    }
    return [
      for (final face in result.list.items)
        if (!face.hidden && face.id.isNotEmpty)
          WatchfaceInfo(
            id: face.id,
            name: [
              face.name,
              face.englishName,
              face.packageName,
              face.id,
            ].firstWhere((v) => v.isNotEmpty),
            versionCode: int.tryParse(face.version) ?? 0,
            isCurrent: face.current || face.id == result.list.current,
            canRemove: !face.current && face.id != result.list.current,
          ),
    ];
  }

  Future<void> changeFace(String id, {bool delete = false}) async {
    if (id.isEmpty) throw ArgumentError('Missing watchface ID');
    await _faceRequest(
      await active(),
      4,
      4,
      pb.FaceBody(
        action: pb.FaceAction(
          type: delete ? 2 : 0,
          items: [pb.Face(id: id, current: !delete)],
        ),
      ),
    );
  }

  Future<List<AppInfo>?> installApp(
    String package,
    Uint8List bytes,
    void Function(double)? progress,
  ) async {
    if (_busy) throw StateError('OPlus transfer busy');
    final bundle = parseOPlusBundle(bytes);
    final payload = bundle?.package ?? bytes;
    final parsed = bundle == null ? parseOPlusPackage(payload) : null;
    if (parsed?.facePackage != null || (bundle?.id ?? parsed?.id) != package) {
      throw const FormatException('Invalid OPlus application');
    }
    _revision++;
    _installing = true;
    final generation = ++_transferGeneration;
    try {
      final session = await active();
      _checkTransfer(generation);
      if (bundle != null && bundle.version != null) {
        final mas = _mas(session);
        if (mas == null) throw UnsupportedError('MAS installation unavailable');
        void checkActive() {
          if (generation != _transferGeneration ||
              entity.isDisposed ||
              _mas(session) != mas) {
            throw StateError('OPlus transfer cancelled');
          }
        }

        final installed = await mas.installBundle(bundle, progress);
        checkActive();
        final revision = ++_revision;
        Map<String, String>? system;
        if (session.supportsService(267)) {
          try {
            system = await _systemList(session);
          } catch (_) {
            // A missing system snapshot does not invalidate a verified MAS install.
          }
        }
        checkActive();
        if (revision != _revision) return null;
        _updateInventory(system, installed);
        _manageable = true;
        _installed(package, system);
        return _visibleApps();
      }
      final result = await _appRequest(
        session,
        10,
        pb.AppBody(check_16: pb.AppCheck(size: bytes.length)),
      );
      if (!result.hasChecked() || result.checked.code != 0) {
        throw StateError('OPlus application check failed');
      }
      _checkTransfer(generation);
      final sender = await session.fileSender(272);
      _checkTransfer(generation);
      _sender = sender;
      final icon = bundle?.icon;
      Future<void> sendIcon() => sender.send(
        name: 'icon_$package',
        uri: 'appstore_uri_icon',
        bytes: icon!,
      );
      final parallel = icon != null && sender.channels >= 3;
      if (icon != null && !parallel) await sendIcon();
      final status = await _reply(
        _apps(session, 5)
            .map((m) => m.body.status)
            .where(
              (s) =>
                  s.app.packageName == package &&
                  (s.state == 31 || s.state == 32),
            ),
        () async {
          await Future.wait([
            sender.send(
              name: 'pkg_$package',
              uri: 'appstore_uri_package',
              bytes: payload,
              onProgress: progress,
            ),
            if (parallel) sendIcon(),
          ], eagerError: true);
        },
        timeout: const Duration(minutes: 20),
      );
      if (status.state != 32) {
        throw StateError(
          'OPlus application installation failed (reason ${status.reason})',
        );
      }
      return null;
    } finally {
      await _endTransfer(generation);
    }
  }

  Future<void> installFirmware(
    Uint8List bytes,
    String current,
    void Function(double)? progress,
  ) async {
    if (_busy) throw StateError('OPlus transfer busy');
    _installing = true;
    final generation = ++_transferGeneration;
    try {
      final session = await active();
      _checkTransfer(generation);
      if (!session.supportsService(27)) {
        throw UnsupportedError('OPlus wear:ota unavailable');
      }
      final transfer = _ota = OPlusOtaTransfer(session);
      await transfer.install(bytes, current, progress);
    } finally {
      if (generation == _transferGeneration) {
        _ota = null;
        _installing = false;
      }
    }
  }

  void _checkTransfer(int generation) {
    if (generation != _transferGeneration) {
      throw StateError('OPlus transfer cancelled');
    }
  }

  Future<void> _endTransfer(int generation) async {
    if (generation != _transferGeneration) return;
    final sender = _sender;
    _sender = null;
    try {
      await sender?.cancel();
    } finally {
      if (generation == _transferGeneration) _installing = false;
    }
  }

  Future<String> installFace(
    String id,
    Uint8List bytes,
    void Function(double)? progress,
  ) async {
    if (_busy) throw StateError('OPlus transfer busy');
    final parsed = parseOPlusPackage(bytes);
    final package = parsed?.facePackage;
    if (package == null || parsed == null || id.isNotEmpty && parsed.id != id) {
      throw const FormatException('Invalid OPlus watchface');
    }
    id = parsed.id;
    _installing = true;
    final generation = ++_transferGeneration;
    try {
      final session = await active();
      _checkTransfer(generation);
      final check = await _faceRequest(
        session,
        15,
        16,
        pb.FaceBody(
          check_7: pb.FaceCheck(id: id, size: bytes.length),
        ),
      );
      if (check.checked.id != id || check.checked.status != 1) {
        throw StateError(
          'OPlus watchface check failed (${check.checked.status})',
        );
      }
      _checkTransfer(generation);
      final sender = await session.fileSender(112);
      _checkTransfer(generation);
      _sender = sender;
      final done = await _reply(
        _faces(session, 17)
            .where((m) => !m.header.ack && m.body.installed.id == id)
            .asyncMap((m) async {
              await _ack(session, m);
              if (m.header.error != 0) {
                throw StateError('OPlus watchface error ${m.header.error}');
              }
              return m.body.installed.status;
            })
            .where((code) => code != 1 && code != 2),
        () => sender.send(
          name: '$package.bin',
          uri: 'WF://wf/add',
          bytes: bytes,
          onProgress: (value) {
            if (value < 1 && generation == _transferGeneration) {
              progress?.call(value);
            }
          },
        ),
        timeout: const Duration(minutes: 20),
      );
      _checkTransfer(generation);
      if (done != 3) {
        throw StateError('OPlus watchface installation failed ($done)');
      }
      await _faceRequest(
        session,
        4,
        4,
        pb.FaceBody(
          action: pb.FaceAction(
            type: 1,
            items: [pb.Face(id: id, current: true)],
          ),
        ),
      );
      _checkTransfer(generation);
      progress?.call(1);
      return id;
    } finally {
      await _endTransfer(generation);
    }
  }

  @override
  void onData(Uint8List data) {}
}
