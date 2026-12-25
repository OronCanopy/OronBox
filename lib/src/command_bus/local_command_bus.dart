import 'package:oronbox/src/features/devices/utils/device_address.dart';
import 'package:oronbox/src/features/devices/health/health_store.dart';
import 'package:oronbox/src/device/core/device_kind.dart';
import 'package:oronbox/src/device/oplus/oplus_device_store.dart';
import 'package:oronbox/src/features/accounts/services/oplus_health_cloud_client.dart';
import 'package:oronbox/src/core/errors/coded_error.dart';
import 'package:oronbox/src/features/resources/application/creator/creator_copublication_client.dart';
import 'package:oronbox/src/features/resources/application/creator/astrobox_creator_client.dart';
import 'package:oronbox/src/core/network/dio_provider.dart';
import 'package:oronbox/src/device/xiaomi/systems/canopus_system.dart'
    show CanopusException;
import 'package:oronbox/src/device/xiaomi/engineering/miwear_engineering_system.dart';
import 'package:oronbox/src/core/providers/bluetooth_platform_provider.dart';
import 'package:oronbox/src/core/services/background_task_guard.dart';
import 'package:oronbox/src/features/devices/services/miwear_engineering_session.dart';

import 'package:oronbox/src/core/storage/managed_temporary_files.dart';

import 'dart:async';

import 'package:oronbox/src/core/wasm/wasm_compatibility.dart';

import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:oronbox/src/core/network/http_observability_interceptor.dart';

import 'package:oronbox/src/device/xiaomi/systems/install_system.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oronbox/src/command_bus/command_observability.dart';
import 'package:oronbox/src/commands/command_protocol.dart';
import 'package:oronbox/src/core/models/bt_models.dart';
import 'package:oronbox/src/core/logging/logging_service.dart';
import 'package:oronbox/src/core/logging/diagnostic_event.dart';
import 'package:oronbox/src/core/providers/app_settings_providers.dart';
import 'package:oronbox/src/core/services/shared_prefs_service.dart';
import 'package:oronbox/src/device/core/connect_type.dart';
import 'package:oronbox/src/device/core/event_bus.dart';
import 'package:oronbox/src/device/core/watchface_install_policy.dart';
import 'package:oronbox/src/device/xiaomi/systems/health_system.dart';
import 'package:oronbox/src/data/community/community_source.dart';
import 'package:oronbox/src/data/bandbbs/bandbbs_resource_provider.dart';
import 'package:oronbox/src/data/huami/huami_app_store_resource_provider.dart';
import 'package:oronbox/src/features/devices/controllers/device_manager.dart';
import 'package:oronbox/src/features/devices/models/xiaomi_device_features.dart';
import 'package:oronbox/src/features/devices/services/device_log_archive.dart';
import 'package:oronbox/src/features/devices/services/phone_finder.dart';
import 'package:oronbox/src/core/services/phone_location_sessions.dart';
import 'package:oronbox/src/features/devices/services/device_sync_preferences.dart';
import 'package:oronbox/src/features/devices/controllers/interconnect_event_codec.dart';
import 'package:oronbox/src/features/accounts/services/bandbbs_auth_service.dart';
import 'package:oronbox/src/features/accounts/services/huami_auth_service.dart';
import 'package:oronbox/src/features/accounts/services/mi_account_service.dart';
import 'package:oronbox/src/features/accounts/services/oplus_account_service.dart';
import 'package:oronbox/src/features/accounts/models/mi_account_models.dart';
import 'package:oronbox/src/features/resources/services/resource_install_service.dart';
import 'package:oronbox/src/features/debug/application/debug_environment.dart';
import 'package:oronbox/src/features/plugins/application/plugin_community_catalog.dart';
import 'package:oronbox/src/features/plugins/application/plugin_manager.dart';
import 'package:oronbox/src/features/plugins/application/plugin_repositories.dart';
import 'package:oronbox/src/features/resources/application/resource_catalog_providers.dart';
import 'package:oronbox/src/features/accounts/services/oronbox_api_client.dart';
import 'package:oronbox/src/features/resources/domain/community_resource.dart';
import 'package:oronbox/src/features/resources/domain/community_resource_codec.dart';
import 'package:oronbox/src/features/resources/domain/resource_catalog.dart';
import 'package:oronbox/src/host/application_host.dart';
import 'package:oronbox/src/host/tasks/task_queue.dart';
import 'package:oronbox/src/device/core/device_state.dart';
import 'package:oronbox/src/device/xiaomi/protocol/generated/wear_system.pb.dart'
    as pb_system;

