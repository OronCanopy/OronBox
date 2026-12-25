import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oronbox/src/app/device_maintenance_tick.dart';
import 'package:oronbox/src/core/logging/logging_service.dart';
import 'package:oronbox/src/core/services/status_surface_bridge.dart';
import 'package:oronbox/src/features/devices/controllers/device_manager.dart';
import 'package:oronbox/src/features/devices/health/health_models.dart';
import 'package:oronbox/src/features/devices/models/xiaomi_device_features.dart';
import 'package:oronbox/src/features/devices/services/device_sync_preferences.dart';
import 'package:oronbox/src/features/resources/services/install_queue_notifier.dart';
import 'package:oronbox/src/device/core/device_state.dart' as proto;

/// Runs the complete device synchronization workflow under the manager's
/// single-flight lock.
///
/// The device sync itself records the successful completion timestamp. Health
/// and weather are optional follow-up requests and do not prevent the device
/// cooldown from being refreshed when they fail.
class DeviceSyncService {
  DeviceSyncService(this.manager);

  static final _log = getLogger('DeviceSyncService');

  final DeviceManager manager;

  Future<void> run({required bool automatic}) {
    final mode = automatic ? 'automatic' : 'manual';
    _log.info('Device $mode synchronization requested');
    return manager.runExclusiveSyncCycle(() async {
      _log.fine('Device $mode synchronization cycle started');
      try {
        await _run(automatic: automatic);
        _log.info('Device $mode synchronization cycle completed');
      } catch (error, stackTrace) {
        _log.warning(
          'Device $mode synchronization cycle failed',
          error,
          stackTrace,
        );
        rethrow;
      }
    });
  }

  /// Runs a health-only manual sync through the same workflow lock used by
  /// automatic and device-page synchronization. A successful manual health
  /// sync also resets the per-device automatic-sync cooldown.
  Future<HealthSyncResult> runHealthSync() async {
    if (!manager.supportsHealthSync) {
      throw UnsupportedError('Device health sync unavailable');
    }
    _log.info('manual health synchronization requested');
    HealthSyncResult? result;
    // If a full sync cycle is already active, wait for it and then acquire the
    // lock again. The active cycle may not have health auto-sync enabled, so a
    // manual health request must not silently turn into a no-op.
    while (result == null) {
      await manager.runExclusiveSyncCycle(() async {
        _log.fine('manual health synchronization lock acquired');
        result = await manager.syncHealth();
        await manager.recordSuccessfulDeviceSync();
      });
    }
    _log.info(
      'manual health synchronization completed: '
      'daily=${result!.updatedDaily}, samples=${result!.updatedSamples}, '
      'sleep=${result!.updatedSleep}, workouts=${result!.updatedWorkouts}',
    );
    return result!;
  }

  Future<void> _run({required bool automatic}) async {
    final mode = automatic ? 'automatic' : 'manual';
    Object? deviceSyncError;
    StackTrace? deviceSyncStackTrace;

    // Concurrently pre-fetch weather data over HTTP while device & health
    // synchronize over Bluetooth, completely overlapping the network latency.
    final device = (manager.currentDeviceId, manager.currentDeviceKind);
    Future<DeviceWeatherData>? weatherFetchTask;
    final weatherEnabled =
        manager.currentDeviceKind != null &&
        DeviceSyncPreferences.weatherAutoSync;
    final city = DeviceSyncPreferences.weatherLastCity?.trim();
    if (weatherEnabled && city != null && city.isNotEmpty) {
      _log.fine('starting concurrent weather fetch for city=$city');
      weatherFetchTask = manager.fetchWeather(city);
      weatherFetchTask
          .ignore(); // The sync cycle may switch devices before awaiting this.
    }

    try {
      await manager.syncDevice();
      _log.info('$mode device synchronization completed');
    } catch (error, stackTrace) {
      deviceSyncError = error;
      deviceSyncStackTrace = stackTrace;
      _log.warning('$mode device synchronization failed', error, stackTrace);
    }

    if (device == (manager.currentDeviceId, manager.currentDeviceKind)) {
      await _syncEnabledDeviceData(weatherFetchTask: weatherFetchTask);
    }

    if (deviceSyncError != null) {
      Error.throwWithStackTrace(deviceSyncError, deviceSyncStackTrace!);
    }
  }

