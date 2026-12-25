import 'package:oronbox/src/device/core/device_kind.dart';

import 'dart:convert';

import 'package:oronbox/src/core/services/shared_prefs_service.dart';
import 'package:oronbox/src/features/devices/models/device_weather.dart';

abstract final class DeviceSyncPreferences {
  static const healthAutoSyncKey = 'xiaomi.health.auto_sync';
  static const weatherAutoSyncKey = 'xiaomi.weather.auto_sync';
  static const weatherLastCityKey = 'xiaomi.weather.last_city';
  static const weatherSnapshotKey = 'xiaomi.weather.snapshot';
  static const automaticSyncCooldown = Duration(hours: 1);
  static const _lastSuccessfulDeviceSyncKeyPrefix =
      'xiaomi.device.last_successful_sync.';

  static bool get healthAutoSync =>
      SharedPrefsService.instance.getBool(healthAutoSyncKey) ?? false;

  static bool get weatherAutoSync =>
      SharedPrefsService.instance.getBool(weatherAutoSyncKey) ?? false;

  static String? get weatherLastCity =>
      SharedPrefsService.instance.getString(weatherLastCityKey);

  static DateTime? lastSuccessfulDeviceSyncAt(String deviceId) {
    final timestamp = SharedPrefsService.instance.getInt(
      _lastSuccessfulDeviceSyncKey(deviceId),
    );
    if (timestamp == null || timestamp <= 0) return null;
    return DateTime.fromMillisecondsSinceEpoch(timestamp);
  }

  static Future<void> setLastSuccessfulDeviceSyncAt(
    String deviceId,
    DateTime syncedAt,
  ) => SharedPrefsService.instance.setInt(
    _lastSuccessfulDeviceSyncKey(deviceId),
    syncedAt.millisecondsSinceEpoch,
  );

  static DeviceWeatherData? get cachedWeather =>
      cachedWeatherFor(DeviceKind.xiaomi);
  static DeviceWeatherData? cachedWeatherFor(DeviceKind kind) {
    final raw = SharedPrefsService.instance.getString(
      _weatherKey(weatherSnapshotKey, kind),
    );
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final weather = decoded['weather'];
      if (weather is! Map) return null;
      return DeviceWeatherData.fromJson(weather.cast<String, Object?>());
    } catch (_) {
      return null;
    }
  }

  static DateTime? get cachedWeatherSyncedAt =>
      cachedWeatherSyncedAtFor(DeviceKind.xiaomi);
  static DateTime? cachedWeatherSyncedAtFor(DeviceKind kind) {
    final raw = SharedPrefsService.instance.getString(
      _weatherKey(weatherSnapshotKey, kind),
    );
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      return DateTime.tryParse(decoded['syncedAt']?.toString() ?? '');
    } catch (_) {
      return null;
    }
  }

  static Future<void> setHealthAutoSync(bool enabled) =>
      SharedPrefsService.instance.setBool(healthAutoSyncKey, enabled);

  static Future<void> setWeatherAutoSync(bool enabled) =>
      SharedPrefsService.instance.setBool(weatherAutoSyncKey, enabled);

  static Future<void> setWeatherLastCity(String city) =>
      SharedPrefsService.instance.setString(weatherLastCityKey, city);

  static Future<void> setCachedWeather(
    DeviceWeatherData weather,
    DateTime syncedAt, {
    DeviceKind kind = DeviceKind.xiaomi,
  }) => SharedPrefsService.instance.setString(
    _weatherKey(weatherSnapshotKey, kind),
    jsonEncode({
      'syncedAt': syncedAt.toIso8601String(),
      'weather': weather.toJson(),
    }),
  );

  // Keep Xiaomi's existing keys; other brands have independent snapshots.
  static String _weatherKey(String key, DeviceKind kind) =>
      kind == DeviceKind.xiaomi
      ? key
      : key.replaceFirst('xiaomi.', '${kind.name}.');

  static String _lastSuccessfulDeviceSyncKey(String deviceId) =>
      '$_lastSuccessfulDeviceSyncKeyPrefix${Uri.encodeComponent(deviceId)}';
}