class LocalCommandBus
    implements OronBoxCommandBus, ActiveOperationController, TaskQueueClient {
  static final _log = getLogger('LocalCommandBus');

  LocalCommandBus(this.container) {
    _deviceManagerSubscription = container.listen<DeviceManagerState>(
      deviceManagerProvider,
      (_, state) => _events.add(
        CommandEvent(
          'device.state',
          data: {'state': _wireValue(_deviceStateJson(state))},
        ),
      ),
      fireImmediately: true,
    );
    _bandBbsAuthSubscription = container.listen<BandBbsAuthState>(
      bandBbsAuthProvider,
      (previous, next) {
        if (previous?.isSignedIn == next.isSignedIn &&
            previous?.userId == next.userId &&
            previous?.lastError == next.lastError) {
          return;
        }
        _events.add(
          CommandEvent(
            'account.state',
            data: {
              'state': _wireValue([
                _accountStatus('xiaomi'),
                _accountStatus('amazfit'),
                _accountStatus('bandbbs'),
                _accountStatus('oplus'),
              ]),
              if (next.lastError case final reason?) 'reason': reason,
            },
          ),
        );
      },
    );
    _logSubscription = oronBoxDiagnosticStream.listen(
      (event) => _events.add(
        CommandEvent('debug.log', data: {'record': event.toJson()}),
      ),
    );
    _xiaoAiSubscription = _manager.xiaoAiOpusFrames.listen(
      (frame) => _events.add(
        CommandEvent(
          'device.event.xiaoai.zeppos.opus',
          data: {'frame': frame.toList(growable: false)},
        ),
      ),
    );
    _rawBluetoothSubscription = _manager.rawProtocolFrames.listen((frame) {
      _recordRawBluetoothPacket(frame, direction: 'in');
    });
    _rawBluetoothOutgoingSubscription = _manager.rawProtocolOutgoingFrames
        .listen((frame) {
          _recordRawBluetoothPacket(frame, direction: 'out');
        });
    _interconnectSubscription = _manager.interconnectMessages.listen(
      (message) => _events.add(
        CommandEvent(
          deviceInterconnectEvent,
          data: encodeInterconnectEvent(message),
        ),
      ),
    );
    _deviceEventSubscription = _manager.deviceEvents.listen((event) {
      if (event is InstalledAppChanged && event.restartRequired) {
        _events.add(
          CommandEvent(
            InstalledAppChanged.restartEvent,
            data: {'deviceId': event.deviceId},
          ),
        );
      } else if (event is CanopusConnectMessage) {
        _events.add(
          CommandEvent(
            canopusConnectMessageEvent,
            data: {
              'deviceId': event.deviceId,
              'moduleId': event.module,
              'payload': event.payload.toList(growable: false),
              'isText': event.isText,
            },
          ),
        );
      } else if (event is CanopusCommandResponse) {
        _events.add(
          CommandEvent(
            canopusResponseEvent,
            data: {
              'deviceId': event.deviceId,
              'opcode': event.opcode,
              'requestId': event.requestId,
              'result': event.result,
            },
          ),
        );
      }
      if (event case FindPhoneRequested(:final finding)) {
        // Handle the native reaction at the backend boundary. The GUI adapter
        // can be paused or absent while Android is in the background, but the
        // local command bus remains alive with the connected device manager.
        unawaited(
          PhoneFinder.setFinding(
            finding,
            oneShot: event.oneShot,
            onComplete: () => _manager.setFindingPhone(false),
          ).catchError((error) {
            _log.warning('phone finder playback failed', error);
          }),
        );
        _events.add(
          CommandEvent(
            'device.event.xiaomi.find_phone',
            data: {'deviceId': event.deviceId, 'finding': finding},
          ),
        );
      }
      if (event case XiaomiScreenshotReceived(:final bytes)) {
        _events.add(
          CommandEvent(
            'device.event.xiaomi.screenshot.received',
            data: {
              'deviceId': event.deviceId,
              'bytes': bytes.toList(growable: false),
            },
          ),
        );
      }
      if (event case XiaomiAudioRecordReceived(:final id, :final bytes)) {
        _events.add(
          CommandEvent(
            'device.event.xiaomi.audio_record.received',
            data: {
              'deviceId': event.deviceId,
              'id': id,
              'bytes': bytes.toList(growable: false),
            },
          ),
        );
      }
      if (event is XiaomiGnssAccountRequired) {
        _markXiaomiAccountSignedOut();
        _events.add(
          CommandEvent(
            XiaomiGnssAccountRequired.commandEvent,
            data: {'deviceId': event.deviceId},
          ),
        );
      }
      if (event is XiaomiWifiPasswordRequested) {
        _events.add(
          CommandEvent(
            XiaomiWifiPasswordRequested.commandEvent,
            data: {
              'deviceId': event.deviceId,
              'ssid': event.ssid,
              'authMode': event.authMode,
              'frequency': event.frequency,
            },
          ),
        );
      }
      if (event case PassiveReconnectStatus(:final phase, :final attempt)) {
        _events.add(
          CommandEvent(
            PassiveReconnectStatus.commandEvent,
            data: {
              'deviceId': event.deviceId,
              'phase': phase.name,
              'attempt': attempt,
            },
          ),
        );
      }
      if (event case XiaomiProtocolTrace(:final trace)) {
        if (!_protocolTraceEnabled) return;
        _events.add(
          CommandEvent(
            'debug.protocol_trace',
            data: {
              'deviceId': event.deviceId,
              'time': DateTime.now().toUtc().toIso8601String(),
              ...trace,
            },
          ),
        );
      }
    });
    _pluginManager = PluginManager(
      deviceManager: _manager,
      readDeviceState: () => _state,
      emitEvent: _events.add,
    );
    _pluginRepositories = PluginRepositories(manager: _pluginManager);
    unawaited(
      _pluginManager.initialize().then(
        (_) => _pluginManager.startAutomaticPlugins(),
      ),
    );
    unawaited(_restoreXiaomiAccountSession());
  }

  final ProviderContainer container;
  final _events = StreamController<CommandEvent>.broadcast();
  final _externalDiagnostics = <Map<String, Object?>>[];
  final _rawBluetoothPackets = <Map<String, Object?>>[];
  String? _debugSessionId;
  DateTime? _debugSessionStartedAt;
  late final ProviderSubscription<DeviceManagerState>
  _deviceManagerSubscription;
  late final ProviderSubscription<BandBbsAuthState> _bandBbsAuthSubscription;
  late final StreamSubscription<DiagnosticEvent> _logSubscription;
  late final StreamSubscription<Uint8List> _xiaoAiSubscription;
  late final StreamSubscription<Uint8List> _rawBluetoothSubscription;
  late final StreamSubscription<Uint8List> _rawBluetoothOutgoingSubscription;
  late final StreamSubscription<InterconnectMessage> _interconnectSubscription;
  late final StreamSubscription<DeviceEvent> _deviceEventSubscription;
  bool _activeCommandCancelled = false;
  bool _rawBluetoothEnabled = false;
  bool _protocolTraceEnabled = false;
  bool? _batterySyncPausedBeforeDiagnostics;
  int _rawRequestsInProgress = 0;
  Future<void> _batterySyncUpdateTail = Future<void>.value();
  MiAccountToken? _xiaomiAccountToken;
  var _xiaomiAccountSessionLoaded = false;
  Future<void> _commandTail = Future<void>.value();
  final _localLogCancellations = <String, bool>{};
  String? _activeLocalLogOperation;
  late final PluginManager _pluginManager;

  @override
  void attachTaskQueue(HostTaskQueue queue) =>
      _pluginManager.attachTaskQueue(queue);

  @override
  bool canRunTask(HostTask task) =>
      task.command.params['pluginId'] == null ||
      _manager.connectedAddresses.any(
        (address) => deviceAddressEquals(
          address,
          task.command.params['device']?.toString().trim(),
        ),
      );
  late final PluginRepositories _pluginRepositories;
  final _zmlAttachments = <int>{};
  final _zmlHookResponses = <String, Completer<Object?>>{};
  var _zmlHookCounter = 0;

  MiWearEngineeringSession? _engineeringSession;
  MiWearEngineeringSession get _engineering =>
      _engineeringSession ??= MiWearEngineeringSession(
        container.read(bluetoothPlatformProvider),
        onChanged: (state) =>
            _events.add(CommandEvent('miwear.engineering.state', data: state)),
      );

  DeviceManager get _manager => container.read(deviceManagerProvider.notifier);
  DeviceManagerState get _state => container.read(deviceManagerProvider);
  late final _astroCreator = AstroBoxCreatorClient(
    dio: container.read(appDioProvider),
  );

  late final _creatorClient = CreatorCopublicationClient(
    creator: _astroCreator,
    sessions: container.read(bandBbsAuthProvider.notifier),
    dio: container.read(appDioProvider),
  );
  OronBoxApiClient get _serverApi =>
      OronBoxApiClient(sessions: container.read(bandBbsAuthProvider.notifier));

  @override
  Stream<CommandEvent> get events => _events.stream;

  @override
  Future<CommandResult> execute(OronBoxCommand command) async {
    if (command.method == 'debug.session.start') {
      final sessionId = command.params['sessionId']?.toString() ?? '';
      if (sessionId.isEmpty) {
        return const CommandResult.failure(
          CommandError('usage', 'Diagnostic session ID is required'),
        );
      }
      _debugSessionId = sessionId;
      _debugSessionStartedAt =
          DateTime.tryParse(command.params['startedAt']?.toString() ?? '') ??
          DateTime.now();
      _externalDiagnostics.clear();
      return CommandResult.success({
        'sessionId': sessionId,
        'startedAt': _debugSessionStartedAt!.toIso8601String(),
      });
    }
    if (command.method == 'debug.publish') {
      final record = (command.params['record'] as Map?)
          ?.cast<String, Object?>();
      if (record == null) {
        return const CommandResult.failure(
          CommandError('usage', 'Diagnostic record is required'),
        );
      }
      final sessionId = command.params['sessionId']?.toString();
      final process = record['process']?.toString();
      if (process == DiagnosticProcess.frontend.name &&
          _debugSessionId != null &&
          sessionId != _debugSessionId) {
        return const CommandResult.success({'accepted': false, 'stale': true});
      }
      _externalDiagnostics.add(record);
      if (_externalDiagnostics.length > 1000) {
        _externalDiagnostics.removeAt(0);
      }
      _events.add(CommandEvent('debug.log', data: {'record': record}));
      return const CommandResult.success({'accepted': true});
    }
    if (command.method == 'plugin.host.respond') {
      try {
        await _pluginManager.respondToHostRequest(
          command.params['requestId']?.toString() ?? '',
          (command.params['response'] as Map?)?.cast<String, Object?>() ??
              const {},
          owner: command.params['owner']?.toString(),
        );
        return const CommandResult.success({'accepted': true});
      } catch (error, stackTrace) {
        return CommandResult.failure(
          CommandError('internal', error.toString(), details: '$stackTrace'),
        );
      }
    }
    if (!_runsExclusive(command.method) &&
        !command.params.containsKey('_localApiDeviceAllowlist')) {
      return _runObserved(command);
    }
    final logOperation =
        command.method == 'device.logs.pull' &&
            command.params.containsKey('_localApiDeviceAllowlist')
        ? command.params['operationId']?.toString()
        : null;
    if (logOperation != null) _localLogCancellations[logOperation] = false;
    final previous = _commandTail;
    final turn = Completer<void>();
    _commandTail = turn.future;
    await previous;
    _activeCommandCancelled = false;
    try {
      if (_localLogCancellations[logOperation] == true) {
        return const CommandResult.failure(
          CommandError('cancelled', 'Device log export cancelled'),
        );
      }
      return await _runObserved(command);
    } finally {
      if (logOperation != null) _localLogCancellations.remove(logOperation);
      turn.complete();
    }
  }

  // Only commands that drive the Bluetooth link or the device connection need
  // to run one at a time; network/account/settings work must not queue behind
  // them (and vice versa). Plugin callbacks may await permission or device
  // responses, so their UI and lifecycle commands must remain independent.
  static bool _runsExclusive(String method) =>
      (method.startsWith('miwear.engineering.') &&
          ![
            'miwear.engineering.status',
            'miwear.engineering.scan',
            'miwear.engineering.cancel',
            'miwear.engineering.close',
            'miwear.engineering.file.create',
            'miwear.engineering.file.append',
            'miwear.engineering.file.read',
            'miwear.engineering.file.release',
          ].contains(method)) ||
      method == 'install.local' ||
      method == 'resource.install' ||
      method.startsWith('app.') ||
      method.startsWith('watchface.') ||
      (method.startsWith('device.') &&
          method != 'device.logs.cancel' &&
          method != 'device.recordings.cancel' &&
          method != 'device.snapshot' &&
          method != 'device.paired' &&
          method != 'device.status');

  Future<CommandResult> _runObserved(OronBoxCommand command) async {
    final observable = isObservableCommand(command.method);
    final stopwatch = Stopwatch()..start();
    final result = await _execute(command);
    stopwatch.stop();
    if (command.method == 'miwear.engineering.install' &&
        result.error?.code != 'cancelled') {
      _events.add(
        CommandEvent(
          'miwear.engineering.install.finished',
          data: {
            if (result.error case final error?) ...{
              'code': error.code,
              'message': error.message,
            },
          },
        ),
      );
    }
    if (observable && !result.ok) {
      logDiagnostic(
        _log,
        Level.WARNING,
        'Command rejected',
        fields: {
          'method': command.method,
          'durationMs': stopwatch.elapsedMilliseconds,
          'code': result.error!.code,
        },
        error: result.error!.message,
      );
    }
    return result;
  }

  static bool _isMaintenanceBlockedCommand(String method) {
    if (method.startsWith('device.appside.zeppos.')) {
      return method == 'device.appside.zeppos.start' ||
          method == 'device.appside.zeppos.stop';
    }
    if (method.startsWith('plugin.')) {
      const blockedPluginMethods = {
        'plugin.install',
        'plugin.remove',
        'plugin.data.clear',
        'plugin.open',
        'plugin.web.frontend',
        'plugin.web.request',
        'plugin.view.attach',
        'plugin.view.visibility',
        'plugin.settings.set',
        'plugin.permission.set',
        'plugin.invoke',
        'plugin.close',
        'plugin.safeMode.set',
        'plugin.repository.install',
      };
      return blockedPluginMethods.contains(method);
    }
    return false;
  }

  Future<CommandResult> _execute(OronBoxCommand command) async {
    try {
      if (_pluginManager.maintainingData &&
          _isMaintenanceBlockedCommand(command.method)) {
        throw StateError('Data maintenance is active');
      }
      final allowedDevices =
          command.params['_localApiDeviceAllowlist'] as List?;
      if (allowedDevices != null) {
        final requestedDevice = command.params['device']?.toString();
        final target = requestedDevice ?? _state.currentDevice?.addr;
        if (allowedDevices.isNotEmpty &&
            (target == null ||
                !allowedDevices.any(
                  (allowed) => deviceAddressEquals(allowed.toString(), target),
                ))) {
          throw const CommandFailure('forbidden', 'Device is not authorized');
        }
        if (target != null && target.isNotEmpty) {
          command = OronBoxCommand(
            method: command.method,
            params: {...command.params, 'device': target},
          );
          if (command.method != 'device.connect' &&
              command.method != 'device.disconnect' &&
              command.method != 'install.local' &&
              (command.method != 'device.status' || requestedDevice != null)) {
            await _ensureConnected(target);
          }
        }
      }
      if (_engineeringSession?.connected == true &&
          _runsExclusive(command.method) &&
          !command.method.startsWith('miwear.engineering.')) {
        throw const CommandFailure('engineering_busy', 'engineering_busy');
      }
      final result = await _dispatch(command);
      final wireValue = switch (command.method) {
        'device.health.data' || 'device.health.sync' => result,
        _ => _wireValue(result),
      };
      return CommandResult.success(wireValue);
    } on MiWearEngineeringException catch (error) {
      return CommandResult.failure(
        CommandError(error.code, error.message, details: error.details),
      );
    } on CanopusException catch (error) {
      return CommandResult.failure(
        CommandError(error.code, error.message, details: error.details),
      );
    } on CommandFailure catch (error) {
      return CommandResult.failure(
        CommandError(error.code, error.message, details: error.details),
      );
    } on WatchfaceInstallBlockedException catch (error) {
      return CommandResult.failure(
        CommandError(error.code, error.message, details: error.details),
      );
    } on XiaomiInstallException catch (error) {
      return CommandResult.failure(
        CommandError(error.code, error.message, details: error.details),
      );
    } on PluginExecutionException catch (error) {
      return CommandResult.failure(
        CommandError(
          'plugin_error',
          error.message,
          details: {'pluginId': error.pluginId, 'pluginName': error.pluginName},
        ),
      );
    } on OronBoxApiException catch (error) {
      return CommandResult.failure(
        CommandError(error.code, error.message, details: error.details),
      );
    } on CodedError catch (error) {
      return CommandResult.failure(
        CommandError(error.code, error.message, details: error.details),
      );
    } on DioException catch (error) {
      final summary = safeHttpErrorSummary(error.response?.data);
      final code = switch (error.type) {
        DioExceptionType.cancel => 'cancelled',
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout => 'request_timeout',
        DioExceptionType.badCertificate => 'certificate_error',
        _ when error.error is HandshakeException => 'certificate_error',
        DioExceptionType.connectionError => 'network_error',
        _ when error.error is SocketException || error.error is HttpException =>
          'network_error',
        _ when error.error is FormatException => 'invalid_response',
        _ =>
          summary['serverCode'] as String? ??
              (error.response?.statusCode == null
                  ? 'internal'
                  : 'http_${error.response!.statusCode}'),
      };
      return CommandResult.failure(
        CommandError(
          code,
          summary['serverMessage'] as String? ?? '',
          details: {
            'errorType': error.type.name,
            'endpoint': safeHttpEndpoint(error.requestOptions.uri),
            if (error.error != null)
              'causeType': error.error.runtimeType.toString(),
            if (error.response?.statusCode case final status?) 'status': status,
            if (httpRequestId(error.response) case final requestId?)
              'requestId': requestId,
          },
        ),
      );
    } catch (error) {
      _log.severe('Command ${command.method} failed', error);
      return CommandResult.failure(CommandError('internal', error.toString()));
    }
  }

  Object? _wireValue(Object? value) {
    if (value == null) return null;
    return jsonDecode(jsonEncode(value));
  }

  @override
  Future<void> cancelActiveOperation() async {
    _activeCommandCancelled = true;
    if (_state.connecting || _state.protocolState == ProtocolState.ready) {
      await _manager.disconnect();
    }
  }

  void _throwIfCancelled() {
    if (_activeCommandCancelled) {
      throw const CommandFailure('cancelled', 'Operation was cancelled');
    }
  }

  Future<Object?> _dispatch(OronBoxCommand command) async {
    if (command.method.startsWith('creator.') &&
        command.method != 'creator.bandbbs.categories') {
      return _creatorClient.execute(command.method, command.params);
    }
    return _dispatchLocal(command);
  }

  Future<Object?> _dispatchLocal(
    OronBoxCommand command,
  ) => switch (command.method) {
    final method when method.startsWith('miwear.engineering.') =>
      _engineeringCommand(method, command.params),
    'status' => Future.value(_status()),
    'device.snapshot' => Future.value(_deviceStateJson(_state)),
    'device.paired' => Future.value(
      _state.pairedDevices.map(_deviceJson).toList(growable: false),
    ),
    'device.status' => Future.value(_status()),
    'device.connect' => _connect(command.params['device']?.toString()),
    'device.connect.cancel' => _cancelConnect(),
    'device.disconnect' => _disconnect(command.params['device']?.toString()),
    'device.scan' => _scan(command.params),
    'device.scan.start' => _scanStart(command.params),
    'device.scan.stop' => _scanStop(),
    'device.info' => _deviceInfo(),
    'device.refresh.all' => _refreshDeviceData(),
    'device.refresh.battery' => _refreshBattery(),
    'device.refresh.system' => _refreshSystem(),
    'device.refresh.storage' => _refreshStorage(),
    'device.sync' => _syncDevice(),
    'device.sync.time' => _syncTime(),
    'device.music.upload' => _uploadMusic(command.params),
    'device.music.library' => _manager.loadMusicLibrary().then(
      (value) => value.toJson(),
    ),
    'device.music.playlist.create' => _manager.createMusicPlaylist(
      command.params['name']?.toString() ?? '',
    ),
    'device.music.playlist.rename' => _manager.renameMusicPlaylist(
      (command.params['id'] as num).toInt(),
      command.params['name']?.toString() ?? '',
    ),
    'device.music.playlist.remove' => _manager.removeMusicPlaylist(
      (command.params['id'] as num).toInt(),
    ),
    'device.music.song.remove' => _manager.removeMusicSong(
      (command.params['id'] as List)
          .map((value) => (value as num).toInt())
          .toList(),
    ),
    'device.music.song.playlist.set' => _manager.setMusicSongInPlaylist(
      playlistId: (command.params['playlistId'] as num).toInt(),
      songId: (command.params['songId'] as List)
          .map((value) => (value as num).toInt())
          .toList(),
      included: command.params['included'] == true,
    ),
    'device.health.data' => _manager.loadHealthData().then(
      (value) => value.toJson(),
    ),
    'device.health.sync' => _syncHealth(),
    'device.health.xiaomi.raw.replay' => _replayXiaomiHealthSnapshot(
      command.params,
    ),
    'device.health.activity.restore' => _restoreHealthActivityFiles(
      command.params,
    ),
    'device.weather.cached' => Future.value(_cachedWeather()),
    'device.location.phone' => _phoneLocation(),
    'device.wifi.xiaomi.respond' => _respondXiaomiWifi(command.params),
    'device.settings.oplus.get' => _oplusSettings(command.params, false),
    'device.settings.oplus.set' => _oplusSettings(command.params, true),
    'device.app_layout.xiaomi.get' => _getXiaomiAppLayout(),
    'device.app_layout.xiaomi.set' => _setXiaomiAppLayout(command.params),
    'device.recordings.download' => _downloadRecordings(),
    'device.recordings.cancel' => _cancelRecordingSync(),
    'device.find.zeppos' => _setFindingZeppOsDevice(
      command.params['finding'] == true,
    ),
    'device.find_phone' => _setFindingPhone(command.params['finding'] == true),
    'device.find_wearable' => _setFindingWearable(
      command.params['finding'] == true,
    ),
    'device.screenshot.zeppos' => _manager.requestZeppOsScreenshot(),
    'device.voice_memos.zeppos.download' => _downloadVoiceMemos(),
    'device.logs.pull' => _pullDeviceLogs(command.params),
    'device.logs.cancel' => _cancelDeviceLogPull(command.params),
    'device.appside.zeppos.list' => _manager.listZeppOsAppSides(),
    'device.appside.zeppos.observed' => _manager.observedZeppOsAppSideIds(),
    'device.appside.zeppos.sessions' => _appSideSessions(),
    'device.appside.zeppos.events' => _appSideEvents(command.params),
    'device.appside.zeppos.events.clear' => _appSideEventsClear(command.params),
    'device.appside.zeppos.start' => _appSideStart(command.params),
    'device.appside.zeppos.stop' => _appSideStop(command.params),
    'device.appside.zeppos.inject' => _appSideMessage(
      command.params,
      inject: true,
    ),
    'device.appside.zeppos.send' => _appSideMessage(
      command.params,
      inject: false,
    ),
    'device.xiaoai.zeppos.reply' => _sendXiaoAiReply(
      command.params['text']?.toString(),
      command.params['recognizedText']?.toString(),
    ),
    'device.xiaoai.zeppos.continuous' => _setXiaoAiContinuousCapture(
      command.params['enabled'] == true,
    ),
    'device.xiaoai.zeppos.endpoint' => _setXiaoAiEndpoint(
      (command.params['endpoint'] as num?)?.toInt(),
    ),
    'device.canopus.list' => _listCanopusModules(),
    'device.canopus.activate' => _activateCanopusModule(command.params),
    'device.canopus.enable' => _updateCanopusModule(command.params),
    'device.canopus.remove' => _updateCanopusModule(
      command.params,
      remove: true,
    ),
    'device.canopus.send' => _sendCanopusConnect(command.params),
    'device.interconnect.send' => _sendInterconnectMessage(command.params),
    'device.protocol.raw.send' => _sendRaw(command.params),
    'device.protocol.raw.request' => _requestRaw(command.params),
    'device.zml.zeppos.attach' => _zmlAttach(command.params),
    'device.zml.zeppos.invoke' => _zmlInvoke(command.params),
    'device.zml.zeppos.respond' => _zmlRespond(command.params),
    'device.remove' => _removeDevice(command.params['device']?.toString()),
    'device.import' => _importDevice(command.params),
    'app.list' => _listApps(),
    'device.app_order.xiaomi.list' => _listXiaomiAppOrder(),
    'device.app_order.xiaomi.set' => _setXiaomiAppOrder(command.params),
    'device.alarm.xiaomi.list' => _listXiaomiAlarms(),
    'device.alarm.xiaomi.add' => _addXiaomiAlarm(command.params),
    'device.alarm.xiaomi.update' => _updateXiaomiAlarm(command.params),
    'device.alarm.xiaomi.remove' => _removeXiaomiAlarm(command.params),
    'device.alarm.xiaomi.enable' => _setXiaomiAlarmEnabled(command.params),
    'device.weather.sync' => _syncWeather(command.params),
    'app.uninstall' => _uninstallApp(command.params['package']?.toString()),
    'app.launch' => _launchApp(
      command.params['package']?.toString(),
      page: command.params['page']?.toString() ?? '',
    ),
    'watchface.list' => _listWatchfaces(),
    'watchface.remove' => _removeWatchface(command.params['id']?.toString()),
    'watchface.set' => _setWatchface(command.params['id']?.toString()),
    'settings.list' => Future.value(_settingsList()),
    'settings.get' => Future.value(
      _settingsGet(command.params['key']?.toString()),
    ),
    'settings.set' => _withStateEvent(
      'settings.state',
      () => _settingsSet(command.params),
      () => _settingsList(),
    ),
    'resource.sources' => _resourceSources(),
    'resource.list' || 'resource.search' => _resourceList(command.params),
    'resource.info' => _resourceInfo(command.params),
    'resource.devices' => _resourceDevices(command.params),
    'resource.probe' => _resourceProbe(command.params),
    'resource.bandbbs.categories' => _bandBbsCategories(),
    'creator.bandbbs.categories' => _bandBbsPublicationCategories(),
    'resource.huami.publisher' => _huamiPublisher(command.params),
    'resource.download' => _resourceDownload(command.params, install: false),
    'resource.install' => _resourceDownload(command.params, install: true),
    'account.grants' => _serverRequest('GET', '/api/v1/me/grants'),
    'account.credentials.reload' =>
      container
          .read(bandBbsAuthProvider.notifier)
          .reloadCredentials(clearWhenMissing: true),
    'account.session.expire' =>
      container.read(bandBbsAuthProvider.notifier).expireSession(),
    'message.list' => _serverRequest(
      'GET',
      '/api/v1/messages',
      query: command.params,
    ),
    'message.clear' => _serverRequest('DELETE', '/api/v1/messages'),
    'message.read' => _serverRequest(
      'POST',
      '/api/v1/messages/${_requiredCreatorId(command.params, 'message')}/read',
    ),
    'announcement.unread' => _serverRequest(
      'GET',
      '/api/v1/announcements/unread',
    ),
    'announcement.read' => _serverRequest('POST', '/api/v1/announcements/read'),
    'account.list' => _accountList(),
    'account.status' => _freshAccountStatus(
      command.params['provider']?.toString(),
    ),
    'account.credentials.get' => Future.value(
      _accountCredentials(command.params['provider']?.toString()),
    ),
    'account.credentials.set' => _setAccountCredentials(command.params),
    'account.login' => _withStateEvent(
      'account.state',
      () => _accountLogin(command.params),
      () => _accountList(),
    ),
    'account.xiaomi.complete' => _withStateEvent(
      'account.state',
      () => _completeXiaomiLogin(command.params),
      () => _accountList(),
    ),
    'account.oplus.complete' => _withStateEvent(
      'account.state',
      () => _completeOPlusLogin(command.params),
      () => _accountList(),
    ),
    'account.oplus.cancel' => _cancelOPlusLogin(command.params),
    'account.devices.import' => _withStateEvent(
      'account.state',
      () => _importAccountDevices(command.params['provider']?.toString()),
      () => _accountList(),
    ),
    'account.bandbbs.callback' => _withStateEvent(
      'account.state',
      () => _bandBbsCallback(command.params),
      () => _accountList(),
    ),
    'account.bandbbs.publish' => _startBandBbsPublishingAuthorization(),
    'account.logout' => _withStateEvent(
      'account.state',
      () => _accountLogout(command.params['provider']?.toString()),
      () => _accountList(),
    ),
    'logs.recent' => Future.value(recentOronBoxLogs),
    'debug.snapshot' => _debugSnapshot(),
    'debug.rawBluetooth.get' => Future.value({
      'enabled': _rawBluetoothEnabled,
      'packets': List<Map<String, Object?>>.unmodifiable(_rawBluetoothPackets),
    }),
    'debug.rawBluetooth.set' => _setRawBluetoothListener(
      command.params['enabled'] == true,
    ),
    'debug.protocolTrace.set' => _setProtocolTrace(
      command.params['enabled'] == true,
    ),
    'debug.batterySync.get' => Future.value({
      'paused': _manager.batteryRefreshPaused,
    }),
    'debug.batterySync.set' => _setBatterySyncPaused(
      command.params['paused'] == true,
    ),
    'debug.sources' => _debugSources(),
    'debug.plugin.snapshot' => _debugPluginSnapshot(command.params),
    'debug.runtime' => collectDebugRuntimeEnvironment(),
    'debug.storage.roots' => debugHostStorageRoots(),
    'debug.storage.list' => _debugStorageList(command.params),
    'debug.storage.read' => _debugStorageRead(command.params),
    'appdata.maintenance.begin' => _pluginManager.dataMaintenance.begin(),
    'appdata.maintenance.validate' => Future.value(
      _pluginManager.dataMaintenance.owns(
        command.params['token']?.toString() ?? '',
      ),
    ),
    'appdata.maintenance.end' => _pluginManager.dataMaintenance.end(
      command.params['token']?.toString() ?? '',
    ),
    'plugin.list' => _pluginManager.list(
      includeIcons: command.params['includeIcons'] != false,
    ),
    'plugin.failures' => Future.value(_pluginManager.failures()),
    'plugin.safeMode.get' => Future.value({'enabled': _pluginManager.safeMode}),
    'plugin.safeMode.set' => _pluginManager.setSafeMode(
      command.params['enabled'] == true,
    ),
    'plugin.install' => _installPlugin(command.params),
    'plugin.get' => _pluginManager.get(command.params['id']?.toString() ?? ''),
    'plugin.web.frontend' => _pluginManager.webFrontend(
      command.params['id'] as String,
    ),
    'plugin.web.request' => _pluginManager.webRequest(
      command.params['id'] as String,
      (command.params['generation'] as num).toInt(),
      command.params['method'] as String,
      command.params['payload'] as String,
    ),
    'plugin.open' => _pluginManager.open(
      command.params['id']?.toString() ?? '',
      interactive: true,
    ),
    'plugin.invoke' => _pluginManager.invoke(
      command.params['id']?.toString() ?? '',
      command.params['callback']?.toString() ?? '',
      command.params['value'],
    ),
    'plugin.view.attach' => _pluginManager.attachView(
      command.params['id']?.toString() ?? '',
      command.params['view']?.toString() ?? '',
      visible: command.params['visible'] != false,
    ),
    'plugin.view.visibility' => _pluginManager.setViewVisibility(
      command.params['id']?.toString() ?? '',
      command.params['view']?.toString() ?? '',
      command.params['visible'] == true,
    ),
    'plugin.view.detach' => _pluginManager.detachView(
      command.params['id']?.toString() ?? '',
      command.params['view']?.toString() ?? '',
    ),
    'plugin.settings.set' => _pluginManager.setSettings(
      command.params['id']?.toString() ?? '',
      command.params,
    ),
    'plugin.permission.set' => _pluginManager.setPermission(
      command.params['id']?.toString() ?? '',
      command.params['key']?.toString() ?? '',
      (command.params['policy'] as Map? ?? {}).cast<String, Object?>(),
    ),
    'plugin.lifecycle' => _pluginManager.setForeground(
      command.params['foreground'] == true,
    ),
    'plugin.host.claim' => Future.value(
      _pluginManager.claimHostRequest(
        command.params['requestId']?.toString() ?? '',
        command.params['owner']?.toString() ?? '',
      ),
    ),
    'plugin.host.release' => Future.sync(
      () => _pluginManager.releaseHostRequests(
        command.params['owner']?.toString() ?? '',
        requestId: command.params['requestId']?.toString(),
      ),
    ),
    'plugin.host.pending' => Future.value(
      _pluginManager.hasHostRequest(
        command.params['requestId']?.toString() ?? '',
      ),
    ),
    'plugin.close' => _pluginManager.closePlugin(
      command.params['id']?.toString() ?? '',
    ),
    'plugin.remove' => _removePlugin(command.params),
    'plugin.data.clear' => _pluginManager.clearData(
      command.params['id']?.toString() ?? '',
      cacheOnly: command.params['cacheOnly'] == true,
    ),
    'plugin.provider.list' => _pluginManager.providers(),
    'plugin.resourceInstall' => _pluginManager.installResource(command.params),
    'plugin.provider.call' => _pluginManager.callProvider(
      (command.params['id'] ?? command.params['provider'])?.toString() ?? '',
      command.params['operation']?.toString() ?? '',
      ((command.params['arguments'] ?? command.params['args']) as List?)
              ?.cast<Object?>() ??
          const [],
    ),
    'plugin.repositories' => Future.value(_pluginRepositories.sources()),
    'plugin.repository.updates' =>
      _pluginRepositories
          .updates(force: command.params['force'] == true)
          .then(
            (result) => command.params['includeStatus'] == true
                ? {'items': result.items, 'complete': result.complete}
                : result.items,
          ),
    'plugin.repository.catalog' => _pluginRepositories.catalog(
      command.params['source']?.toString() ?? '',
      force: command.params['force'] == true,
    ),
    'plugin.repository.install' => _pluginRepositories.install(
      command.params['source']?.toString() ?? '',
      command.params['id']?.toString() ?? '',
      expectedVersion: command.params['expectedVersion']?.toString(),
    ),
    'install.local' => _installLocal(command.params),
    _ => throw CommandFailure(
      'unknown_command',
      'Unknown command: ${command.method}',
    ),
  };

  Future<List<Map<String, Object?>>> _downloadVoiceMemos() async {
    final memos = await _manager.downloadZeppOsVoiceMemos();
    return memos
        .map(
          (memo) => <String, Object?>{
            'filename': memo.filename,
            'size': memo.size,
            'durationMs': memo.durationMs,
            'timestamp': memo.timestamp.millisecondsSinceEpoch,
            'bytes': memo.bytes?.toList(growable: false) ?? const <int>[],
          },
        )
        .toList(growable: false);
  }

  String _requiredCreatorId(Map<String, Object?> params, String key) {
    final value = params[key]?.toString().trim() ?? '';
    if (value.isEmpty) throw CommandFailure('usage', 'Missing $key');
    return Uri.encodeComponent(value);
  }

  Future<Object?> _installPlugin(Map<String, Object?> params) async {
    final raw = params['bytes'];
    final bytes = switch (raw) {
      Uint8List value => value,
      List value => Uint8List.fromList(
        value.whereType<num>().map((item) => item.toInt() & 0xff).toList(),
      ),
      String value => base64Decode(value),
      _ => throw const CommandFailure('usage', 'Plugin bytes are required'),
    };
    return _pluginManager.install(
      bytes,
      includeIcon: params['includeIcon'] != false,
    );
  }

  Future<Object?> _serverRequest(
    String method,
    String path, {
    Object? data,
    Map<String, Object?>? query,
  }) => _serverApi.request(method, path, data: data, query: query);

  Future<Object?> _withStateEvent(
    String event,
    Future<Object?> Function() operation,
    FutureOr<Object?> Function() snapshot,
  ) async {
    final result = await operation();
    _events.add(CommandEvent(event, data: {'state': await snapshot()}));
    return result;
  }

  Future<Map<String, Object?>> _debugSnapshot() async {
    await _pluginManager.initialize();
    final records =
        [
            ...recentOronBoxDiagnostics.map((event) => event.toJson()),
            ..._externalDiagnostics,
          ].where((record) {
            final startedAt = _debugSessionStartedAt;
            if (startedAt == null) return true;
            final time = DateTime.tryParse(record['time']?.toString() ?? '');
            return time != null && !time.isBefore(startedAt);
          }).toList()
          ..sort(
            (a, b) => a['time'].toString().compareTo(b['time'].toString()),
          );
    return {
      'records': records,
      'plugins': _pluginManager.diagnostics(),
      'rawBluetoothEnabled': _rawBluetoothEnabled,
      'protocolTraceEnabled': _protocolTraceEnabled,
      'batterySyncPaused': _manager.batteryRefreshPaused,
    };
  }

  Future<void> _updateDiagnosticBatterySync(void Function() update) {
    final operation = _batterySyncUpdateTail.then((_) async {
      update();
      final active =
          _rawBluetoothEnabled ||
          _protocolTraceEnabled ||
          _rawRequestsInProgress > 0;
      if (active) {
        _batterySyncPausedBeforeDiagnostics ??= _manager.batteryRefreshPaused;
        await _manager.setBatteryRefreshPaused(true);
      } else {
        final previous = _batterySyncPausedBeforeDiagnostics;
        if (previous != null) {
          await _manager.setBatteryRefreshPaused(previous);
          _batterySyncPausedBeforeDiagnostics = null;
        }
      }
    });
    _batterySyncUpdateTail = operation.then<void>(
      (_) {},
      onError: (Object _) {},
    );
    return operation;
  }

  Future<Map<String, Object?>> _setBatterySyncPaused(bool paused) async {
    await _updateDiagnosticBatterySync(() {
      _batterySyncPausedBeforeDiagnostics = paused;
    });
    return {'paused': _manager.batteryRefreshPaused};
  }

  Future<Map<String, Object?>> _setRawBluetoothListener(bool enabled) async {
    await _updateDiagnosticBatterySync(() {
      _rawBluetoothEnabled = enabled;
      if (!enabled) _rawBluetoothPackets.clear();
    });
    return {'enabled': enabled};
  }

  Future<Map<String, Object?>> _setProtocolTrace(bool enabled) async {
    await _updateDiagnosticBatterySync(() {
      _protocolTraceEnabled = enabled;
    });
    return {
      'enabled': enabled,
      'batterySyncPaused': _manager.batteryRefreshPaused,
    };
  }

  void _recordRawBluetoothPacket(Uint8List frame, {required String direction}) {
    if (!_rawBluetoothEnabled) return;
    final record = <String, Object?>{
      'time': DateTime.now().toUtc().toIso8601String(),
      'direction': direction,
      if (_state.currentDevice case final device?) ...{
        'deviceId': device.addr,
        'deviceName': device.name,
        'connectType': device.connectType,
        if (device.codename case final codename?) 'codename': codename,
      },
      'size': frame.length,
      'hex': _hexPreview(frame),
    };
    _rawBluetoothPackets.add(record);
    if (_rawBluetoothPackets.length > 2000) _rawBluetoothPackets.removeAt(0);
    _events.add(CommandEvent('debug.raw_packet', data: record));
  }

  Future<Map<String, Object?>> _debugSources() async {
    await _pluginManager.initialize();
    return {
      'processes': const ['frontend', 'backend'],
      'plugins': _pluginManager.diagnosticSources(),
    };
  }

  Future<Map<String, Object?>> _debugPluginSnapshot(
    Map<String, Object?> params,
  ) async {
    await _pluginManager.initialize();
    return _pluginManager.diagnosticSnapshot(params['id']?.toString() ?? '');
  }

  Future<List<Map<String, Object?>>> _debugStorageList(
    Map<String, Object?> params,
  ) async {
    final pluginId = params['pluginId']?.toString();
    final path = params['path']?.toString() ?? '';
    if (pluginId != null && pluginId.isNotEmpty) {
      return _pluginManager.diagnosticStorageDirectory(pluginId, path);
    }
    return listDebugHostDirectory(params['root']?.toString() ?? '', path);
  }

  Future<Map<String, Object?>> _debugStorageRead(
    Map<String, Object?> params,
  ) async {
    final pluginId = params['pluginId']?.toString();
    final path = params['path']?.toString() ?? '';
    if (pluginId != null && pluginId.isNotEmpty) {
      return _pluginManager.diagnosticStorageFile(pluginId, path);
    }
    return readDebugHostFile(params['root']?.toString() ?? '', path);
  }

  Future<Object?> _removePlugin(Map<String, Object?> params) async {
    final id = params['id']?.toString() ?? '';
    final removedSources = (await _pluginManager.providers())
        .where((provider) => provider['pluginId']?.toString() == id)
        .map(
          (provider) =>
              CommunitySourceId.plugin(provider['id']?.toString() ?? '')
                  .storageKey,
        )
        .toSet();
    await _pluginManager.remove(id);
    final prefs = SharedPrefsService.instance;
    if (removedSources.contains(prefs.getString('community_source'))) {
      await prefs.setString(
        'community_source',
        CommunitySourceId.astroboxRepo.storageKey,
      );
      container.invalidate(appSettingsProvider);
      _events.add(
        CommandEvent('settings.state', data: {'state': _settingsList()}),
      );
    }
    return {'removed': id};
  }

  Future<Object?> _listCanopusModules() async {
    if (_state.protocolState != ProtocolState.ready) {
      throw const CommandFailure('no_device', 'Device is not connected');
    }
    await _manager.fetchModules();
    return {
      'supported': _state.hasCanopus,
      'items': [
        for (final module in _state.modules)
          {
            'id': module.moduleId,
            'version': module.version,
            'enabled': module.isEnabled,
            'state': module.state,
            'slot': module.slot,
            'lifecycleClass': module.lifecycleClass,
            'flags': module.flags,
            'activationError': module.activationError,
          },
      ],
    };
  }

  Future<Object?> _activateCanopusModule(Map<String, Object?> params) async {
    await _ensureConnected(params['device']?.toString());
    final id = params['moduleId'];
    if (id is! String || id.isEmpty) {
      throw const CommandFailure('usage', 'Missing module ID');
    }
    return {'rebootRequired': await _manager.activateModule(id)};
  }

  Future<Object?> _updateCanopusModule(
    Map<String, Object?> params, {
    bool remove = false,
  }) async {
    await _ensureConnected(params['device']?.toString());
    final id = params['moduleId'];
    final enabled = params['enabled'];
    if (id is! String || id.trim().isEmpty || (!remove && enabled is! bool)) {
      throw const CommandFailure('usage', 'Invalid module operation');
    }
    if (remove) {
      await _manager.removeModule(id);
    } else {
      await _manager.setModuleEnabled(id, enabled as bool);
    }
    return {'id': id, if (remove) 'removed': true else 'enabled': enabled};
  }

  Future<Object?> _sendCanopusConnect(Map<String, Object?> params) async {
    final module = params['moduleId'];
    final payload = params['payload'];
    final address = _state.currentDevice?.addr;
    if (address == null || _state.protocolState != ProtocolState.ready) {
      throw const CommandFailure('no_device', 'Device is not connected');
    }
    if (module is! String ||
        module.trim().isEmpty ||
        payload is! List ||
        payload.any((byte) => byte is! int || byte < 0 || byte > 255)) {
      throw const CommandFailure(
        'usage',
        'moduleId and byte payload are required',
      );
    }
    try {
      await _manager.sendPluginCanopus(
        address,
        module,
        Uint8List.fromList(payload.cast<int>()),
        isText: params['isText'] == true,
      );
    } on UnsupportedError {
      throw const CommandFailure(
        'unsupported',
        'Canopus Connect is not supported',
      );
    }
    return {'sent': true};
  }

  Future<Object?> _sendInterconnectMessage(Map<String, Object?> params) async {
    final packageName = params['package']?.toString().trim() ?? '';
    final rawPayload = params['payload'];
    if (rawPayload is! List ||
        rawPayload.any((byte) => byte is! int || byte < 0 || byte > 255)) {
      throw const CommandFailure('usage', 'payload must contain bytes');
    }
    final payload = rawPayload.cast<int>();
    if (packageName.isEmpty) {
      throw const CommandFailure('usage', 'package and payload are required');
    }
    if (_state.protocolState != ProtocolState.ready) {
      throw const CommandFailure('no_device', 'Device is not connected');
    }
    try {
      await _manager.sendInterconnectMessage(
        packageName,
        Uint8List.fromList(payload),
      );
    } on UnsupportedError catch (error) {
      throw CommandFailure(
        'unsupported',
        error.message?.toString() ?? 'Interconnect is not supported',
      );
    } catch (error) {
      throw CommandFailure('send_failed', error.toString());
    }
    return {'sent': true};
  }

  Future<Object?> _engineeringCommand(
    String method,
    Map<String, Object?> params,
  ) async {
    switch (method) {
      case 'miwear.engineering.status':
        return _engineering.snapshot;
      case 'miwear.engineering.restart-unbound':
        final address = params['address']?.toString() ?? '';
        if (address.isEmpty) {
          throw const CommandFailure('usage', 'Missing address');
        }
        await _engineering.restartUnbound(
          address,
          params['name']?.toString() ?? '',
          () async {
            await _manager.stopBluetoothScan();
            await _manager.disconnect();
            for (final connected in _manager.connectedAddresses) {
              await _manager.disconnect(connected);
            }
          },
        );
      case 'miwear.engineering.mode.get':
        return {'mode': await _manager.getMiWearMode()};
      case 'miwear.engineering.mode.set':
        final mode = params['mode'];
        if (mode is! int || ![0, 1, 2].contains(mode)) {
          throw const CommandFailure('usage', 'Invalid mode');
        }
        final target = params['device']?.toString();
        if (target != null && target.isNotEmpty) {
          await _ensureConnected(target);
        }
        await _manager.setMiWearMode(mode);
        _engineering.expectRestart(engineering: mode == 2);
      case 'miwear.engineering.scan':
        await _engineering.scan();
      case 'miwear.engineering.connect':
        await _engineering.connect(
          params['address']?.toString() ?? '',
          params['type']?.toString() ?? 'ble',
          prepareConnection: () async {
            await _manager.disconnect();
            for (final address in _manager.connectedAddresses) {
              await _manager.disconnect(address);
            }
            if (_manager.connectedAddresses.isNotEmpty) {
              throw const CommandFailure(
                'engineering_busy',
                'engineering_busy',
              );
            }
          },
        );
      case 'miwear.engineering.refresh':
        await _engineering.refresh();
      case 'miwear.engineering.psn.read':
        await _engineering.readPsn();
      case 'miwear.engineering.psn.write':
        final value = params['value']?.toString() ?? '';
        await _engineering.writePsn(value);
      case 'miwear.engineering.at':
        final command = params['command']?.toString() ?? '';
        if (command.isEmpty) {
          throw const CommandFailure('usage', 'command is required');
        }
        return _engineering.sendAt(
          command,
          expected: params['expected'] as String?,
          timeout: params['timeoutSeconds'] == 0
              ? null
              : Duration(
                  seconds: (params['timeoutSeconds'] as num?)?.toInt() ?? 10,
                ),
        );
      case 'miwear.engineering.ls':
        final path = params['path']?.toString() ?? '/data';
        return {'path': path, 'entries': await _engineering.listPath(path)};
      case 'miwear.engineering.file.create':
        return _engineering.transferFiles.create();
      case 'miwear.engineering.file.append':
        await _engineering.transferFiles.append(
          params['id'] as String,
          params['bytes'] as String,
        );
      case 'miwear.engineering.file.read':
        return _engineering.transferFiles.read(
          params['id'] as String,
          (params['offset'] as num).toInt(),
        );
      case 'miwear.engineering.file.release':
        await _engineering.transferFiles.release(params['id'] as String);
      case 'miwear.engineering.file.upload':
        await _engineering.uploadFile(
          params['id'] as String,
          params['path'] as String,
        );
      case 'miwear.engineering.file.download':
        return _engineering.downloadFile(params['path'] as String);
      case 'miwear.engineering.return':
        await _engineering.returnToUser();
      case 'miwear.engineering.install':
        final path = params['path']?.toString();
        final bytes = path != null
            ? await File(path).readAsBytes()
            : base64Decode(params['bytes']?.toString() ?? '');
        if (bytes.isEmpty) {
          throw const CommandFailure(
            'engineering_firmware',
            'engineering_firmware',
          );
        }
        final guard = await beginBackgroundTask(
          params['label']?.toString() ?? 'MiWear OTA',
        );
        final expiration = backgroundTaskExpirations.listen((ids) {
          if (guard.id != null && ids.contains(guard.id)) {
            unawaited(_engineering.close(phase: 'failed'));
          }
        });
        try {
          await _engineering.install(bytes);
        } finally {
          await expiration.cancel();
          await guard.end();
        }
      case 'miwear.engineering.cancel':
      case 'miwear.engineering.close':
        await _engineering.close(
          phase: _engineering.snapshot['phase'] == 'waiting'
              ? 'waiting'
              : 'idle',
        );
      default:
        throw const CommandFailure('usage', 'Unknown engineering command');
    }
    return _engineering.snapshot;
  }

  Future<Object?> _sendRaw(Map<String, Object?> params) async {
    final payload = (params['payload'] as List?)
        ?.whereType<num>()
        .map((value) => value.toInt() & 0xff)
        .toList(growable: false);
    if (payload == null) {
      throw const CommandFailure('usage', 'payload is required');
    }
    await _manager.sendRaw(Uint8List.fromList(payload));
    return {'sent': true};
  }

  Future<Object?> _requestRaw(Map<String, Object?> params) async {
    final payload = (params['payload'] as List?)
        ?.whereType<num>()
        .map((value) => value.toInt() & 0xff)
        .toList(growable: false);
    if (payload == null) {
      throw const CommandFailure('usage', 'payload is required');
    }
    final timeoutMs = (params['timeoutMs'] as num?)?.toInt() ?? 5000;
    try {
      await _updateDiagnosticBatterySync(() => _rawRequestsInProgress++);
      final response = await _manager.requestRaw(
        Uint8List.fromList(payload),
        timeout: Duration(milliseconds: timeoutMs),
      );
      return response.toList(growable: false);
    } finally {
      await _updateDiagnosticBatterySync(() => _rawRequestsInProgress--);
    }
  }

  Future<Object?> _zmlAttach(Map<String, Object?> params) async {
    final appId = (params['appId'] as num?)?.toInt();
    if (appId == null || appId == 0) {
      throw const CommandFailure('usage', 'appId is required');
    }
    if (!_zmlAttachments.add(appId)) return {'attached': true};
    try {
      await _manager.attachZeppOsZml(
        appId,
        (hook, payload) => _forwardZmlHook(appId, hook, payload),
      );
    } catch (_) {
      _zmlAttachments.remove(appId);
      rethrow;
    }
    return {'attached': true};
  }

  Future<Object?> _forwardZmlHook(int appId, String hook, Object? payload) {
    final requestId = 'zml-${++_zmlHookCounter}';
    final completer = Completer<Object?>();
    _zmlHookResponses[requestId] = completer;
    _events.add(
      CommandEvent(
        'device.event.zml.zeppos.hook',
        data: {
          'appId': appId,
          'requestId': requestId,
          'hook': hook,
          'payload': payload,
        },
      ),
    );
    return completer.future
        .timeout(const Duration(seconds: 10), onTimeout: () => null)
        .whenComplete(() => _zmlHookResponses.remove(requestId));
  }

  Future<Object?> _zmlRespond(Map<String, Object?> params) async {
    final requestId = params['requestId']?.toString() ?? '';
    final completer = _zmlHookResponses.remove(requestId);
    if (completer != null && !completer.isCompleted) {
      completer.complete(params['result']);
    }
    return {'ok': true};
  }

  Future<Object?> _zmlInvoke(Map<String, Object?> params) async {
    final appId = (params['appId'] as num?)?.toInt();
    if (appId == null || appId == 0) {
      throw const CommandFailure('usage', 'appId is required');
    }
    final method = params['method']?.toString() ?? '';
    if (method.isEmpty) {
      throw const CommandFailure('usage', 'method is required');
    }
    final arguments = (params['arguments'] as List?) ?? const [];
    return _manager.invokeZeppOsZml(appId, method, arguments);
  }

  Map<String, Object?> _status() {
    final current = _state.currentDevice;
    final storage = _state.systemInfo?.storageInfo;
    return {
      'connected': _state.protocolState == ProtocolState.ready,
      'protocolState': _state.protocolState.name,
      if (current != null) 'device': _deviceJson(current),
      if (_state.battery != null) 'battery': _state.battery!.capacity,
      if (storage != null)
        'storage': {
          'totalBytes': storage.total,
          'freeBytes': storage.total - storage.used,
          'usedBytes': storage.used,
        },
      if (_state.error != null) 'error': _state.error,
    };
  }

  Map<String, Object?> _externalRecord(DeviceRecord device) => {
    ...device.toJson(),
    'codename': device.externalCodename,
  };

  Map<String, Object?> _deviceStateJson(DeviceManagerState state) => {
    if (state.currentDevice != null)
      'currentDevice': _externalRecord(state.currentDevice!),
    'pairedDevices': state.pairedDevices.map(_externalRecord).toList(),
    'scannedDevices': state.scannedDevices
        .map((item) => item.toJson())
        .toList(),
    'scanning': state.scanning,
    'connecting': state.connecting,
    if (state.connectionTargetAddr != null)
      'connectionTargetAddr': state.connectionTargetAddr,
    if (state.connectionTargetName != null)
      'connectionTargetName': state.connectionTargetName,
    if (state.connectionPhase != null)
      'connectionPhase': state.connectionPhase!.name,
    'connectStatus': state.connectStatus,
    'protocolState': state.protocolState.name,
    if (state.battery != null) 'battery': state.battery!.toJson(),
    if (state.health != null) 'health': state.health!.toJson(),
    if (state.systemInfo != null) 'systemInfo': state.systemInfo!.toJson(),
    'apps': state.apps.map((item) => item.toJson()).toList(),
    'appsLoaded': state.appsLoaded,
    'watchfacesLoaded': state.watchfacesLoaded,
    'watchfaces': state.watchfaces.map((item) => item.toJson()).toList(),
    'xiaoAiActive': state.xiaoAiActive,
    'xiaoAiFrameCount': state.xiaoAiFrameCount,
    'xiaoAiCapabilities': state.xiaoAiCapabilities,
    'findingWearable': state.findingWearable,
    'findingXiaomiWearable': state.findingWearable,
    'uploadBytesPerSecond': state.uploadBytesPerSecond,
    'downloadBytesPerSecond': state.downloadBytesPerSecond,
    if (state.error != null) 'error': state.error,
  };

  Future<Object?> _connect(String? requestedAddress) async {
    final paired = _state.pairedDevices;
    if (paired.isEmpty) {
      throw const CommandFailure('no_device', 'No paired devices found');
    }
    final target = requestedAddress == null || requestedAddress.isEmpty
        ? paired.first
        : paired
              .where(
                (device) => deviceAddressEquals(device.addr, requestedAddress),
              )
              .firstOrNull;
    if (target == null) {
      throw CommandFailure(
        'no_device',
        'Paired device not found: $requestedAddress',
      );
    }
    if (_state.protocolState == ProtocolState.ready &&
        deviceAddressEquals(_state.currentDevice?.addr, target.addr)) {
      return _deviceJson(target);
    }
    final authKey = target.authkey ?? '';
    if (authKey.isEmpty && target.profile.kind != DeviceKind.oplus) {
      throw CommandFailure(
        'connection',
        'Device has no authentication key: ${target.addr}',
      );
    }
    _events.add(CommandEvent('connecting', data: _deviceJson(target)));
    await _manager.connect(
      target.addr,
      target.name,
      authKey,
      kind: target.kind,
      connectType: target.connectType,
    );
    if (_state.protocolState != ProtocolState.ready) {
      final reason = _state.error;
      throw CommandFailure(
        'connection',
        reason == null || reason.isEmpty
            ? 'Device did not become ready: ${target.addr}'
            : 'Failed to connect ${target.addr}: $reason',
      );
    }
    _events.add(CommandEvent('connected', data: _deviceJson(target)));
    return _deviceJson(_state.currentDevice ?? target);
  }

  Future<Object?> _disconnect(String? address) async {
    final disconnectedActiveDevice =
        address == null ||
        deviceAddressEquals(address, _state.currentDevice?.addr);
    await _manager.disconnect(address);
    if (disconnectedActiveDevice) {
      _events.add(const CommandEvent('disconnected'));
    }
    return const {'disconnected': true};
  }

  Future<Object?> _cancelConnect() async {
    await _manager.cancelConnect();
    return const {'cancelled': true};
  }

  Future<Object?> _scan(Map<String, Object?> params) async {
    final seconds = int.tryParse(params['timeout']?.toString() ?? '') ?? 10;
    final connectType = switch (params['connectType']?.toString()) {
      'spp' => ConnectType.spp,
      _ => ConnectType.ble,
    };
    await _manager.startBluetoothScan(connectType: connectType);
    await Future<void>.delayed(Duration(seconds: seconds.clamp(1, 15)));
    await _manager.stopBluetoothScan();
    return _state.scannedDevices
        .map(
          (device) => {
            'name': device.name,
            'address': device.addr,
            'connectType': device.connectType,
            if (device.kind case final kind?) 'kind': kind.name,
          },
        )
        .toList(growable: false);
  }

  Future<Object?> _scanStart(Map<String, Object?> params) async {
    final connectType = switch (params['connectType']?.toString()) {
      'spp' => ConnectType.spp,
      _ => ConnectType.ble,
    };
    await _manager.startBluetoothScan(connectType: connectType);
    return {'scanning': _state.scanning};
  }

  Future<Object?> _scanStop() async {
    await _manager.stopBluetoothScan();
    return _deviceStateJson(_state);
  }

  Future<Object?> _removeDevice(String? address) async {
    if (address == null || address.isEmpty) {
      throw const CommandFailure('usage', 'Missing device address');
    }
    await _manager.removeDevice(address);
    return _deviceStateJson(_state);
  }

  Future<Object?> _importDevice(Map<String, Object?> params) async {
    final raw = params['device'];
    if (raw is! Map) {
      throw const CommandFailure('usage', 'Missing device payload');
    }
    await _manager.importSharedDevice(
      DeviceRecord.fromJson(raw.cast<String, dynamic>()),
    );
    return _deviceStateJson(_state);
  }

  Future<Object?> _deviceInfo() async {
    await _ensureConnected(null);
    await _manager.refreshDeviceData();
    final device = _state.currentDevice;
    final info = _state.systemInfo;
    final battery = _state.battery;
    final storage = info?.storageInfo;
    return {
      'connected': _state.protocolState == ProtocolState.ready,
      'protocolState': _state.protocolState.name,
      if (device != null)
        'device': {
          'name': device.name,
          'address': device.addr,
          if (device.authkey != null) 'authKey': device.authkey,
          'connectionType': device.connectType,
          if (device.externalCodename case final code?) 'codename': code,
          if (device.kind case final kind?) 'kind': kind.name,
        },
      if (battery != null) 'battery': battery.capacity,
      if (storage != null)
        'storage': {
          'totalBytes': storage.total,
          'freeBytes': storage.total - storage.used,
          'usedBytes': storage.used,
        },
      if (info != null)
        'system': {
          'model': info.model,
          'imei': info.imei,
          'firmwareVersion': info.firmwareVersion,
          'serialNumber': info.serialNumber,
        },
    };
  }

  Future<Object?> _pullDeviceLogs([
    Map<String, Object?> params = const {},
  ]) async {
    final operationId = params['operationId']?.toString();
    final localOperation = _localLogCancellations.containsKey(operationId)
        ? operationId
        : null;
    if (_localLogCancellations[localOperation] == true) {
      throw const CommandFailure('cancelled', 'Device log export cancelled');
    }
    final deviceId = params['deviceId'] ?? _state.currentDevice?.addr;
    _events.add(
      CommandEvent(
        'device.logs.progress',
        data: {
          'stage': 'preparing',
          if (operationId != null) 'operationId': operationId,
          if (deviceId != null) 'deviceId': deviceId,
        },
      ),
    );
    DateTime? lastLogProgressAt;
    DeviceLogPullResult pulled;
    _activeLocalLogOperation = localOperation;
    try {
      pulled = await _manager.pullDeviceLogs(
        onStage: (stage) => _events.add(
          CommandEvent(
            'device.logs.progress',
            data: {
              'stage': stage,
              if (operationId != null) 'operationId': operationId,
              if (deviceId != null) 'deviceId': deviceId,
            },
          ),
        ),
        onDetailedProgress: (value) {
          final now = DateTime.now();
          if (lastLogProgressAt != null &&
              now.difference(lastLogProgressAt!) <
                  const Duration(milliseconds: 100) &&
              value.progress < 1) {
            return;
          }
          lastLogProgressAt = now;
          _events.add(
            CommandEvent(
              'device.logs.progress',
              data: {
                'stage': 'transferring',
                'progress': value.progress,
                'fileName': value.fileName,
                'channel': value.channel,
                'currentPart': value.currentPart,
                'totalParts': value.totalParts,
                if (operationId != null) 'operationId': operationId,
                if (deviceId != null) 'deviceId': deviceId,
              },
            ),
          );
        },
      );
    } catch (error) {
      _events.add(
        CommandEvent(
          'device.logs.progress',
          data: {
            'stage': 'failed',
            'message': error.toString(),
            if (operationId != null) 'operationId': operationId,
            if (deviceId != null) 'deviceId': deviceId,
          },
        ),
      );
      rethrow;
    } finally {
      _activeLocalLogOperation = null;
    }
    if (_localLogCancellations[localOperation] == true) {
      throw const CommandFailure('cancelled', 'Device log export cancelled');
    }
    final sourceName = pulled.fileName.trim();
    final safeName = sourceName
        .split(RegExp(r'[/\\]'))
        .last
        // Keep valid Unicode names readable while removing path separators,
        // control characters, and platform-reserved filename characters.
        .replaceAll(RegExp(r'[\x00-\x1F<>:"/\\|?*]'), '_')
        .trim()
        .replaceFirst(RegExp(r'[. ]+$'), '');
    final now = DateTime.now();
    final stamp =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-'
        '${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}${now.second.toString().padLeft(2, '0')}';
    final rawCodename =
        params['codename']?.toString() ??
        _state.currentDevice?.codename ??
        _state.currentDevice?.name ??
        '';
    final codename = rawCodename
        .trim()
        .replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_')
        .replaceFirst(RegExp(r'[. ]+$'), '');
    final name =
        'device-${codename.isEmpty ? 'unknown' : codename}-$stamp-'
        '${safeName.isEmpty ? 'logs.tar.gz' : safeName}';

    final currentLog = extractCurrentDeviceLog(pulled.data);
    final currentLogName =
        '${name.replaceFirst(RegExp(r'(?:\.tar\.gz|\.tgz|\.zip)$'), '')}-tmp.log';
    _events.add(
      CommandEvent(
        'device.logs.progress',
        data: {
          'stage': 'completed',
          'progress': 1.0,
          'fileName': name,
          'bytesDone': pulled.data.length,
          'bytesTotal': pulled.data.length,
          if (operationId != null) 'operationId': operationId,
          if (deviceId != null) 'deviceId': deviceId,
        },
      ),
    );
    return {
      'name': name,
      'size': pulled.data.length,
      'stored': false,
      if (currentLog != null) 'currentLogName': currentLogName,
      if (currentLog != null)
        'currentLogBytes': currentLog.toList(growable: false),
      'bytes': pulled.data.toList(growable: false),
    };
  }

  Future<Object?> _cancelDeviceLogPull(Map<String, Object?> params) async {
    final operation = params['operationId']?.toString();
    if (operation != null) {
      if (!_localLogCancellations.containsKey(operation)) {
        return const {'cancelled': false};
      }
      _localLogCancellations[operation] = true;
      if (_activeLocalLogOperation != operation) {
        return const {'cancelled': true};
      }
    }
    await _manager.cancelDeviceLogPull();
    return const {'cancelled': true};
  }

  Future<Object?> _refreshBattery() async {
    await _ensureConnected(null);
    await _manager.refreshBattery();
    return _deviceStateJson(_state);
  }

  Future<Object?> _refreshDeviceData() async {
    await _ensureConnected(null);
    await _manager.refreshDeviceData();
    return _deviceStateJson(_state);
  }

  Future<Object?> _refreshSystem() async {
    await _ensureConnected(null);
    await _manager.fetchSystemInfo();
    return _deviceStateJson(_state);
  }

  Future<Object?> _refreshStorage() async {
    await _ensureConnected(null);
    await _manager.fetchStorageInfo();
    return _deviceStateJson(_state);
  }

  Future<Object?> _syncTime() async {
    await _ensureConnected(null);
    await _manager.syncTime();
    return const {'synced': true};
  }

  Future<Object?> _syncDevice() async {
    await _ensureConnected(null);
    await _manager.syncDevice();
    return _deviceStateJson(_state);
  }

  Future<Object?> _syncHealth() async {
    await _ensureConnected(null);
    final result = await _manager.syncHealth();
    return result.toJson();
  }

  Future<Object?> _restoreHealthActivityFiles(
    Map<String, Object?> params,
  ) async {
    final raw = params['files'];
    if (raw is! Map) {
      throw const FormatException('Health activity files are required');
    }
    final files = <String, Uint8List>{};
    for (final entry in raw.entries) {
      final path = entry.key.toString();
      final data = entry.value;
      if (data is! String || data.isEmpty) {
        throw const FormatException('Invalid health activity file');
      }
      files[path] = base64Decode(data);
    }
    if (files.isEmpty) {
      throw const FormatException('Health activity files are empty');
    }
    await HealthStore.restoreActivityFiles(files);
    return const {'restored': true};
  }

  Future<Object?> _replayXiaomiHealthSnapshot(
    Map<String, Object?> params,
  ) async {
    final deviceId = params['deviceId']?.toString();
    final rawFiles = params['files'];
    if (deviceId == null || deviceId.isEmpty || rawFiles is! List) {
      throw const FormatException('Invalid Xiaomi health snapshot replay');
    }
    final files = rawFiles
        .whereType<Map>()
        .map(
          (file) => XiaomiActivityRawFile(
            id: file['id']?.toString() ?? '',
            data: base64Decode(file['data']?.toString() ?? ''),
          ),
        )
        .where((file) => file.id.isNotEmpty && file.data.isNotEmpty)
        .toList(growable: false);
    if (files.isEmpty) {
      throw const FormatException('Xiaomi health snapshot has no files');
    }
    final value = await _manager.replayXiaomiHealthSnapshot(deviceId, files);
    return value.toJson();
  }

  Map<String, Object?> _cachedWeather() {
    final kind = _manager.currentDeviceKind;
    if (kind == null) return {'available': false};
    final weather = DeviceSyncPreferences.cachedWeatherFor(kind);
    final syncedAt = DeviceSyncPreferences.cachedWeatherSyncedAtFor(kind);
    return {
      'available': weather != null,
      if (weather != null) 'weather': weather.toJson(),
      if (syncedAt != null) 'syncedAt': syncedAt.toIso8601String(),
    };
  }

  Future<Object?> _phoneLocation() async {
    final lease = Object();
    try {
      final sessions = PhoneLocationSessions.instance;
      final nextPosition = sessions.positions.first;
      await sessions.acquire(lease);
      final position = await nextPosition.timeout(const Duration(seconds: 10));
      return {
        'latitude': position.latitude,
        'longitude': position.longitude,
        'accuracy': position.accuracy,
        'altitude': position.altitude,
        'timestamp': position.timestamp.toIso8601String(),
      };
    } finally {
      await PhoneLocationSessions.instance.release(lease);
    }
  }

  Future<Object?> _respondXiaomiWifi(Map<String, Object?> params) async {
    final deviceId = params['deviceId']?.toString().trim() ?? '';
    final ssid = params['ssid']?.toString() ?? '';
    final password = params['password']?.toString() ?? '';
    final authMode = (params['authMode'] as num?)?.toInt();
    final frequency = (params['frequency'] as num?)?.toInt();
    if (deviceId.isEmpty ||
        ssid.trim().isEmpty ||
        authMode == null ||
        frequency == null) {
      throw const CommandFailure('usage', 'Invalid Xiaomi Wi-Fi response');
    }
    await _manager.sendXiaomiWifiConfig(
      deviceId: deviceId,
      ssid: ssid,
      authMode: authMode,
      frequency: frequency,
      password: password,
      identity: params['identity']?.toString() ?? '',
    );
    return const {'sent': true};
  }

  Future<Object?> _uploadMusic(Map<String, Object?> params) async {
    await _ensureConnected(null);
    final bytes = Uint8List.fromList(
      (params['bytes'] as List? ?? const [])
          .whereType<num>()
          .map((value) => value.toInt())
          .toList(growable: false),
    );
    await _manager.uploadMusic(
      bytes,
      title: params['title']?.toString() ?? 'Unknown',
      artist: params['artist']?.toString() ?? 'Unknown',
      album: params['album']?.toString(),
      durationSecs:
          (params['duration'] as num?)?.toInt() ??
          (params['durationSecs'] as num?)?.toInt(),
      onProgress: (progress) =>
          _events.add(CommandEvent('progress', data: {'progress': progress})),
    );
    return const {'uploaded': true};
  }

  Future<Object?> _downloadRecordings() async {
    await _ensureConnected(null);
    final recordings = await _manager.downloadRecordings(
      onProgress: (completed, total, fileName) => _events.add(
        CommandEvent(
          'progress',
          data: {'completed': completed, 'total': total, 'fileName': fileName},
        ),
      ),
      onDetailedProgress: (value) => _events.add(
        CommandEvent(
          'progress',
          data: {
            'currentIndex': value.currentIndex,
            'totalFiles': value.totalFiles,
            'progress': value.progress,
            'fileName': value.fileName,
            'currentPart': value.currentPart,
            'totalParts': value.totalParts,
            if (value.bytesDone != null) 'bytesDone': value.bytesDone,
            if (value.bytesTotal != null) 'bytesTotal': value.bytesTotal,
          },
        ),
      ),
    );
    return recordings.map((recording) => recording.toJson()).toList();
  }

  Future<Object?> _cancelRecordingSync() async {
    await _manager.cancelRecordingSync();
    return const {'cancelled': true};
  }

  Future<Object?> _setFindingZeppOsDevice(bool finding) async {
    await _ensureConnected(null);
    await _manager.setFindingZeppOsDevice(finding);
    return {'finding': finding};
  }

  Future<Object?> _setFindingPhone(bool finding) async {
    await _ensureConnected(null);
    await _manager.setFindingPhone(finding);
    if (!finding) await PhoneFinder.setFinding(false);
    return {'finding': finding};
  }

  Future<Object?> _getXiaomiAppLayout() async {
    await _ensureConnected(null);
    final layout = await _manager.loadXiaomiAppLayout();
    return {
      if (layout.hasLayout()) 'layout': layout.layout.value,
      if (layout.hasSupportLayouts()) 'supportLayouts': layout.supportLayouts,
    };
  }

  Future<Object?> _oplusSettings(
    Map<String, Object?> params,
    bool write,
  ) async {
    await _ensureConnected(null);
    final setting = params['setting'];
    if (setting is! String ||
        !const [
          'controlCenter',
          'quickCenter',
          'musicControl',
        ].contains(setting)) {
      throw const CommandFailure('invalid_argument', 'Unknown OPlus setting');
    }
    final update = write ? params['value'] : null;
    if (write &&
        (update is! Map ||
            (setting == 'musicControl'
                ? update['enabled'] is! bool
                : update['items'] is! List))) {
      throw const CommandFailure(
        'invalid_argument',
        'Setting value is required',
      );
    }
    if (update is Map &&
        setting != 'musicControl' &&
        (update['items'] as List).any(
          (item) => item is! Map || item['id'] is! int || item['state'] is! int,
        )) {
      throw const CommandFailure('invalid_argument', 'Invalid setting entries');
    }
    return _manager.oplusSettings(
      setting,
      (update as Map?)?.cast<String, Object?>(),
    );
  }

  Future<Object?> _setXiaomiAppLayout(Map<String, Object?> params) async {
    await _ensureConnected(null);
    final value = (params['layout'] as num?)?.toInt();
    final layout = value == null
        ? null
        : pb_system.AppLayout_Layout.valueOf(value);
    if (layout == null) {
      throw const CommandFailure('invalid_argument', 'layout is required');
    }
    await _manager.setXiaomiAppLayout(layout);
    return {'layout': layout.value};
  }

  Future<Object?> _setFindingWearable(bool finding) async {
    await _ensureConnected(null);
    await _manager.setFindingWearable(finding);
    return {'finding': finding};
  }

  int _appSideId(Map<String, Object?> params) {
    final id = (params['appId'] as num?)?.toInt();
    if (id == null) {
      throw const CommandFailure('invalid_argument', 'appId is required');
    }
    return id;
  }

  Uint8List _appSidePayload(Map<String, Object?> params) {
    final raw = params['payload'];
    if (raw is! List) {
      throw const CommandFailure('invalid_argument', 'payload is required');
    }
    return Uint8List.fromList(
      raw.map((value) => (value as num).toInt()).toList(),
    );
  }

  Future<Object?> _appSideSessions() async {
    final sessions = await _manager.zeppOsAppSideSessions();
    return sessions
        .map(
          (session) => {
            'appId': session.appId,
            'version': session.version,
            'port1': session.port1,
            'port2': session.port2,
            'extra': session.extra,
            'watchSessionOpen': session.watchSessionOpen,
          },
        )
        .toList(growable: false);
  }

  Future<Object?> _appSideEvents(Map<String, Object?> params) async {
    final events = await _manager.zeppOsAppSideEvents(_appSideId(params));
    return events
        .map(
          (event) => {
            'timestamp': event.timestamp.toIso8601String(),
            'type': event.type,
            'message': event.message,
            if (event.direction != null) 'direction': event.direction,
            if (event.source != null) 'source': event.source,
            if (event.payload != null)
              'payload': event.payload!.toList(growable: false),
          },
        )
        .toList(growable: false);
  }

  Future<Object?> _appSideEventsClear(Map<String, Object?> params) async {
    final id = _appSideId(params);
    await _manager.clearZeppOsAppSideEvents(id);
    return {'appId': id, 'cleared': true};
  }

  Future<Object?> _appSideStart(Map<String, Object?> params) async {
    await WasmCompatibility.shared.ensureAllowed(interactive: true);
    await _ensureConnected(null);
    final id = _appSideId(params);
    await _manager.startZeppOsAppSide(id);
    return {'appId': id, 'running': true};
  }

  Future<Object?> _appSideStop(Map<String, Object?> params) async {
    await _ensureConnected(null);
    final id = _appSideId(params);
    await _manager.stopZeppOsAppSide(id);
    return {'appId': id, 'running': false};
  }

  Future<Object?> _appSideMessage(
    Map<String, Object?> params, {
    required bool inject,
  }) async {
    await _ensureConnected(null);
    final id = _appSideId(params);
    final payload = _appSidePayload(params);
    if (inject) {
      await _manager.injectZeppOsAppSideMessage(id, payload);
    } else {
      await _manager.sendZeppOsAppSideMessage(id, payload);
    }
    return {'appId': id, 'bytes': payload.length};
  }

  Future<Object?> _sendXiaoAiReply(String? text, String? recognizedText) async {
    await _ensureConnected(null);
    if (text == null || text.trim().isEmpty) {
      throw const CommandFailure('invalid_argument', 'Reply cannot be empty');
    }
    if (recognizedText == null || recognizedText.trim().isEmpty) {
      throw const CommandFailure(
        'invalid_argument',
        'Recognition cannot be empty',
      );
    }
    await _manager.sendXiaoAiReply(text, recognizedText: recognizedText);
    return const {'sent': true};
  }

  Future<Object?> _setXiaoAiContinuousCapture(bool enabled) async {
    await _ensureConnected(null);
    await _manager.setXiaoAiContinuousCapture(enabled);
    return {'enabled': enabled};
  }

  Future<Object?> _setXiaoAiEndpoint(int? endpoint) async {
    await _ensureConnected(null);
    if (endpoint == null) {
      throw const CommandFailure('invalid_argument', 'Endpoint is required');
    }
    await _manager.setXiaoAiEndpoint(endpoint);
    return {'endpoint': endpoint};
  }

  Future<Object?> _listApps() async {
    await _ensureConnected(null);
    await _manager.fetchApps();
    return _state.apps
        .map(
          (app) => {
            'packageName': app.packageName,
            'name': app.appName,
            'versionCode': app.versionCode,
            'canRemove': app.canRemove,
          },
        )
        .toList(growable: false);
  }

  Future<Object?> _listXiaomiAppOrder() async {
    await _ensureConnected(null);
    final apps = await _manager.loadXiaomiAppOrder();
    return apps
        .map(
          (app) => {
            'packageName': app.packageName,
            'name': app.appName,
            'versionCode': app.versionCode,
            'canRemove': app.canRemove,
          },
        )
        .toList(growable: false);
  }

  Future<Object?> _setXiaomiAppOrder(Map<String, Object?> params) async {
    await _ensureConnected(null);
    final rows = params['apps'];
    if (rows is! List) {
      throw const CommandFailure('invalid_argument', 'apps is required');
    }
    final apps = rows
        .whereType<Map>()
        .map(
          (row) => AppInfo(
            packageName: row['packageName']?.toString() ?? '',
            appName: (row['appName'] ?? row['name'])?.toString() ?? '',
            versionCode: (row['versionCode'] as num?)?.toInt() ?? 0,
            canRemove: row['canRemove'] as bool? ?? false,
          ),
        )
        .where((app) => app.packageName.isNotEmpty)
        .toList(growable: false);
    await _manager.setXiaomiAppOrder(apps);
    return {'count': apps.length};
  }

  Future<Object?> _listXiaomiAlarms() async {
    await _ensureConnected(null);
    final alarms = await _manager.loadXiaomiAlarms();
    return alarms.map((alarm) => alarm.toJson()).toList(growable: false);
  }

  Future<Object?> _addXiaomiAlarm(Map<String, Object?> params) async {
    await _ensureConnected(null);
    await _manager.addXiaomiAlarm(XiaomiAlarm.fromJson(params));
    return const {'saved': true};
  }

  Future<Object?> _updateXiaomiAlarm(Map<String, Object?> params) async {
    await _ensureConnected(null);
    await _manager.updateXiaomiAlarm(XiaomiAlarm.fromJson(params));
    return const {'saved': true};
  }

  Future<Object?> _removeXiaomiAlarm(Map<String, Object?> params) async {
    await _ensureConnected(null);
    final id = (params['id'] as num?)?.toInt();
    if (id == null) {
      throw const CommandFailure('invalid_argument', 'id is required');
    }
    await _manager.removeXiaomiAlarm(id);
    return {'removed': id};
  }

  Future<Object?> _setXiaomiAlarmEnabled(Map<String, Object?> params) async {
    await _ensureConnected(null);
    final id = (params['id'] as num?)?.toInt();
    if (id == null) {
      throw const CommandFailure('invalid_argument', 'id is required');
    }
    final enabled = params['enabled'] == true;
    await _manager.setXiaomiAlarmEnabled(id, enabled);
    return {'id': id, 'enabled': enabled};
  }

  Future<Object?> _syncWeather(Map<String, Object?> params) async {
    await _ensureConnected(null);
    await _manager.syncWeather(DeviceWeatherData.fromJson(params));
    return const {'synced': true};
  }

  Future<Object?> _listWatchfaces() async {
    await _ensureConnected(null);
    await _manager.fetchWatchfaces();
    return _state.watchfaces
        .map(
          (face) => {
            'id': face.id,
            'name': face.name,
            'current': face.isCurrent,
            'canRemove': face.canRemove,
          },
        )
        .toList(growable: false);
  }

  Future<Object?> _uninstallApp(String? packageName) async {
    await _ensureConnected(null);
    await _manager.fetchApps();
    final app = _state.apps
        .where((candidate) => candidate.packageName == packageName)
        .firstOrNull;
    if (app == null) {
      throw CommandFailure('not_found', 'App not found: $packageName');
    }
    await _manager.uninstallApp(app);
    for (var attempt = 0; attempt < 10; attempt += 1) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      await _manager.fetchApps();
      if (_state.apps.every(
        (candidate) => candidate.packageName != packageName,
      )) {
        return {'removed': packageName};
      }
    }
    throw CommandFailure(
      'operation_failed',
      'App is still installed after removal request: $packageName',
    );
  }

  Future<Object?> _launchApp(String? packageName, {String page = ''}) async {
    await _ensureConnected(null);
    await _manager.fetchApps();
    final app = _state.apps
        .where((candidate) => candidate.packageName == packageName)
        .firstOrNull;
    if (app == null) {
      throw CommandFailure('not_found', 'App not found: $packageName');
    }
    await _manager.openApp(app, page: page);
    return {'launched': packageName, if (page.isNotEmpty) 'page': page};
  }

  Future<Object?> _removeWatchface(String? id) async {
    final face = await _watchface(id);
    await _manager.uninstallWatchface(face);
    return {'removed': id};
  }

  Future<Object?> _setWatchface(String? id) async {
    final face = await _watchface(id);
    await _manager.setWatchface(face);
    return {'current': id};
  }

  Future<WatchfaceInfo> _watchface(String? id) async {
    await _ensureConnected(null);
    await _manager.fetchWatchfaces();
    final face = _state.watchfaces
        .where((candidate) => candidate.id == id)
        .firstOrNull;
    if (face == null) {
      throw CommandFailure('not_found', 'Watchface not found: $id');
    }
    return face;
  }

  static const _settingKeys = <String>{
    'auto_reconnect',
    'auto_reconnect_on_disconnect',
    'auto_install',
    'disable_auto_clean',
    'community_source',
    'github_cdn',
    'bandbbs_load_previews',
    'bandbbs_show_all_categories',
    'check_update_on_launch',
    removeBondBeforeSppSettingKey,
    realtimeActivityNotificationSettingKey,
  };

  Map<String, Object?> _settingsList() => {
    for (final key in _settingKeys) key: _readSetting(key),
  };

  Object? _settingsGet(String? key) {
    _validateSettingKey(key);
    return {'key': key, 'value': _readSetting(key!)};
  }

  Future<Object?> _settingsSet(Map<String, Object?> params) async {
    final key = params['key']?.toString();
    _validateSettingKey(key);
    final raw = params['value'];
    final prefs = SharedPrefsService.instance;
    if (raw == null) {
      await prefs.remove(key!);
    } else if (raw is bool) {
      await prefs.setBool(key!, raw);
    } else if (raw is int) {
      await prefs.setInt(key!, raw);
    } else {
      await prefs.setString(key!, raw.toString());
    }
    container.invalidate(appSettingsProvider);
    return {'key': key, 'value': _readSetting(key)};
  }

  void _validateSettingKey(String? key) {
    if (key == null || !_settingKeys.contains(key)) {
      throw CommandFailure('usage', 'Unsupported setting key: $key');
    }
  }

  Object? _readSetting(String key) {
    final prefs = SharedPrefsService.instance;
    return switch (key) {
      'auto_reconnect' ||
      'auto_reconnect_on_disconnect' ||
      'auto_install' ||
      'disable_auto_clean' ||
      'bandbbs_load_previews' ||
      'bandbbs_show_all_categories' ||
      'check_update_on_launch' => prefs.getBool(key),
      removeBondBeforeSppSettingKey => prefs.getBool(key) ?? true,
      realtimeActivityNotificationSettingKey => prefs.getBool(key) ?? true,
      'community_source' || 'github_cdn' => prefs.getString(key),
      _ => null,
    };
  }

  Future<Object?> _installLocal(Map<String, Object?> params) async {
    final operationId = params['operationId']?.toString();
    final path = params['path']?.toString() ?? '';
    final rawBytes = params['bytes'];
    final memoryPayload = params['payloadMode'] == 'memory';
    final typeName = params['type']?.toString() ?? '';
    if (path.isEmpty && !memoryPayload) {
      throw const CommandFailure('usage', 'Missing resource payload');
    }
    if (kIsWeb && !memoryPayload) {
      throw const CommandFailure(
        'unsupported',
        'Web installs require an in-memory resource payload',
      );
    }
    final file = memoryPayload ? null : File(path);
    if (file != null && !await file.exists()) {
      throw CommandFailure('file', 'File not found: $path');
    }
    final Uint8List bytes;
    if (memoryPayload) {
      bytes = switch (rawBytes) {
        Uint8List value => value,
        List value => Uint8List.fromList(
          value.map((item) => (item as num).toInt()).toList(),
        ),
        _ => throw const CommandFailure(
          'usage',
          'Missing in-memory resource bytes',
        ),
      };
    } else {
      bytes = await file!.readAsBytes();
    }
    final fileName = params['fileName']?.toString().isNotEmpty == true
        ? params['fileName'].toString()
        : file!.uri.pathSegments.last;
    final installMode = ResourceInstallMode.values.firstWhere(
      (mode) => mode.name == params['installMode']?.toString(),
      orElse: () => ResourceInstallMode.automatic,
    );
    var installed = false;
    try {
      if (typeName == 'map') {
        _throwIfCancelled();
        await _ensureConnected(params['device']?.toString());
        _throwIfCancelled();
        await _manager.uploadZeppOsMap(
          bytes,
          fileName: fileName,
          onProgress: (progress) => _events.add(
            CommandEvent(
              'progress',
              data: {
                'progress': progress,
                'path': path,
                if (operationId != null) 'operationId': operationId,
              },
            ),
          ),
        );
        installed = true;
        _events.add(CommandEvent('completed', data: {'path': path}));
        return {'installed': true, 'path': path, 'type': 'map'};
      }
      if (typeName == 'music') {
        _throwIfCancelled();
        await _ensureConnected(params['device']?.toString());
        _throwIfCancelled();
        await _manager.uploadZeppOsMusic(
          bytes,
          fileName: fileName,
          title: params['title']?.toString() ?? '',
          artist: params['artist']?.toString() ?? '',
          onProgress: (progress) => _events.add(
            CommandEvent(
              'progress',
              data: {
                'progress': progress,
                'path': path,
                if (operationId != null) 'operationId': operationId,
              },
            ),
          ),
        );
        installed = true;
        _events.add(CommandEvent('completed', data: {'path': path}));
        return {'installed': true, 'path': path, 'type': 'music'};
      }
      final service = container.read(resourceInstallServiceProvider);
      final identifier = params['identifier']?.toString();
      final replaceWatchfaceId = params['replaceWatchfaceId']?.toString();
      if (replaceWatchfaceId != null &&
          (replaceWatchfaceId.isEmpty ||
              params['device']?.toString().isNotEmpty != true)) {
        throw const CommandFailure(
          'usage',
          'Watchface replacement requires an ID and target device',
        );
      }
      // The payload analyzer is the source of truth; the command's declared
      // type (e.g. quickapp) is only a fallback hint for undetectable files.
      final type =
          service.detectLocalInstallType(
            fileName,
            bytes,
            throwOnError: installMode != ResourceInstallMode.forceType,
          ) ??
          switch (typeName) {
            'auto' => null,
            'quickapp' || 'app' || 'miniprogram' => LocalDeviceInstallType.app,
            'watchface' => LocalDeviceInstallType.watchface,
            'firmware' => LocalDeviceInstallType.firmware,
            'canopus' || 'module' => LocalDeviceInstallType.canopus,
            'res_pack' || 'resPack' => LocalDeviceInstallType.resPack,
            _ => null,
          };
      if (type == null) {
        throw CommandFailure(
          'usage',
          'Unsupported or unrecognized install type: $typeName',
        );
      }
      _throwIfCancelled();
      await _ensureConnected(params['device']?.toString());
      _throwIfCancelled();
      void onProgress(double progress) => _events.add(
        CommandEvent(
          'progress',
          data: {
            'progress': progress,
            'path': path,
            if (operationId != null) 'operationId': operationId,
          },
        ),
      );
      final rawResource = params['resource'];
      ResourceRef? resource;
      if (rawResource case {'ref': final String key}) {
        try {
          resource = resourceRefFromKey(key);
        } on FormatException {
          // Older queue entries can omit the catalog reference.
        }
      }
      Map<String, Object?>? canopusResult;
      final selectedFile = rawResource is Map
          ? ((rawResource['files'] as List?) ?? const [])
                .whereType<Map>()
                .where((file) => file['id'] == params['file'])
                .firstOrNull
          : null;
      final requirements =
          (selectedFile?['canopus'] as Map?)?.cast<String, dynamic>() ??
          const <String, dynamic>{};
      switch (installMode) {
        case ResourceInstallMode.automatic:
          await service.installLocalPayload(
            type: type,
            fileName: fileName,
            bytes: bytes,
            deviceManager: _manager,
            onProgress: onProgress,
            onCanopusInstalled: (value) => canopusResult = value.toJson(),
            canopusRequirements: requirements,
            identifierOverride: identifier,
            resource: resource,
            replaceWatchfaceId: replaceWatchfaceId,
          );
        case ResourceInstallMode.forceType:
          await service.installForcedPayload(
            type: type,
            fileName: fileName,
            bytes: bytes,
            deviceManager: _manager,
            identifierOverride: identifier,
            replaceWatchfaceId: replaceWatchfaceId,
            onProgress: onProgress,
            onCanopusInstalled: (value) => canopusResult = value.toJson(),
            canopusRequirements: requirements,
          );
        case ResourceInstallMode.forcePlatform:
          final analysis = service.analyzePayload(
            fileName: fileName,
            bytes: bytes,
            hint: type,
            source: 'daemon-queue-force-platform',
          );
          if (analysis == null) {
            throw CommandFailure(
              'validation',
              'Unrecognized resource: $fileName',
            );
          }
          await service.installAnalyzedPayload(
            analysis: analysis,
            fileName: fileName,
            deviceManager: _manager,
            forcePlatform: true,
            resource: resource,
            identifierOverride: identifier,
            replaceWatchfaceId: replaceWatchfaceId,
            onProgress: onProgress,
            onCanopusInstalled: (value) => canopusResult = value.toJson(),
            canopusRequirements: requirements,
          );
      }
      installed = true;
      _events.add(CommandEvent('completed', data: {'path': path}));
      return {
        'installed': true,
        'path': path,
        'type': type.name,
        if (canopusResult != null) 'canopus': canopusResult,
      };
    } finally {
      if (installed &&
          params['deleteAfter'] == true &&
          file != null &&
          await file.exists()) {
        await ManagedTemporaryFiles.release(file.path);
        if (await file.exists()) await file.delete();
      }
    }
  }

  Future<Object?> _resourceList(Map<String, Object?> params) async {
    await _ensureAccountsRestored();
    final source = _source(params['source']?.toString());
    final catalog = _resourceCatalog(source);
    final type = _resourceType(params['type']?.toString(), required: false);
    final devices = params['devices'];
    final selectedDevices = devices is List
        ? devices.map((item) => item.toString()).toSet()
        : {
            if (params['device']?.toString().isNotEmpty == true)
              params['device'].toString(),
          };
    final page = await catalog.getPage(
      CommunityResourceQuery(
        page: int.tryParse(params['page']?.toString() ?? '') ?? 0,
        pageSize: int.tryParse(params['pageSize']?.toString() ?? '') ?? 30,
        query: params['query']?.toString() ?? '',
        sort: CommunitySortRule.values.firstWhere(
          (value) => value.name == params['sort']?.toString(),
          orElse: () => CommunitySortRule.time,
        ),
        type: type,
        hidePaid: params['hidePaid'] == true,
        hideForcePaid: params['hideForcePaid'] == true,
        selectedDevices: selectedDevices,
      ),
    );
    return {
      'page': page.page,
      'hasMore': page.hasMore,
      if (page.total != null) 'total': page.total,
      'items': page.items.map(_resourceJson).toList(growable: false),
    };
  }

  Future<Object?> _resourceDevices(Map<String, Object?> params) async {
    await _ensureAccountsRestored();
    final source = _source(params['source']?.toString());
    final catalog = _resourceCatalog(source);
    final devices = await catalog.getDevices();
    return devices
        .map(
          (device) => {
            'codename': device.codename,
            'name': device.name,
            'description': device.description,
          },
        )
        .toList(growable: false);
  }

  Future<Object?> _resourceProbe(Map<String, Object?> params) async {
    await _ensureAccountsRestored();
    final source = _source(params['source']?.toString());
    final catalog = _resourceCatalog(source);
    final raw = (params['file'] as Map).cast<String, Object?>();
    return catalog.probeDownloadSize(communityResourceFileFromJson(raw));
  }

  Future<Object?> _bandBbsCategories() async {
    await _ensureAccountsRestored();
    final catalog = container.read(
      localCommunityCatalogProviderForSource(CommunitySourceId.bandbbs),
    ) as BandBbsCatalog;
    final tree = await catalog.getCategoryTree();
    Map<String, Object?> encode(BandBbsCategoryNode node) => {
      'id': node.id,
      'title': node.title,
      'resourceCount': node.resourceCount,
      'children': node.children.map(encode).toList(growable: false),
    };
    return tree.map(encode).toList(growable: false);
  }

  Future<Object?> _bandBbsPublicationCategories() async {
    await _ensureAccountsRestored();
    final catalog = container.read(
      localCommunityCatalogProviderForSource(CommunitySourceId.bandbbs),
    ) as BandBbsCatalog;
    final tree = await catalog.getPublicationCategories();
    Map<String, Object?> encode(BandBbsCategoryNode node) => {
      'id': node.id,
      'title': node.title,
      'resourceCount': node.resourceCount,
      'children': node.children.map(encode).toList(growable: false),
    };
    return tree.map(encode).toList(growable: false);
  }

  Future<Object?> _huamiPublisher(Map<String, Object?> params) async {
    await _ensureAccountsRestored();
    final catalog = container.read(
      localCommunityCatalogProviderForSource(CommunitySourceId.huamiAppStore),
    ) as HuamiAppStoreCatalog;
    final resources = await catalog.getPublisherResources(
      publisherName: params['publisher']?.toString() ?? '',
    );
    return resources.map(communityResourceToJson).toList(growable: false);
  }

  Future<Object?> _resourceInfo(Map<String, Object?> params) async {
    await _ensureAccountsRestored();
    final ref = _resourceRef(params);
    final catalog = _resourceCatalog(ref.source);
    final detail = await catalog.getDetail(ref);
    _throwIfCancelled();
    return _resourceDetailJson(detail);
  }

  Future<Object?> _resourceDownload(
    Map<String, Object?> params, {
    required bool install,
  }) async {
    await _ensureAccountsRestored();
    final rawResource = params['resource'];
    final CommunityResourceDetail detail;
    final CommunityResourceFile file;
    final CommunityResourceCatalog catalog;

    if (rawResource is Map) {
      detail = communityResourceDetailFromJson(
        rawResource.cast<String, Object?>(),
      );
      final requestedFile = params['file']?.toString();
      final files = detail.files;
      if (files.isEmpty) {
        throw const CommandFailure('not_found', 'Resource has no files');
      }
      file = requestedFile == null
          ? files.first
          : files.firstWhere(
              (f) => f.id == requestedFile,
              orElse: () => throw const CommandFailure(
                'not_found',
                'Selected resource file no longer exists',
              ),
            );
      final ref = _resourceRef(params);
      catalog = _resourceCatalog(ref.source);
    } else {
      final ref = _resourceRef(params);
      catalog = _resourceCatalog(ref.source);
      detail = await catalog.getDetail(ref);
      if (detail.files.isEmpty) {
        throw CommandFailure(
          'not_found',
          'Resource has no downloadable files: ${ref.key}',
        );
      }
      final requestedFile = params['file']?.toString();
      file = requestedFile == null
          ? detail.files.first
          : detail.files.firstWhere(
              (candidate) => candidate.id == requestedFile,
              orElse: () => throw const CommandFailure(
                'not_found',
                'Selected resource file no longer exists',
              ),
            );
    }

    final service = container.read(resourceInstallServiceProvider);
    String? downloadError;
    final downloaded = await service.downloadResource(
      resource: detail,
      file: file,
      catalog: catalog,
      targetDevice: params['targetDevice']?.toString(),
      onUpdate: (status, progress, error) {
        if (error != null) downloadError = error;
        _events.add(
          CommandEvent(
            status.name,
            data: {
              'progress': progress,
              if (params['operationId'] != null)
                'operationId': params['operationId'],
              if (error != null) 'error': error,
            },
          ),
        );
      },
    );
    _throwIfCancelled();
    if (downloaded == null) {
      throw CommandFailure(
        'download',
        downloadError ?? 'Resource download failed',
      );
    }
    final payloadBytes =
        downloaded.bytes ?? await File(downloaded.path).readAsBytes();
    _throwIfCancelled();
    // The payload analyzer is the source of truth for the real install type;
    // the community listing labels (BandBBS prefixes) can be wrong.
    final detected =
        service
            .detectLocalInstallType(downloaded.fileName, payloadBytes)
            ?.name ??
        switch (detail.type) {
          CommunityResourceType.quickApp => 'app',
          CommunityResourceType.miniprogram => 'miniprogram',
          CommunityResourceType.watchface => 'watchface',
          CommunityResourceType.firmware => 'firmware',
          CommunityResourceType.canopus => 'canopus',
          CommunityResourceType.resPack => 'res_pack',
        };
    Map<String, Object?>? canopusResult;
    if (install) {
      await _ensureConnected(params['device']?.toString());
      _throwIfCancelled();
      await service.installLocalPayload(
        type: switch (detail.type) {
          CommunityResourceType.quickApp => LocalDeviceInstallType.app,
          CommunityResourceType.miniprogram => LocalDeviceInstallType.app,
          CommunityResourceType.watchface => LocalDeviceInstallType.watchface,
          CommunityResourceType.firmware => LocalDeviceInstallType.firmware,
          CommunityResourceType.canopus => LocalDeviceInstallType.canopus,
          CommunityResourceType.resPack => LocalDeviceInstallType.resPack,
        },
        fileName: downloaded.fileName,
        bytes: payloadBytes,
        deviceManager: _manager,
        canopusRequirements: file.canopus,
        onCanopusInstalled: (value) => canopusResult = value.toJson(),
        onProgress: (progress) =>
            _events.add(CommandEvent('progress', data: {'progress': progress})),
      );
    }
    return {
      'path': downloaded.path,
      'fileName': downloaded.fileName,
      'type': detected,
      'installed': install,
      if (canopusResult != null) 'canopus': canopusResult,
    };
  }

  CommunitySourceId _source(String? value) {
    final normalized = value ?? 'oronbox';
    if (normalized == 'amazfit' || normalized == 'huami') {
      return CommunitySourceId.huamiAppStore;
    }
    final source = communitySourceIdByName(normalized);
    if (source == null) {
      throw CommandFailure('usage', 'Unknown resource source: $normalized');
    }
    return source;
  }

  Future<List<Map<String, Object?>>> _resourceSources() async {
    final pluginProviders = await _pluginManager.providers();
    return [
      ...CommunitySourceId.values.map(
        (source) => {'id': source.storageKey, 'name': source.displayName},
      ),
      ...pluginProviders.map((provider) {
        final id = provider['id']?.toString() ?? '';
        final source = CommunitySourceId.plugin(id);
        return {
          'id': source.storageKey,
          'name': provider['name']?.toString() ?? id,
          'pluginId': provider['pluginId'],
        };
      }),
    ];
  }

  CommunityResourceCatalog _resourceCatalog(CommunitySourceId source) {
    if (source.isPlugin) {
      return PluginCommunityCatalog(manager: _pluginManager, sourceId: source);
    }
    return container.read(localCommunityCatalogProviderForSource(source));
  }

  CommunityResourceType? _resourceType(
    String? value, {
    required bool required,
  }) {
    if (value == null || value.isEmpty) {
      if (required) {
        throw const CommandFailure('usage', 'Missing resource type');
      }
      return null;
    }
    return switch (value) {
      'quickapp' => CommunityResourceType.quickApp,
      'miniprogram' => CommunityResourceType.miniprogram,
      'watchface' => CommunityResourceType.watchface,
      'firmware' => CommunityResourceType.firmware,
      'canopus' => CommunityResourceType.canopus,
      'res_pack' || 'resPack' => CommunityResourceType.resPack,
      _ => throw CommandFailure('usage', 'Unknown resource type: $value'),
    };
  }

  ResourceRef _resourceRef(Map<String, Object?> params) {
    final raw = params['ref']?.toString() ?? '';
    final separator = raw.indexOf(':');
    if (separator <= 0 || separator == raw.length - 1) {
      throw CommandFailure('usage', 'Resource ref must be <source>:<id>: $raw');
    }
    return ResourceRef(
      source: _source(raw.substring(0, separator)),
      id: raw.substring(separator + 1),
    );
  }

  Map<String, Object?> _resourceJson(CommunityResource resource) =>
      communityResourceToJson(resource);

  Map<String, Object?> _resourceDetailJson(CommunityResourceDetail detail) =>
      communityResourceDetailToJson(detail);

  Future<List<Map<String, Object?>>> _accountList() async {
    await Future.wait([
      _ensureAccountsRestored(),
      _restoreXiaomiAccountSession(),
      container.read(oplusAccountServiceProvider).restore(),
    ]);
    return [
      _accountStatus('xiaomi'),
      _accountStatus('amazfit'),
      _accountStatus('bandbbs'),
      _accountStatus('oplus'),
    ];
  }

  Future<Map<String, Object?>> _freshAccountStatus(String? provider) async {
    if (provider == 'bandbbs') await _ensureAccountsRestored();
    if (provider == 'xiaomi') await _restoreXiaomiAccountSession();
    if (provider == 'oplus') {
      await container.read(oplusAccountServiceProvider).restore();
    }
    return _accountStatus(provider);
  }

  Future<void> _ensureAccountsRestored() =>
      container.read(bandBbsAuthProvider.notifier).restoreCredentials();

  Future<void> _restoreXiaomiAccountSession() async {
    if (_xiaomiAccountSessionLoaded) return;
    _xiaomiAccountToken = await container
        .read(miAccountServiceProvider)
        .loadStoredToken();
    _xiaomiAccountSessionLoaded = true;
  }

  void _markXiaomiAccountSignedOut() {
    final hadSession = _xiaomiAccountToken?.isValid == true;
    _xiaomiAccountToken = null;
    _xiaomiAccountSessionLoaded = true;
    if (!hadSession) return;
    _events.add(
      CommandEvent(
        'account.state',
        data: {
          'state': _wireValue([
            _accountStatus('xiaomi'),
            _accountStatus('amazfit'),
            _accountStatus('bandbbs'),
            _accountStatus('oplus'),
          ]),
        },
      ),
    );
  }

  Future<List<MiCloudDevice>> _fetchXiaomiBoundDevices(
    MiAccountService service,
    MiAccountToken token,
  ) async {
    try {
      return await service.fetchBoundDevices(token: token);
    } on MiAccountSessionExpired catch (error) {
      if (token.passToken.isNotEmpty) {
        try {
          _log.info(
            'Xiaomi session expired, attempting refresh with passToken',
          );
          final refreshed = await service.refreshToken(token: token);
          await service.persistToken(refreshed);
          _xiaomiAccountToken = refreshed;
          _xiaomiAccountSessionLoaded = true;
          return await service.fetchBoundDevices(token: refreshed);
        } on MiAccountSessionExpired {
          // passToken refresh also expired, proceed to sign out
        } catch (refreshErr) {
          _log.warning('Xiaomi session refresh failed: $refreshErr');
        }
      }
      _log.warning('Xiaomi account session expired while fetching devices');
      _markXiaomiAccountSignedOut();
      throw CommandFailure(
        'xiaomi_account_session_expired',
        'Xiaomi account session expired; sign in again',
        details: {
          if (error.statusCode case final status?) 'statusCode': status,
        },
      );
    }
  }

  Map<String, Object?> _accountStatus(String? provider) {
    return switch (provider) {
      'oplus' => container.read(oplusAccountServiceProvider).status,
      'xiaomi' => {
        'provider': 'xiaomi',
        'signedIn': _xiaomiAccountToken?.isValid == true,
        if (_xiaomiAccountToken?.userId case final userId?
            when userId.isNotEmpty)
          'userId': userId,
        'syncedDevices': _state.pairedDevices.length,
      },
      'amazfit' || 'huami' => () {
        final account = container.read(huamiAuthProvider);
        return {
          'provider': 'amazfit',
          'signedIn': account.isSignedIn,
          if (account.username != null) 'username': account.username,
        };
      }(),
      'bandbbs' => () {
        final account = container.read(bandBbsAuthProvider);
        return {
          'provider': 'bandbbs',
          'signedIn': account.isSignedIn,
          if (account.username != null) 'username': account.username,
          if (account.userId != null) 'userId': account.userId,
          if (account.avatarUrl != null) 'avatarUrl': account.avatarUrl,
        };
      }(),
      _ => throw CommandFailure('usage', 'Unknown account provider: $provider'),
    };
  }

  Map<String, Object?> _accountCredentials(String? provider) {
    final normalized = provider == 'huami' ? 'amazfit' : provider;
    if (normalized != 'xiaomi' && normalized != 'amazfit') {
      throw CommandFailure(
        'usage',
        'Credentials are not supported for provider: $provider',
      );
    }
    final prefs = SharedPrefsService.instance;
    final prefix = normalized == 'xiaomi' ? 'mi_account' : 'huami_account';
    final remember = prefs.getBool('$prefix.remember_credentials') ?? false;
    return {
      'provider': normalized,
      'remember': remember,
      if (remember) 'username': prefs.getString('$prefix.username') ?? '',
      if (remember) 'password': prefs.getString('$prefix.password') ?? '',
      if (normalized == 'xiaomi')
        'userId': prefs.getString('mi_account.user_id') ?? '',
    };
  }

  Future<Object?> _setAccountCredentials(Map<String, Object?> params) async {
    final provider = params['provider']?.toString();
    final normalized = provider == 'huami' ? 'amazfit' : provider;
    if (normalized != 'xiaomi' && normalized != 'amazfit') {
      throw CommandFailure(
        'usage',
        'Credentials are not supported for provider: $provider',
      );
    }
    final prefs = SharedPrefsService.instance;
    final prefix = normalized == 'xiaomi' ? 'mi_account' : 'huami_account';
    final remember = params['remember'] == true;
    await prefs.setBool('$prefix.remember_credentials', remember);
    if (normalized == 'xiaomi' &&
        params['userId']?.toString().isNotEmpty == true) {
      await prefs.setString('mi_account.user_id', params['userId'].toString());
    }
    if (!remember) {
      await prefs.remove('$prefix.username');
      await prefs.remove('$prefix.password');
    } else {
      await prefs.setString(
        '$prefix.username',
        params['username']?.toString() ?? '',
      );
      await prefs.setString(
        '$prefix.password',
        params['password']?.toString() ?? '',
      );
    }
    return _accountCredentials(normalized);
  }

  Future<Object?> _accountLogin(Map<String, Object?> params) async {
    final provider = params['provider']?.toString();
    final username = params['username']?.toString() ?? '';
    final password = params['password']?.toString() ?? '';
    switch (provider) {
      case 'oplus':
        final status = await container
            .read(oplusAccountServiceProvider)
            .startLogin();
        return status;
      case 'amazfit':
      case 'huami':
        if (username.isEmpty || password.isEmpty) {
          throw const CommandFailure(
            'usage',
            'Amazfit username and password are required',
          );
        }
        await container
            .read(huamiAuthProvider.notifier)
            .login(username: username, password: password);
        return _accountStatus('amazfit');
      case 'xiaomi':
        final regionTag = params['region']?.toString();
        final region = MiAccountRegion.fromTag(regionTag);
        final service = container.read(miAccountServiceProvider);
        await _restoreXiaomiAccountSession();
        final currentToken = _xiaomiAccountToken;

        final prefs = SharedPrefsService.instance;
        final savedUsername =
            prefs.getString('mi_account.username')?.trim() ?? '';
        final isSameUser =
            currentToken != null &&
            (username.isEmpty ||
                savedUsername.isEmpty ||
                username == savedUsername ||
                username == currentToken.userId);

        if (currentToken != null &&
            currentToken.isValid &&
            currentToken.region == region &&
            isSameUser) {
          return {
            'provider': 'xiaomi',
            'signedIn': true,
            'userId': currentToken.userId,
          };
        }

        if (username.isEmpty || password.isEmpty) {
          throw const CommandFailure(
            'usage',
            'Xiaomi username and password are required',
          );
        }
        late final MiAccountToken token;
        try {
          token = await service.login(
            username: username,
            password: password,
            region: region,
          );
        } on MiAccountTwoFactorRequired catch (error) {
          throw CommandFailure(
            'two_factor_required',
            'Xiaomi account requires two-factor verification',
            details: {
              'url': error.url,
              'deviceId': error.deviceId,
              'region': region.tag,
            },
          );
        }
        await service.persistToken(token);
        _xiaomiAccountToken = token;
        _xiaomiAccountSessionLoaded = true;
        return {'provider': 'xiaomi', 'signedIn': true, 'userId': token.userId};
      case 'bandbbs':
        await container.read(bandBbsAuthProvider.notifier).startLogin();
        return const {'provider': 'bandbbs', 'authorizationStarted': true};
      default:
        throw CommandFailure('usage', 'Unknown account provider: $provider');
    }
  }

  Future<Object?> _completeXiaomiLogin(Map<String, Object?> params) async {
    final service = container.read(miAccountServiceProvider);
    final regionTag = params['region']?.toString();
    final region = MiAccountRegion.fromTag(regionTag);
    final token = await service.completeTwoFactorLogin(
      challenge: MiAccountTwoFactorRequired(
        url: params['url']?.toString() ?? '',
        deviceId: params['deviceId']?.toString() ?? '',
      ),
      cookieHeader: params['cookieHeader']?.toString() ?? '',
      region: region,
    );
    await service.persistToken(token);
    _xiaomiAccountToken = token;
    _xiaomiAccountSessionLoaded = true;
    return {'provider': 'xiaomi', 'signedIn': true, 'userId': token.userId};
  }

  Future<Object?> _completeOPlusLogin(Map<String, Object?> params) async {
    final response = params['loginResponse'];
    final attempt = params['attemptId'];
    if (response is! Map || attempt is! String || attempt.isEmpty) {
      throw const CommandFailure('usage', 'Invalid OPlus login completion');
    }
    await container
        .read(oplusAccountServiceProvider)
        .completeLogin(attempt, response.cast<String, Object?>());
    return _accountStatus('oplus');
  }

  Future<Object?> _importAccountDevices(String? provider) async {
    if (provider == 'oplus') return _importOPlusDevices();
    if (provider != 'xiaomi') {
      throw const CommandFailure('usage', 'Unsupported device import provider');
    }
    await _restoreXiaomiAccountSession();
    final token = _xiaomiAccountToken;
    if (token == null) {
      throw const CommandFailure(
        'xiaomi_account_session_expired',
        'Xiaomi account session expired',
      );
    }
    final devices = await _fetchXiaomiBoundDevices(
      container.read(miAccountServiceProvider),
      token,
    );
    final imported = await _manager.importMiCloudDevices(devices);
    return {
      'provider': 'xiaomi',
      'signedIn': true,
      'userId': _xiaomiAccountToken?.userId ?? token.userId,
      'importedDevices': imported,
    };
  }

  Future<Map<String, Object?>> _importOPlusDevices() async {
    final service = container.read(oplusAccountServiceProvider);
    await service.businessAuthorization();
    final isCurrent = service.accountGuard();
    final userId = service.status['userId'] as String;
    try {
      final devices = await container
          .read(oplusHealthCloudClientProvider)
          .devices();
      if (!isCurrent()) {
        throw const CommandFailure('cancelled', 'Account changed');
      }
      final committed = await const OPlusDeviceStore().replace(
        userId,
        devices,
        isCurrent: isCurrent,
      );
      if (!committed || !isCurrent()) {
        throw const CommandFailure('cancelled', 'Account changed');
      }
      final imported = await _manager.importOPlusCloudDevices(
        devices,
        isCurrent: isCurrent,
      );
      if (!isCurrent()) {
        throw const CommandFailure('cancelled', 'Account changed');
      }
      return {...service.status, 'importedDevices': imported};
    } catch (_) {
      _events.add(
        CommandEvent('account.state', data: {'state': await _accountList()}),
      );
      rethrow;
    }
  }

  Future<Object?> _cancelOPlusLogin(Map<String, Object?> params) async {
    final attempt = params['attemptId'];
    if (attempt is! String || attempt.isEmpty) {
      throw const CommandFailure('usage', 'Invalid OPlus login cancellation');
    }
    container.read(oplusAccountServiceProvider).cancelLogin(attempt);
    return _accountStatus('oplus');
  }

  Future<Object?> _bandBbsCallback(Map<String, Object?> params) async {
    final uri = Uri.tryParse(params['uri']?.toString() ?? '');
    if (uri == null) {
      throw const CommandFailure('usage', 'Invalid BandBBS callback URI');
    }
    final handled = await container
        .read(bandBbsAuthProvider.notifier)
        .handleCallback(uri);
    if (!handled) {
      throw const CommandFailure('usage', 'Unsupported BandBBS callback URI');
    }
    return _accountStatus('bandbbs');
  }

  Future<Object?> _startBandBbsPublishingAuthorization() async {
    await container.read(bandBbsAuthProvider.notifier).authorizePublishing();
    return const {
      'provider': 'bandbbs',
      'authorizationStarted': true,
      'purpose': 'publish',
    };
  }

  Future<Object?> _accountLogout(String? provider) async {
    switch (provider) {
      case 'oplus':
        await container.read(oplusAccountServiceProvider).signOut();
        return _accountStatus('oplus');
      case 'amazfit':
      case 'huami':
        await container.read(huamiAuthProvider.notifier).signOut();
        return {'provider': 'amazfit', 'signedIn': false};
      case 'bandbbs':
        await container.read(bandBbsAuthProvider.notifier).signOut();
        return {'provider': 'bandbbs', 'signedIn': false};
      case 'xiaomi':
        await container.read(miAccountServiceProvider).clearStoredToken();
        _xiaomiAccountToken = null;
        _xiaomiAccountSessionLoaded = true;
        return {'provider': 'xiaomi', 'signedIn': false};
      default:
        throw CommandFailure('usage', 'Unknown account provider: $provider');
    }
  }

  Future<void> _ensureConnected(String? address) async {
    final current = _state.currentDevice;
    final isCurrent =
        address == null ||
        address.isEmpty ||
        deviceAddressEquals(current?.addr, address);
    if (_state.protocolState == ProtocolState.ready && isCurrent) {
      return;
    }
    await _connect(address);
  }

  Map<String, Object?> _deviceJson(DeviceRecord device) => {
    'name': device.name,
    'address': device.addr,
    'connectType': device.connectType,
    if (device.externalCodename case final code?) 'codename': code,
    if (device.kind case final kind?) 'kind': kind.name,
    'disconnected': device.disconnected,
  };

  @override
  Future<void> close() async {
    await _engineeringSession?.dispose();
    if (_protocolTraceEnabled || _rawBluetoothEnabled) {
      try {
        await _updateDiagnosticBatterySync(() {
          _protocolTraceEnabled = false;
          _rawBluetoothEnabled = false;
          _rawBluetoothPackets.clear();
        });
      } catch (error, stackTrace) {
        _log.warning(
          'Failed to restore battery synchronization after diagnostics',
          error,
          stackTrace,
        );
      }
    }
    try {
      await _manager.disconnect().timeout(const Duration(seconds: 3));
    } catch (error, stackTrace) {
      getLogger(
        'LocalCommandBus',
      ).warning('Device disconnect during shutdown failed', error, stackTrace);
    }
    await _pluginManager.close();
    await _astroCreator.close();
    _deviceManagerSubscription.close();
    _bandBbsAuthSubscription.close();
    await _logSubscription.cancel();
    await _xiaoAiSubscription.cancel();
    await _rawBluetoothSubscription.cancel();
    await _rawBluetoothOutgoingSubscription.cancel();
    await _interconnectSubscription.cancel();
    await _deviceEventSubscription.cancel();
    await _events.close();
  }
}

String _hexPreview(List<int> bytes) {
  final limit = bytes.length > 256 ? 256 : bytes.length;
  final value = bytes
      .take(limit)
      .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
      .join(' ');
  return bytes.length > limit ? '$value …' : value;
}

class CommandFailure implements Exception {
  const CommandFailure(this.code, this.message, {this.details});
  final String code;
  final String message;
  final Object? details;
}
