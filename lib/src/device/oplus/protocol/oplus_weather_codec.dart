import 'package:fixnum/fixnum.dart';
import 'package:timezone/data/latest_10y.dart' as zone_data;
import 'package:timezone/timezone.dart' as zones;

import 'generated/weather.pb.dart' as pb;

typedef OPlusWeather = ({
  pb.AttendCity city,
  pb.WeatherDetailResponse detail,
  Map<String, dynamic> raw,
});

abstract final class OPlusWeatherCodec {
  static bool _zonesReady = false;

  static String offsetHours(String? zone, {DateTime? at}) {
    final numeric = double.tryParse(zone ?? '');
    if (numeric != null) {
      return numeric.isFinite && numeric.abs() <= 18
          ? numeric.toString()
          : '0.0';
    }
    if (!_zonesReady) {
      zone_data.initializeTimeZones();
      _zonesReady = true;
    }
    try {
      final offset = zones
          .getLocation(zone ?? '')
          .timeZone((at ?? DateTime.now()).millisecondsSinceEpoch)
          .offset;
      return (offset.inMilliseconds / Duration.millisecondsPerHour).toString();
    } on zones.LocationNotFoundException {
      return '0.0';
    }
  }

  static OPlusWeather decode(
    Map<String, dynamic> row, {
    required String language,
    String unit = '℃',
  }) {
    final city = _map(row['cityVO']), summary = _map(row['weatherSummaryVO']);
    final current = _map(summary['obw']), aqi = _map(summary['aq']);
    final daily = _list(_map(summary['dfw'])['data']);
    final hourly = _list(_map(summary['hfw'])['data']);
    final key = city['locationKey'];
    final forecast = _number(current['forecastTime']);
    if (key is! String ||
        key.isEmpty ||
        forecast == null ||
        current['temp'] is! num ||
        daily.isEmpty) {
      throw const FormatException('OPlus weather response incomplete');
    }
    Int64? time(Object? value, [int scale = 1]) {
      final number = _number(value);
      return number == null ? null : Int64(number * scale);
    }

    String? text(Object? value) => value?.toString();
    final today = daily
        .where(
          (day) =>
              (_number(day['time']) ?? forecast * 1000 + 1) <= forecast * 1000,
        )
        .lastOrNull;
    final info = pb.WeatherInfo(
      cityCode: key,
      cityName: text(city['cityName']),
      timeZone: offsetHours(text(city['timezone'])),
      weatherId: _number(current['weatherCode']),
      temp: _number(current['temp']),
      realFeelTemp: text(_number(current['bodyTemp'])),
      windPower: text(current['windPower']),
      windDegrees: _number(current['windDegree']),
      windDirection: text(current['windSpeed']),
      uvIndex: _number(current['uvIndex']),
      humidity: text(_number(current['humidity'])),
      visibility: text(current['visibility']),
      pressure: text(_number(current['pressure'])),
      dateTimeInMills: time(forecast, 1000),
      sunriseTime: time(today?['sunriseTime']),
      sunsetTime: time(today?['sunsetTime']),
      avgAqi: text(aqi['index']),
      avgPm25: text(aqi['pm25']),
      aqiPm10: text(aqi['pm10']),
      aqiCO: text(aqi['co']),
      aqiNO: text(aqi['no']),
      aqiNO2: text(aqi['no2']),
      aqiO3: text(aqi['o3']),
      aqiSO: text(aqi['so2'] ?? aqi['so']),
      rainProbability: hourly.isEmpty
          ? null
          : text(hourly.first['rainProbability']),
      dailyWeather: daily.map(
        (day) => pb.DailyWeather(
          dayWeatherId: _number(day['dayCode']),
          nightWeatherId: _number(day['nightCode']),
          dayTemp: _number(day['tempMax']),
          nightTemp: _number(day['tempMin']),
          dateTimeInMills: time(day['time']),
          sunriseTime: time(day['sunriseTime']),
          sunsetTime: time(day['sunsetTime']),
        ),
      ),
      hourlyWeather: hourly.map(
        (hour) => pb.HourlyWeather(
          hour: time(hour['time'], 1000),
          weatherId: _number(hour['weatherCode']),
          temp: _number(hour['temp']),
          rainProbability: text(hour['rainProbability']),
        ),
      ),
    );
    final alert = _map(summary['alert']);
    for (final item in _list(alert['data'] ?? alert['alerts'])) {
      info.alertInfo.add(
        pb.Alert(
          alertsHomeDescription: text(alert['homeDes']),
          alertsDescription: text(item['description']),
          alertsContent: text(item['text']),
          alertsLevel: _number(item['levelValue']),
          expiredTime: time(alert['expireTime']),
        ),
      );
    }
    for (final item in _list(
      _map(summary['index'])['data'] ?? _map(summary['index'])['indexVOS'],
    )) {
      info.lifeIndex.add(
        pb.LifeIndex(
          name: text(item['name']),
          level: text(item['level']),
          pos: _number(item['pos']),
          type: _number(item['type']),
        ),
      );
    }
    return (
      raw: row,
      city: pb.AttendCity(
        cityCode: key,
        cityName: text(city['cityName']),
        cityNameEn: text(city['enName']),
        countryEn: text(city['countryEnName']),
        provinceCn: text(city['secondaryName']),
        provinceEn: text(city['secondaryEnName']),
        parentCityCode: text(city['parentLocationKey']),
        timeZone: offsetHours(text(city['timezone'])),
        unit: unit,
        weatherId: text(current['weatherCode']),
        temp: text(_number(current['temp'])),
        aqiLevelStr: text(aqi['index']),
      ),
      detail: pb.WeatherDetailResponse(
        errorCode: 0,
        locationKey: key,
        language: language,
        data: info,
      ),
    );
  }

  static int condition(int code) => switch (code) {
    54 => 0,
    56 => 1,
    59 => 2,
    2 => 3,
    22 => 4,
    18 => 5,
    37 => 6,
    6 => 7,
    8 => 8,
    10 => 9,
    12 => 10,
    14 => 11,
    16 => 12,
    27 => 13,
    29 => 14,
    31 => 15,
    33 => 16,
    35 => 17,
    38 => 18,
    17 => 19,
    48 => 20,
    45 => 29,
    46 => 30,
    49 => 31,
    50 => 53,
    _ => -1,
  };
  static int? _number(Object? value) =>
      value is num ? value.round() : num.tryParse('$value')?.round();
  static Map<String, dynamic> _map(Object? value) =>
      value is Map ? value.cast<String, dynamic>() : {};
  static List<Map<String, dynamic>> _list(Object? value) => value is List
      ? value.whereType<Map>().map((v) => v.cast<String, dynamic>()).toList()
      : [];
}
