import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Locale;

import 'package:archive/archive.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/core/services/shared_prefs_service.dart';
import 'package:oronbox/src/device/core/device_kind.dart';
import 'package:oronbox/src/device/core/entity.dart';
import 'package:oronbox/src/device/core/event_bus.dart';
import 'package:oronbox/src/device/oplus/oplus_session_transport.dart';
import 'package:oronbox/src/device/oplus/protocol/oplus_weather_client.dart';
import 'package:oronbox/src/device/oplus/protocol/oplus_weather_codec.dart';
import 'package:oronbox/src/device/oplus/protocol/generated/weather.pb.dart'
    as pb;
import 'package:oronbox/src/device/oplus/systems/oplus_info_system.dart';
import 'package:oronbox/src/device/oplus/systems/oplus_weather_system.dart';
import 'package:oronbox/src/features/devices/controllers/device_manager.dart';
import 'package:oronbox/src/features/devices/models/device_weather.dart';
import 'package:oronbox/src/features/devices/services/device_sync_preferences.dart';
import 'package:oronbox/src/features/devices/services/device_sync_service.dart';
import 'package:oronbox/src/features/devices/services/weather_sync_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('official weather IDs, compressed data and watch detail queries stay in the same provider', () async {
    final row = jsonDecode(
      await File('test/device/oplus/fixtures/weather.json').readAsString(),
    ) as Map<String, dynamic>;
    final requests = <RequestOptions>[];
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            requests.add(options);
            expect(options.uri.host, 'weather-server.allawntech.com');
            expect(options.headers['pkgName'], 'com.heytap.health');
            final Object body;
            switch (options.uri.path) {
              case '/weather/methods/v0/sdk':
                body = {
                  'methodUrlParamsVOS': [
                    {'method': 'search', 'path': '/weather/citySearch/v0/sdk'},
                    {
                      'method': 'weatherData',
                      'path': '/weather/data/gzipJson/sdk',
                    },
                  ],
                };
              case '/weather/citySearch/v0/sdk':
                expect((options.data as Map)['word'], '万州区');
                body = [row['cityVO']];
              default:
                expect(options.uri.path, '/weather/data/gzipJson/sdk');
                expect((options.data as Map)['protocal'], 'v1');
                expect((options.data as Map)['unit'], 'c');
                final key = (options.data as Map)['locationKey'];
                body = key == 'second-city'
                    ? [
                        {
                          ...row,
                          'cityVO': {
                            ...row['cityVO'] as Map,
                            'locationKey': key,
                          },
                        },
                      ]
                    : [row];
            }
            handler.resolve(
              Response(
                requestOptions: options,
                data: GZipEncoder().encode(utf8.encode(jsonEncode(body))),
              ),
            );
          },
        ),
      );
    final client = OPlusWeatherClient(dio: dio);
    final report = await WeatherSyncService(
      dio: dio,
      oplus: client,
      locale: const Locale('zh', 'CN'),
    ).fetch('万州区', kind: DeviceKind.oplus);
    expect(report.source, WeatherSource.oplus);
    expect(report.locationKey, '00308060108413');
    SharedPreferences.setMockInitialValues({});
    await SharedPrefsService.instance.init();
    final previous = DeviceSyncPreferences.cachedWeather?.toJson();
    await DeviceSyncPreferences.setCachedWeather(
      report,
      DateTime(2026),
      kind: DeviceKind.oplus,
    );
    expect(
      DeviceSyncPreferences.cachedWeatherFor(DeviceKind.oplus)?.source,
      WeatherSource.oplus,
    );
    expect(DeviceSyncPreferences.cachedWeather?.toJson(), previous);
    final session = _Session();
    final bus = DeviceEventBus();
    final entity = DeviceEntity(
      id: 'watch',
      kind: 'oplus',
      transport: session,
      eventBus: bus,
    );
    final system = OPlusWeatherSystem(() async => session, weather: client);
    entity.registerSystem(system);
    try {
      var completed = false;
      final syncing = system.sync(report);
      syncing.then<void>((_) => completed = true, onError: (Object _) {});
      await pumpEventQueue();
      expect(completed, false);
      expect(session.sent.map((m) => m.command), [1]);
      final cities = pb.CityListResponse.fromBuffer(
        session.sent.single.payload,
      );
      expect(cities.isLinked, -1);
      expect(cities.data.single.timeZone, '8.0');
      expect(cities.data.single.cityCode, report.locationKey);
      // Same request fields as the recorded official watch query.
      session.received.add((
        service: 9,
        command: 2,
        payload: pb.WeatherDetailRequest(
          locationKey: '00308060108413',
          language: 'zh-cn',
        ).writeToBuffer(),
      ));
      await syncing;
      final detail = pb.WeatherDetailResponse.fromBuffer(
        session.sent.last.payload,
      );
      expect(detail.data.cityCode, cities.data.single.cityCode);
      expect(detail.data.timeZone, '8.0');
      expect(
        OPlusWeatherCodec.offsetHours(
          'Asia/Kathmandu',
          at: DateTime.utc(2026, 1),
        ),
        '5.75',
      );
      expect(
        OPlusWeatherCodec.offsetHours(
          'America/New_York',
          at: DateTime.utc(2026, 1),
        ),
        '-5.0',
      );
      expect(
        OPlusWeatherCodec.offsetHours(
          'America/New_York',
          at: DateTime.utc(2026, 7),
        ),
        '-4.0',
      );
      expect(OPlusWeatherCodec.offsetHours('5.5'), '5.5');
      expect(OPlusWeatherCodec.offsetHours('invalid-zone'), '0.0');
      final zero = {
        ...row,
        'weatherSummaryVO': {
          ...row['weatherSummaryVO'] as Map,
          'obw': {
            ...row['weatherSummaryVO']['obw'] as Map,
            'temp': 0,
            'uvIndex': 0,
          },
          'aq': {...row['weatherSummaryVO']['aq'] as Map, 'index': 0},
        },
      };
      final zeroDetail = OPlusWeatherCodec.decode(
        zero,
        language: 'zh-cn',
      ).detail.data;
      expect(
        (zeroDetail.temp, zeroDetail.uvIndex, zeroDetail.avgAqi),
        (0, 0, '0'),
      );
      final current = row['weatherSummaryVO']['obw'] as Map;
      expect(detail.data.weatherId, current['weatherCode']);
      expect(
        detail.data.dateTimeInMills.toInt(),
        (current['forecastTime'] as num).toInt() * 1000,
      );
      expect(
        detail.data.hourlyWeather.first.hour.toInt(),
        row['weatherSummaryVO']['hfw']['data'][0]['time'] * 1000,
      );
      expect(
        detail.data.dailyWeather.first.dateTimeInMills.toInt(),
        row['weatherSummaryVO']['dfw']['data'][0]['time'],
      );
      session.received.add((
        service: 9,
        command: 2,
        payload: pb.WeatherDetailRequest(
          locationKey: 'second-city',
          language: 'en-us',
        ).writeToBuffer(),
      ));
      await pumpEventQueue();
      final second = pb.WeatherDetailResponse.fromBuffer(
        session.sent.last.payload,
      );
      expect(
        (second.locationKey, second.data.cityCode, second.errorCode),
        ('second-city', 'second-city', 0),
      );
      session.received.add((
        service: 9,
        command: 2,
        payload: pb.WeatherDetailRequest(
          locationKey: 'another-provider-city',
          language: 'en-us',
        ).writeToBuffer(),
      ));
      await pumpEventQueue();
      final error = pb.WeatherDetailResponse.fromBuffer(
        session.sent.last.payload,
      );
      expect(
        (error.locationKey, error.errorCode, error.hasData()),
        ('another-provider-city', -1, false),
      );
      expect(
        requests.where((r) => r.uri.path.contains('gzipJson')).last.data,
        containsPair('locationKey', 'another-provider-city'),
      );
      session.sent.clear();
      final stopped = system.sync(report);
      final cancelled = expectLater(stopped, throwsStateError);
      await expectLater(system.sync(report), throwsStateError);
      await pumpEventQueue();
      expect(session.sent.map((message) => message.command), [1]);
      await system.dispose();
      await cancelled;
    } finally {
      await system.dispose();
      await session.received.close();
      bus.dispose();
      dio.close();
    }
  });

  test(
    'OPlus sync skips Xiaomi health and stores its weather separately',
    () async {
      SharedPreferences.setMockInitialValues({
        DeviceSyncPreferences.healthAutoSyncKey: true,
        DeviceSyncPreferences.weatherAutoSyncKey: false,
      });
      await SharedPrefsService.instance.init();
      await DeviceSyncPreferences.setHealthAutoSync(true);
      await DeviceSyncPreferences.setWeatherAutoSync(false);
      final container = ProviderContainer(
        overrides: [deviceManagerProvider.overrideWith(_Devices.new)],
      );
      final manager =
          container.read(deviceManagerProvider.notifier) as _Devices;
      try {
        await DeviceSyncService(manager).run(automatic: true);
        expect(manager.synced, 1);
      } finally {
        container.dispose();
      }
    },
  );
}

class _Session extends Fake implements OPlusSession {
  final received = StreamController<OPlusMessage>.broadcast();
  final sent = <OPlusMessage>[];
  @override
  Stream<OPlusMessage> get messages => received.stream;
  @override
  bool supportsService(int service) => service == 9;
  @override
  Future<void> sendMessage(OPlusMessage message) async => sent.add(message);
}

class _Devices extends LocalDeviceManager {
  var synced = 0;
  @override
  DeviceKind? get currentDeviceKind => DeviceKind.oplus;
  @override
  DeviceManagerState build() => const DeviceManagerState();
  @override
  Future<void> syncDevice() async {
    synced++;
  }

  @override
  Future<void> runExclusiveSyncCycle(Future<void> Function() action) =>
      action();
}
