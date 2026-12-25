import 'dart:async';
import 'dart:typed_data';

import 'package:fixnum/fixnum.dart';
import 'package:oronbox/src/features/devices/services/weather_air_quality.dart';
import 'package:oronbox/src/core/logging/logging_service.dart';
import 'package:oronbox/src/core/services/shared_prefs_service.dart';
import 'package:oronbox/src/device/core/device_kind.dart';
import 'package:oronbox/src/device/core/entity.dart';
import 'package:oronbox/src/device/core/system.dart';
import 'package:oronbox/src/features/devices/models/device_weather.dart';
import 'package:oronbox/src/features/devices/services/device_sync_preferences.dart';

import '../oplus_device_factory.dart';
import '../oplus_session_transport.dart';
import '../protocol/generated/weather.pb.dart' as pb;
import '../protocol/oplus_weather_client.dart';
import 'oplus_info_system.dart';

class OPlusWeatherSystem extends System {
  OPlusWeatherSystem(this.active, {OPlusWeatherClient? weather})
    : weather = weather ?? OPlusWeatherClient.shared;
  static final _log = getLogger('OPlusWeather');
  final Future<OPlusSession> Function() active;
  final OPlusWeatherClient weather;
  StreamSubscription<OPlusMessage>? _messages;
  DeviceWeatherData? _selected;
  Completer<void>? _syncing;
  final _units = <String, String>{};
  bool _closed = false;
  String get _language =>
      AirQualityNormalizer.defaultLocale().toLanguageTag().toLowerCase();

  @override
  void attach(DeviceEntity entity) {
    super.attach(entity);
    if (SharedPrefsService.instance.isInitialized) {
      final saved = DeviceSyncPreferences.cachedWeatherFor(DeviceKind.oplus);
      if (saved?.source == WeatherSource.oplus) _selected = saved;
    }
    _messages = (entity.transport as OPlusSessionTransport).messages.listen((
      message,
    ) {
      if (_closed || message.service != 9) return;
      if (message.command == 7 || message.command == 11) {
        try {
          final snapshot = pb.SyncAttendCity.fromBuffer(message.payload);
          for (final city in snapshot.data) {
            if (city.unit == '℃' || city.unit == '℉') {
              _units[city.cityCode] = city.unit;
            }
          }
        } catch (error) {
          _log.fine('Invalid city report: ${error.runtimeType}');
        }
      } else if (message.command == 1 || message.command == 2) {
        unawaited(
          _respond(message).catchError((Object error, StackTrace stack) {
            _log.warning('Weather response failed', error, stack);
          }),
        );
      }
    }, onDone: dispose);
  }

  Future<void> _send(int command, Uint8List payload) async {
    if (_closed) throw StateError('OPlus weather disposed');
    final session = await active();
    if (_closed) throw StateError('OPlus weather disposed');
    await session.sendMessage((service: 9, command: command, payload: payload));
  }

  Future<void> _sendCity(String language) async {
    final selected = _selected;
    if (selected == null) return;
    final value = await weather.load(
      selected.locationKey,
      language: language,
      unit: _units[selected.locationKey] ?? '℃',
    );
    final city = value.city.deepCopy()..isLocalCity = 1;
    // Unlinked weather updates the local city; it does not replace the saved city list.
    await _send(
      1,
      pb.CityListResponse(
        errorCode: 0,
        data: [city],
        syncType: 0,
        language: language,
        modifyDataTime: Int64(DateTime.now().millisecondsSinceEpoch),
        editEnable: true,
        isLinked: -1,
      ).writeToBuffer(),
    );
  }

  Future<void> _respond(OPlusMessage message) async {
    if (message.command == 1) {
      final request = pb.CityListRequest.fromBuffer(message.payload);
      await _sendCity(request.language.isEmpty ? _language : request.language);
      return;
    }
    final request = pb.WeatherDetailRequest.fromBuffer(message.payload);
    final language = request.language.isEmpty ? _language : request.language;
    final pending = _syncing;
    final selected = request.locationKey == _selected?.locationKey;
    try {
      final value = await weather.load(
        request.locationKey,
        language: language,
        unit: _units[request.locationKey] ?? '℃',
      );
      await _send(2, value.detail.writeToBuffer());
      if (selected && pending != null && !pending.isCompleted) {
        pending.complete();
      }
    } catch (error, stack) {
      if (selected && pending != null && !pending.isCompleted) {
        pending.completeError(error, stack);
      }
      if (!_closed) {
        await _send(
          2,
          pb.WeatherDetailResponse(
            errorCode: -1,
            locationKey: request.locationKey,
            language: language,
          ).writeToBuffer(),
        );
      }
      rethrow;
    }
  }

  Future<void> sync(DeviceWeatherData report) async {
    if (report.source != WeatherSource.oplus) {
      throw const FormatException(
        'OPlus weather requires an OPlus city identity',
      );
    }
    if (_closed || _syncing != null) {
      throw StateError('OPlus weather unavailable or busy');
    }
    final pending = _syncing = Completer<void>();
    pending.future.ignore();
    try {
      final session = await active();
      if (_closed) throw StateError('OPlus weather disposed');
      if (!session.supportsService(9)) {
        throw UnsupportedError('OPlus weather service unavailable');
      }
      _selected = report;
      await _sendCity(_language);
      await pending.future.timeout(
        const Duration(seconds: 15),
        onTimeout: () => throw TimeoutException(
          'OPlus watch did not request weather details',
        ),
      );
      _log.info('Watch requested weather details and response was sent');
    } finally {
      if (!pending.isCompleted) pending.complete();
      _syncing = null;
    }
  }

  @override
  Future<void> dispose() async {
    if (_closed) return;
    _closed = true;
    if (_syncing case final pending? when !pending.isCompleted) {
      pending.completeError(StateError('OPlus weather disposed'));
    }
    await _messages?.cancel();
    _messages = null;
    _selected = null;
    _units.clear();
  }

  @override
  void onData(Uint8List data) {}
}