  Future<void> _syncEnabledDeviceData({
    Future<DeviceWeatherData>? weatherFetchTask,
  }) async {
    final id = manager.currentDeviceId;
    final kind = manager.currentDeviceKind;
    final healthEnabled =
        manager.supportsHealthSync && DeviceSyncPreferences.healthAutoSync;
    final weatherEnabled =
        manager.currentDeviceKind != null &&
        DeviceSyncPreferences.weatherAutoSync;
    _log.fine(
      'automatic device data sync settings: '
      'health=$healthEnabled weather=$weatherEnabled',
    );
    if (healthEnabled) {
      _log.info('automatic health synchronization started');
      try {
        final result = await manager.syncHealth();
        unawaited(
          updateHealthStatusSurface(healthStatusSurfaceData(result.data)),
        );
        _log.info(
          'automatic health synchronization completed: '
          'daily=${result.updatedDaily}, samples=${result.updatedSamples}, '
          'sleep=${result.updatedSleep}, workouts=${result.updatedWorkouts}',
        );
      } catch (error, stackTrace) {
        _log.warning(
          'automatic health synchronization failed',
          error,
          stackTrace,
        );
      }
    }

    final city = DeviceSyncPreferences.weatherLastCity?.trim();
    if (!weatherEnabled || kind == null) {
      _log.fine('automatic device weather synchronization disabled');
      return;
    }
    if (city == null || city.isEmpty) {
      _log.fine('automatic device weather synchronization skipped: no city');
      return;
    }
    _log.info('automatic device weather synchronization started: city=$city');
    try {
      final weather = await (weatherFetchTask ?? manager.fetchWeather(city));
      if (id != manager.currentDeviceId || kind != manager.currentDeviceKind) {
        return;
      }
      await manager.syncWeather(weather);
      await DeviceSyncPreferences.setWeatherLastCity(weather.cityName);
      await DeviceSyncPreferences.setCachedWeather(
        weather,
        DateTime.now(),
        kind: kind,
      );
      _log.info(
        'automatic device weather synchronization completed: '
        'city=${weather.cityName}, source=${weather.source.name}',
      );
    } catch (error, stackTrace) {
      _log.warning(
        'automatic device weather synchronization failed',
        error,
        stackTrace,
      );
    }
  }
}

/// Keeps automatic synchronization independent from the devices tab.
///
/// The 15-minute timer is the wake/check cadence. The one-hour cooldown is
/// evaluated against the last successful sync for the currently connected
/// device, matching Mi Fitness' two-stage scheduling behavior.
class DeviceSyncScheduler extends ConsumerStatefulWidget {
  const DeviceSyncScheduler({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<DeviceSyncScheduler> createState() =>
      _DeviceSyncSchedulerState();
}

class _DeviceSyncSchedulerState extends ConsumerState<DeviceSyncScheduler>
    with WidgetsBindingObserver {
  bool _cycleRunning = false;
  bool _checkQueued = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    DeviceSyncService._log.info(
      'automatic device synchronization scheduler started: '
      'interval=${deviceMaintenanceInterval.inMinutes}m, '
      'cooldown=${DeviceSyncPreferences.automaticSyncCooldown.inMinutes}m',
    );
    scheduleMicrotask(_queueCheck);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    DeviceSyncService._log.info(
      'automatic device synchronization scheduler stopped',
    );
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _queueCheck();
  }

  void _queueCheck() {
    if (!mounted || _checkQueued) return;
    _checkQueued = true;
    scheduleMicrotask(() {
      _checkQueued = false;
      if (mounted) unawaited(_checkAndRun());
    });
  }

  Future<void> _checkAndRun() async {
    if (_cycleRunning) {
      DeviceSyncService._log.fine(
        'automatic device synchronization check skipped: cycle running',
      );
      return;
    }

    final deviceState = ref.read(deviceManagerProvider);
    final device = deviceState.currentDevice;
    if (deviceState.protocolState != proto.ProtocolState.ready ||
        device == null ||
        device.disconnected) {
      DeviceSyncService._log.fine(
        'automatic device synchronization check skipped: device not ready',
      );
      return;
    }

    final queue = ref.read(installQueueProvider);
    if (!queue.loaded || queue.hasActiveTasks) {
      DeviceSyncService._log.fine(
        'automatic device synchronization check skipped: '
        'resource queue busy or not loaded',
      );
      return;
    }

    final lastSync = DeviceSyncPreferences.lastSuccessfulDeviceSyncAt(
      device.addr,
    );
    final elapsed = lastSync == null
        ? DeviceSyncPreferences.automaticSyncCooldown
        : DateTime.now().difference(lastSync);
    if (elapsed < DeviceSyncPreferences.automaticSyncCooldown) {
      DeviceSyncService._log.fine(
        'automatic device synchronization check skipped: '
        'cooldown remaining=${(DeviceSyncPreferences.automaticSyncCooldown - elapsed).inMinutes}m',
      );
      return;
    }

    _cycleRunning = true;
    DeviceSyncService._log.info(
      'automatic device synchronization cycle starting for ${device.addr}',
    );
    try {
      await DeviceSyncService(ref.read(deviceManagerProvider.notifier))
          .run(automatic: true);
    } catch (error, stackTrace) {
      DeviceSyncService._log.warning(
        'automatic device synchronization cycle failed',
        error,
        stackTrace,
      );
    } finally {
      _cycleRunning = false;
      DeviceSyncService._log.fine(
        'automatic device synchronization cycle lock released',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(deviceMaintenanceTickProvider, (_, next) {
      if (next.hasValue) _queueCheck();
    });
    ref.listen(
      deviceManagerProvider.select(
        (state) => (
          state.protocolState,
          state.currentDevice?.addr,
          state.currentDevice?.disconnected,
        ),
      ),
      (_, next) {
        if (next.$1 == proto.ProtocolState.ready && next.$3 == false) {
          _queueCheck();
        }
      },
    );
    ref.listen(
      installQueueProvider.select(
        (state) => state.loaded && !state.hasActiveTasks,
      ),
      (_, idle) {
        if (idle) _queueCheck();
      },
    );
    return widget.child;
  }
}
