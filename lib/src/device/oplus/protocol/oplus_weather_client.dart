import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:fixnum/fixnum.dart';
import 'package:flutter/foundation.dart';
import 'package:oronbox/src/core/network/app_http_transport.dart';
import 'package:oronbox/src/features/devices/models/device_weather.dart';

import 'oplus_weather_codec.dart';

class OPlusWeatherClient {
  OPlusWeatherClient({Dio? dio}) : _dio = dio ?? createAppHttpTransport();
  static final shared = OPlusWeatherClient();
  final Dio _dio;
  Future<Map<String, dynamic>>? _methods;
  final _cache =
      <
        (String, String, String),
        ({DateTime until, Future<OPlusWeather> value})
      >{};
  static const _host = 'https://weather-server.allawntech.com';
  static const _package = 'com.heytap.health';

  Future<Object?> _request(
    String path,
    String app,
    Map<String, Object?>? body,
  ) async {
    final timestamp = '${DateTime.now().millisecondsSinceEpoch ~/ 1000}';
    String hash(String text) => sha256.convert(utf8.encode(text)).toString();
    final response = await _dio.request<List<int>>(
      '$_host$path',
      data: body,
      queryParameters: {
        'appId': app,
        'authCode': hash('$timestamp$app$path${hash(_package)}'),
      },
      options: Options(
        method: body == null ? 'GET' : 'POST',
        responseType: ResponseType.bytes,
        sendTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 20),
        headers: {
          'timestamp': timestamp,
          'pkgName': _package,
          'authType': '2',
          if (body != null) ...{
            'versionCode': '6111000',
            'versionName': '6.11.10_611314d_261125',
            'region': 'CN',
          },
          if (body != null) ...{
            'osVersion': defaultTargetPlatform.name,
            'encryptFlag': '2',
          },
        },
      ),
    );
    var bytes = response.data ?? const <int>[];
    if (bytes.length >= 2 && bytes[0] == 31 && bytes[1] == 139) {
      bytes = GZipDecoder().decodeBytes(bytes);
    }
    return jsonDecode(utf8.decode(bytes));
  }

  Future<Object?> _call(String method, Map<String, Object?> body) async {
    try {
      final directory = await (_methods ??= _request(
        '/weather/methods/v0/sdk',
        'sdk-weather',
        null,
      ).then((value) => _map(value)));
      final entry = _list(directory['methodUrlParamsVOS'])
          .where((entry) => entry['method'] == method)
          .firstOrNull;
      final path = entry?['path'];
      if (path is! String || !path.startsWith('/')) {
        throw FormatException('OPlus weather method missing: $method');
      }
      return await _request(path, 'health-app', body);
    } catch (_) {
      _methods = null;
      rethrow;
    }
  }

  Future<DeviceWeatherData> fetch(
    String query, {
    required String language,
  }) async {
    final name = query.trim();
    if (name.isEmpty) throw const FormatException('Weather city is empty');
    final cities = _list(
      await _call('search', {
        'word': name,
        'language': language,
        'supportTourist': 'true',
      }),
    );
    final city =
        cities
            .where((city) => city['cityName'] == name || city['enName'] == name)
            .firstOrNull ??
        cities.firstOrNull;
    final key = city?['locationKey'];
    if (key is! String || key.isEmpty) {
      throw const FormatException('OPlus weather city not found');
    }
    final value = await load(key, language: language);
    final info = value.detail.data;
    final rawHours = _list(
      _map(_map(value.raw['weatherSummaryVO'])['hfw'])['data'],
    );
    int requiredInt(bool present, int value) {
      if (!present) {
        throw const FormatException('OPlus current weather incomplete');
      }
      return value;
    }

    String iso(Int64 time) => DateTime.fromMillisecondsSinceEpoch(
      time.toInt(),
      isUtc: true,
    ).toIso8601String();
    return DeviceWeatherData(
      source: WeatherSource.oplus,
      locationKey: key,
      cityName: value.city.cityName,
      locationName: value.city.cityName,
      publishedAt: iso(info.dateTimeInMills),
      conditionCode: OPlusWeatherCodec.condition(
        requiredInt(info.hasWeatherId(), info.weatherId),
      ),
      temperature: requiredInt(info.hasTemp(), info.temp),
      humidity: int.parse(info.humidity),
      windSpeedBeaufort: int.parse(info.windPower),
      windDirection: requiredInt(info.hasWindDegrees(), info.windDegrees),
      uvIndex: requiredInt(info.hasUvIndex(), info.uvIndex),
      aqi: int.tryParse(info.avgAqi),
      pressureHpa: double.parse(info.pressure),
      daily: info.dailyWeather
          .map(
            (day) => WeatherDay(
              conditionCode: OPlusWeatherCodec.condition(day.dayWeatherId),
              minimumTemperature: day.nightTemp,
              maximumTemperature: day.dayTemp,
              date: iso(day.dateTimeInMills),
              sunrise: day.hasSunriseTime() ? iso(day.sunriseTime) : '',
              sunset: day.hasSunsetTime() ? iso(day.sunsetTime) : '',
            ),
          )
          .toList(),
      hourly: info.hourlyWeather
          .map(
            (hour) => WeatherHour(
              conditionCode: OPlusWeatherCodec.condition(hour.weatherId),
              temperature: hour.temp,
              windSpeedBeaufort: _number(
                rawHours[info.hourlyWeather.indexOf(hour)]['windPower'],
              )!,
              windDirection: _number(
                rawHours[info.hourlyWeather.indexOf(hour)]['windDegrees'],
              )!,
              time: iso(hour.hour),
            ),
          )
          .toList(),
    );
  }

  Future<OPlusWeather> load(
    String key, {
    required String language,
    String unit = '℃',
  }) async {
    final now = DateTime.now();
    _cache.removeWhere((_, entry) => !entry.until.isAfter(now));
    final cacheKey = (key, language, unit);
    final existing = _cache[cacheKey];
    if (existing != null) return existing.value;
    final value = _load(key, language, unit);
    _cache[cacheKey] = (
      until: now.add(const Duration(seconds: 60)),
      value: value,
    );
    try {
      return await value;
    } catch (_) {
      if (identical(_cache[cacheKey]?.value, value)) _cache.remove(cacheKey);
      rethrow;
    }
  }

  Future<OPlusWeather> _load(String key, String language, String unit) async {
    final raw = await _call('weatherData', {
      'locationKey': key,
      'language': language,
      'unit': unit == '℉' ? 'f' : 'c',
      'protocal': 'v1',
    });
    final rows = raw is List ? _list(raw) : [_map(raw)];
    final row = rows
        .where((row) => _map(row['cityVO'])['locationKey'] == key)
        .firstOrNull;
    if (row == null) {
      throw const FormatException('OPlus weather city identity mismatch');
    }
    return OPlusWeatherCodec.decode(row, language: language, unit: unit);
  }

  static int? _number(Object? value) =>
      value is num ? value.round() : num.tryParse('$value')?.round();
  static Map<String, dynamic> _map(Object? value) =>
      value is Map ? value.cast<String, dynamic>() : {};
  static List<Map<String, dynamic>> _list(Object? value) => value is List
      ? value.whereType<Map>().map((v) => v.cast<String, dynamic>()).toList()
      : [];
}
