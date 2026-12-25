// This is a generated file - do not edit.
//
// Generated from weather.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:protobuf/protobuf.dart' as $pb;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class WeatherInfo extends $pb.GeneratedMessage {
  factory WeatherInfo({
    $core.String? cityCode,
    $core.String? cityName,
    $core.String? timeZone,
    $core.int? weatherId,
    $core.int? temp,
    $core.String? realFeelTemp,
    $core.String? windPower,
    $core.int? windDegrees,
    $core.String? windDirection,
    $core.int? uvIndex,
    $core.String? uvDesc,
    $core.String? humidity,
    $core.String? visibility,
    $core.String? pressure,
    $core.String? rainProbability,
    $fixnum.Int64? sunriseTime,
    $fixnum.Int64? sunsetTime,
    $fixnum.Int64? dateTimeInMills,
    $core.String? avgPm25,
    $core.String? avgAqi,
    $core.String? aqiLevel,
    $core.String? aqiCO,
    $core.String? aqiNO,
    $core.String? aqiNO2,
    $core.String? aqiO3,
    $core.String? aqiSO,
    $core.String? aqiPm10,
    $core.Iterable<Alert>? alertInfo,
    $core.Iterable<LifeIndex>? lifeIndex,
    $core.Iterable<HourlyWeather>? hourlyWeather,
    $core.Iterable<DailyWeather>? dailyWeather,
  }) {
    final result = create();
    if (cityCode != null) result.cityCode = cityCode;
    if (cityName != null) result.cityName = cityName;
    if (timeZone != null) result.timeZone = timeZone;
    if (weatherId != null) result.weatherId = weatherId;
    if (temp != null) result.temp = temp;
    if (realFeelTemp != null) result.realFeelTemp = realFeelTemp;
    if (windPower != null) result.windPower = windPower;
    if (windDegrees != null) result.windDegrees = windDegrees;
    if (windDirection != null) result.windDirection = windDirection;
    if (uvIndex != null) result.uvIndex = uvIndex;
    if (uvDesc != null) result.uvDesc = uvDesc;
    if (humidity != null) result.humidity = humidity;
    if (visibility != null) result.visibility = visibility;
    if (pressure != null) result.pressure = pressure;
    if (rainProbability != null) result.rainProbability = rainProbability;
    if (sunriseTime != null) result.sunriseTime = sunriseTime;
    if (sunsetTime != null) result.sunsetTime = sunsetTime;
    if (dateTimeInMills != null) result.dateTimeInMills = dateTimeInMills;
    if (avgPm25 != null) result.avgPm25 = avgPm25;
    if (avgAqi != null) result.avgAqi = avgAqi;
    if (aqiLevel != null) result.aqiLevel = aqiLevel;
    if (aqiCO != null) result.aqiCO = aqiCO;
    if (aqiNO != null) result.aqiNO = aqiNO;
    if (aqiNO2 != null) result.aqiNO2 = aqiNO2;
    if (aqiO3 != null) result.aqiO3 = aqiO3;
    if (aqiSO != null) result.aqiSO = aqiSO;
    if (aqiPm10 != null) result.aqiPm10 = aqiPm10;
    if (alertInfo != null) result.alertInfo.addAll(alertInfo);
    if (lifeIndex != null) result.lifeIndex.addAll(lifeIndex);
    if (hourlyWeather != null) result.hourlyWeather.addAll(hourlyWeather);
    if (dailyWeather != null) result.dailyWeather.addAll(dailyWeather);
    return result;
  }

  WeatherInfo._();

  factory WeatherInfo.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory WeatherInfo.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'WeatherInfo',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.weather'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'cityCode')
    ..aOS(2, _omitFieldNames ? '' : 'cityName')
    ..aOS(3, _omitFieldNames ? '' : 'timeZone')
    ..aI(4, _omitFieldNames ? '' : 'weatherId')
    ..aI(5, _omitFieldNames ? '' : 'temp')
    ..aOS(6, _omitFieldNames ? '' : 'realFeelTemp')
    ..aOS(7, _omitFieldNames ? '' : 'windPower')
    ..aI(8, _omitFieldNames ? '' : 'windDegrees')
    ..aOS(9, _omitFieldNames ? '' : 'windDirection')
    ..aI(10, _omitFieldNames ? '' : 'uvIndex')
    ..aOS(11, _omitFieldNames ? '' : 'uvDesc')
    ..aOS(12, _omitFieldNames ? '' : 'humidity')
    ..aOS(13, _omitFieldNames ? '' : 'visibility')
    ..aOS(14, _omitFieldNames ? '' : 'pressure')
    ..aOS(15, _omitFieldNames ? '' : 'rainProbability')
    ..aInt64(16, _omitFieldNames ? '' : 'sunriseTime')
    ..aInt64(17, _omitFieldNames ? '' : 'sunsetTime')
    ..aInt64(18, _omitFieldNames ? '' : 'dateTimeInMills')
    ..aOS(19, _omitFieldNames ? '' : 'avgPm25')
    ..aOS(20, _omitFieldNames ? '' : 'avgAqi')
    ..aOS(21, _omitFieldNames ? '' : 'aqiLevel')
    ..aOS(22, _omitFieldNames ? '' : 'aqiCO')
    ..aOS(23, _omitFieldNames ? '' : 'aqiNO')
    ..aOS(24, _omitFieldNames ? '' : 'aqiNO2')
    ..aOS(25, _omitFieldNames ? '' : 'aqiO3')
    ..aOS(26, _omitFieldNames ? '' : 'aqiSO')
    ..aOS(27, _omitFieldNames ? '' : 'aqiPm10')
    ..pPM<Alert>(28, _omitFieldNames ? '' : 'alertInfo',
        subBuilder: Alert.create)
    ..pPM<LifeIndex>(29, _omitFieldNames ? '' : 'lifeIndex',
        subBuilder: LifeIndex.create)
    ..pPM<HourlyWeather>(30, _omitFieldNames ? '' : 'hourlyWeather',
        subBuilder: HourlyWeather.create)
    ..pPM<DailyWeather>(31, _omitFieldNames ? '' : 'dailyWeather',
        subBuilder: DailyWeather.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WeatherInfo clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WeatherInfo copyWith(void Function(WeatherInfo) updates) =>
      super.copyWith((message) => updates(message as WeatherInfo))
          as WeatherInfo;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static WeatherInfo create() => WeatherInfo._();
  @$core.override
  WeatherInfo createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static WeatherInfo getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<WeatherInfo>(create);
  static WeatherInfo? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get cityCode => $_getSZ(0);
  @$pb.TagNumber(1)
  set cityCode($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCityCode() => $_has(0);
  @$pb.TagNumber(1)
  void clearCityCode() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get cityName => $_getSZ(1);
  @$pb.TagNumber(2)
  set cityName($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCityName() => $_has(1);
  @$pb.TagNumber(2)
  void clearCityName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get timeZone => $_getSZ(2);
  @$pb.TagNumber(3)
  set timeZone($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTimeZone() => $_has(2);
  @$pb.TagNumber(3)
  void clearTimeZone() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get weatherId => $_getIZ(3);
  @$pb.TagNumber(4)
  set weatherId($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasWeatherId() => $_has(3);
  @$pb.TagNumber(4)
  void clearWeatherId() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get temp => $_getIZ(4);
  @$pb.TagNumber(5)
  set temp($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasTemp() => $_has(4);
  @$pb.TagNumber(5)
  void clearTemp() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get realFeelTemp => $_getSZ(5);
  @$pb.TagNumber(6)
  set realFeelTemp($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasRealFeelTemp() => $_has(5);
  @$pb.TagNumber(6)
  void clearRealFeelTemp() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get windPower => $_getSZ(6);
  @$pb.TagNumber(7)
  set windPower($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasWindPower() => $_has(6);
  @$pb.TagNumber(7)
  void clearWindPower() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.int get windDegrees => $_getIZ(7);
  @$pb.TagNumber(8)
  set windDegrees($core.int value) => $_setSignedInt32(7, value);
  @$pb.TagNumber(8)
  $core.bool hasWindDegrees() => $_has(7);
  @$pb.TagNumber(8)
  void clearWindDegrees() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get windDirection => $_getSZ(8);
  @$pb.TagNumber(9)
  set windDirection($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasWindDirection() => $_has(8);
  @$pb.TagNumber(9)
  void clearWindDirection() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.int get uvIndex => $_getIZ(9);
  @$pb.TagNumber(10)
  set uvIndex($core.int value) => $_setSignedInt32(9, value);
  @$pb.TagNumber(10)
  $core.bool hasUvIndex() => $_has(9);
  @$pb.TagNumber(10)
  void clearUvIndex() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.String get uvDesc => $_getSZ(10);
  @$pb.TagNumber(11)
  set uvDesc($core.String value) => $_setString(10, value);
  @$pb.TagNumber(11)
  $core.bool hasUvDesc() => $_has(10);
  @$pb.TagNumber(11)
  void clearUvDesc() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.String get humidity => $_getSZ(11);
  @$pb.TagNumber(12)
  set humidity($core.String value) => $_setString(11, value);
  @$pb.TagNumber(12)
  $core.bool hasHumidity() => $_has(11);
  @$pb.TagNumber(12)
  void clearHumidity() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.String get visibility => $_getSZ(12);
  @$pb.TagNumber(13)
  set visibility($core.String value) => $_setString(12, value);
  @$pb.TagNumber(13)
  $core.bool hasVisibility() => $_has(12);
  @$pb.TagNumber(13)
  void clearVisibility() => $_clearField(13);

  @$pb.TagNumber(14)
  $core.String get pressure => $_getSZ(13);
  @$pb.TagNumber(14)
  set pressure($core.String value) => $_setString(13, value);
  @$pb.TagNumber(14)
  $core.bool hasPressure() => $_has(13);
  @$pb.TagNumber(14)
  void clearPressure() => $_clearField(14);

  @$pb.TagNumber(15)
  $core.String get rainProbability => $_getSZ(14);
  @$pb.TagNumber(15)
  set rainProbability($core.String value) => $_setString(14, value);
  @$pb.TagNumber(15)
  $core.bool hasRainProbability() => $_has(14);
  @$pb.TagNumber(15)
  void clearRainProbability() => $_clearField(15);

  @$pb.TagNumber(16)
  $fixnum.Int64 get sunriseTime => $_getI64(15);
  @$pb.TagNumber(16)
  set sunriseTime($fixnum.Int64 value) => $_setInt64(15, value);
  @$pb.TagNumber(16)
  $core.bool hasSunriseTime() => $_has(15);
  @$pb.TagNumber(16)
  void clearSunriseTime() => $_clearField(16);

  @$pb.TagNumber(17)
  $fixnum.Int64 get sunsetTime => $_getI64(16);
  @$pb.TagNumber(17)
  set sunsetTime($fixnum.Int64 value) => $_setInt64(16, value);
  @$pb.TagNumber(17)
  $core.bool hasSunsetTime() => $_has(16);
  @$pb.TagNumber(17)
  void clearSunsetTime() => $_clearField(17);

  @$pb.TagNumber(18)
  $fixnum.Int64 get dateTimeInMills => $_getI64(17);
  @$pb.TagNumber(18)
  set dateTimeInMills($fixnum.Int64 value) => $_setInt64(17, value);
  @$pb.TagNumber(18)
  $core.bool hasDateTimeInMills() => $_has(17);
  @$pb.TagNumber(18)
  void clearDateTimeInMills() => $_clearField(18);

  @$pb.TagNumber(19)
  $core.String get avgPm25 => $_getSZ(18);
  @$pb.TagNumber(19)
  set avgPm25($core.String value) => $_setString(18, value);
  @$pb.TagNumber(19)
  $core.bool hasAvgPm25() => $_has(18);
  @$pb.TagNumber(19)
  void clearAvgPm25() => $_clearField(19);

  @$pb.TagNumber(20)
  $core.String get avgAqi => $_getSZ(19);
  @$pb.TagNumber(20)
  set avgAqi($core.String value) => $_setString(19, value);
  @$pb.TagNumber(20)
  $core.bool hasAvgAqi() => $_has(19);
  @$pb.TagNumber(20)
  void clearAvgAqi() => $_clearField(20);

  @$pb.TagNumber(21)
  $core.String get aqiLevel => $_getSZ(20);
  @$pb.TagNumber(21)
  set aqiLevel($core.String value) => $_setString(20, value);
  @$pb.TagNumber(21)
  $core.bool hasAqiLevel() => $_has(20);
  @$pb.TagNumber(21)
  void clearAqiLevel() => $_clearField(21);

  @$pb.TagNumber(22)
  $core.String get aqiCO => $_getSZ(21);
  @$pb.TagNumber(22)
  set aqiCO($core.String value) => $_setString(21, value);
  @$pb.TagNumber(22)
  $core.bool hasAqiCO() => $_has(21);
  @$pb.TagNumber(22)
  void clearAqiCO() => $_clearField(22);

  @$pb.TagNumber(23)
  $core.String get aqiNO => $_getSZ(22);
  @$pb.TagNumber(23)
  set aqiNO($core.String value) => $_setString(22, value);
  @$pb.TagNumber(23)
  $core.bool hasAqiNO() => $_has(22);
  @$pb.TagNumber(23)
  void clearAqiNO() => $_clearField(23);

  @$pb.TagNumber(24)
  $core.String get aqiNO2 => $_getSZ(23);
  @$pb.TagNumber(24)
  set aqiNO2($core.String value) => $_setString(23, value);
  @$pb.TagNumber(24)
  $core.bool hasAqiNO2() => $_has(23);
  @$pb.TagNumber(24)
  void clearAqiNO2() => $_clearField(24);

  @$pb.TagNumber(25)
  $core.String get aqiO3 => $_getSZ(24);
  @$pb.TagNumber(25)
  set aqiO3($core.String value) => $_setString(24, value);
  @$pb.TagNumber(25)
  $core.bool hasAqiO3() => $_has(24);
  @$pb.TagNumber(25)
  void clearAqiO3() => $_clearField(25);

  @$pb.TagNumber(26)
  $core.String get aqiSO => $_getSZ(25);
  @$pb.TagNumber(26)
  set aqiSO($core.String value) => $_setString(25, value);
  @$pb.TagNumber(26)
  $core.bool hasAqiSO() => $_has(25);
  @$pb.TagNumber(26)
  void clearAqiSO() => $_clearField(26);

  @$pb.TagNumber(27)
  $core.String get aqiPm10 => $_getSZ(26);
  @$pb.TagNumber(27)
  set aqiPm10($core.String value) => $_setString(26, value);
  @$pb.TagNumber(27)
  $core.bool hasAqiPm10() => $_has(26);
  @$pb.TagNumber(27)
  void clearAqiPm10() => $_clearField(27);

  @$pb.TagNumber(28)
  $pb.PbList<Alert> get alertInfo => $_getList(27);

  @$pb.TagNumber(29)
  $pb.PbList<LifeIndex> get lifeIndex => $_getList(28);

  @$pb.TagNumber(30)
  $pb.PbList<HourlyWeather> get hourlyWeather => $_getList(29);

  @$pb.TagNumber(31)
  $pb.PbList<DailyWeather> get dailyWeather => $_getList(30);
}

class DailyWeather extends $pb.GeneratedMessage {
  factory DailyWeather({
    $core.int? dayWeatherId,
    $core.int? nightWeatherId,
    $core.int? dayTemp,
    $core.int? nightTemp,
    $fixnum.Int64? dateTimeInMills,
    $fixnum.Int64? sunriseTime,
    $fixnum.Int64? sunsetTime,
  }) {
    final result = create();
    if (dayWeatherId != null) result.dayWeatherId = dayWeatherId;
    if (nightWeatherId != null) result.nightWeatherId = nightWeatherId;
    if (dayTemp != null) result.dayTemp = dayTemp;
    if (nightTemp != null) result.nightTemp = nightTemp;
    if (dateTimeInMills != null) result.dateTimeInMills = dateTimeInMills;
    if (sunriseTime != null) result.sunriseTime = sunriseTime;
    if (sunsetTime != null) result.sunsetTime = sunsetTime;
    return result;
  }

  DailyWeather._();

  factory DailyWeather.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory DailyWeather.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DailyWeather',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.weather'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'dayWeatherId')
    ..aI(2, _omitFieldNames ? '' : 'nightWeatherId')
    ..aI(3, _omitFieldNames ? '' : 'dayTemp')
    ..aI(4, _omitFieldNames ? '' : 'nightTemp')
    ..aInt64(5, _omitFieldNames ? '' : 'dateTimeInMills')
    ..aInt64(6, _omitFieldNames ? '' : 'sunriseTime')
    ..aInt64(7, _omitFieldNames ? '' : 'sunsetTime')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DailyWeather clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DailyWeather copyWith(void Function(DailyWeather) updates) =>
      super.copyWith((message) => updates(message as DailyWeather))
          as DailyWeather;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static DailyWeather create() => DailyWeather._();
  @$core.override
  DailyWeather createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static DailyWeather getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DailyWeather>(create);
  static DailyWeather? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get dayWeatherId => $_getIZ(0);
  @$pb.TagNumber(1)
  set dayWeatherId($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDayWeatherId() => $_has(0);
  @$pb.TagNumber(1)
  void clearDayWeatherId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get nightWeatherId => $_getIZ(1);
  @$pb.TagNumber(2)
  set nightWeatherId($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasNightWeatherId() => $_has(1);
  @$pb.TagNumber(2)
  void clearNightWeatherId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get dayTemp => $_getIZ(2);
  @$pb.TagNumber(3)
  set dayTemp($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDayTemp() => $_has(2);
  @$pb.TagNumber(3)
  void clearDayTemp() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get nightTemp => $_getIZ(3);
  @$pb.TagNumber(4)
  set nightTemp($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasNightTemp() => $_has(3);
  @$pb.TagNumber(4)
  void clearNightTemp() => $_clearField(4);

  @$pb.TagNumber(5)
  $fixnum.Int64 get dateTimeInMills => $_getI64(4);
  @$pb.TagNumber(5)
  set dateTimeInMills($fixnum.Int64 value) => $_setInt64(4, value);
  @$pb.TagNumber(5)
  $core.bool hasDateTimeInMills() => $_has(4);
  @$pb.TagNumber(5)
  void clearDateTimeInMills() => $_clearField(5);

  @$pb.TagNumber(6)
  $fixnum.Int64 get sunriseTime => $_getI64(5);
  @$pb.TagNumber(6)
  set sunriseTime($fixnum.Int64 value) => $_setInt64(5, value);
  @$pb.TagNumber(6)
  $core.bool hasSunriseTime() => $_has(5);
  @$pb.TagNumber(6)
  void clearSunriseTime() => $_clearField(6);

  @$pb.TagNumber(7)
  $fixnum.Int64 get sunsetTime => $_getI64(6);
  @$pb.TagNumber(7)
  set sunsetTime($fixnum.Int64 value) => $_setInt64(6, value);
  @$pb.TagNumber(7)
  $core.bool hasSunsetTime() => $_has(6);
  @$pb.TagNumber(7)
  void clearSunsetTime() => $_clearField(7);
}

class HourlyWeather extends $pb.GeneratedMessage {
  factory HourlyWeather({
    $fixnum.Int64? hour,
    $core.int? temp,
    $core.int? weatherId,
    $core.String? rainProbability,
  }) {
    final result = create();
    if (hour != null) result.hour = hour;
    if (temp != null) result.temp = temp;
    if (weatherId != null) result.weatherId = weatherId;
    if (rainProbability != null) result.rainProbability = rainProbability;
    return result;
  }

  HourlyWeather._();

  factory HourlyWeather.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory HourlyWeather.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'HourlyWeather',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.weather'),
      createEmptyInstance: create)
    ..aInt64(1, _omitFieldNames ? '' : 'hour')
    ..aI(2, _omitFieldNames ? '' : 'temp')
    ..aI(3, _omitFieldNames ? '' : 'weatherId')
    ..aOS(4, _omitFieldNames ? '' : 'rainProbability')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HourlyWeather clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HourlyWeather copyWith(void Function(HourlyWeather) updates) =>
      super.copyWith((message) => updates(message as HourlyWeather))
          as HourlyWeather;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static HourlyWeather create() => HourlyWeather._();
  @$core.override
  HourlyWeather createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static HourlyWeather getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<HourlyWeather>(create);
  static HourlyWeather? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get hour => $_getI64(0);
  @$pb.TagNumber(1)
  set hour($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasHour() => $_has(0);
  @$pb.TagNumber(1)
  void clearHour() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get temp => $_getIZ(1);
  @$pb.TagNumber(2)
  set temp($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTemp() => $_has(1);
  @$pb.TagNumber(2)
  void clearTemp() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get weatherId => $_getIZ(2);
  @$pb.TagNumber(3)
  set weatherId($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasWeatherId() => $_has(2);
  @$pb.TagNumber(3)
  void clearWeatherId() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get rainProbability => $_getSZ(3);
  @$pb.TagNumber(4)
  set rainProbability($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasRainProbability() => $_has(3);
  @$pb.TagNumber(4)
  void clearRainProbability() => $_clearField(4);
}

class AttendCity extends $pb.GeneratedMessage {
  factory AttendCity({
    $core.String? cityCode,
    $core.String? cityName,
    $core.String? cityNameEn,
    $core.String? countryEn,
    $core.String? provinceCn,
    $core.String? provinceEn,
    $core.String? parentCityCode,
    $core.String? timeZone,
    $core.String? unit,
    $core.String? weatherId,
    $core.String? temp,
    $core.int? isLocalCity,
    $core.String? aqiLevelStr,
  }) {
    final result = create();
    if (cityCode != null) result.cityCode = cityCode;
    if (cityName != null) result.cityName = cityName;
    if (cityNameEn != null) result.cityNameEn = cityNameEn;
    if (countryEn != null) result.countryEn = countryEn;
    if (provinceCn != null) result.provinceCn = provinceCn;
    if (provinceEn != null) result.provinceEn = provinceEn;
    if (parentCityCode != null) result.parentCityCode = parentCityCode;
    if (timeZone != null) result.timeZone = timeZone;
    if (unit != null) result.unit = unit;
    if (weatherId != null) result.weatherId = weatherId;
    if (temp != null) result.temp = temp;
    if (isLocalCity != null) result.isLocalCity = isLocalCity;
    if (aqiLevelStr != null) result.aqiLevelStr = aqiLevelStr;
    return result;
  }

  AttendCity._();

  factory AttendCity.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory AttendCity.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AttendCity',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.weather'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'cityCode')
    ..aOS(2, _omitFieldNames ? '' : 'cityName')
    ..aOS(3, _omitFieldNames ? '' : 'cityNameEn')
    ..aOS(4, _omitFieldNames ? '' : 'countryEn')
    ..aOS(5, _omitFieldNames ? '' : 'provinceCn')
    ..aOS(6, _omitFieldNames ? '' : 'provinceEn')
    ..aOS(7, _omitFieldNames ? '' : 'parentCityCode')
    ..aOS(8, _omitFieldNames ? '' : 'timeZone')
    ..aOS(9, _omitFieldNames ? '' : 'unit')
    ..aOS(10, _omitFieldNames ? '' : 'weatherId')
    ..aOS(11, _omitFieldNames ? '' : 'temp')
    ..aI(12, _omitFieldNames ? '' : 'isLocalCity')
    ..aOS(13, _omitFieldNames ? '' : 'aqiLevelStr')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AttendCity clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AttendCity copyWith(void Function(AttendCity) updates) =>
      super.copyWith((message) => updates(message as AttendCity)) as AttendCity;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static AttendCity create() => AttendCity._();
  @$core.override
  AttendCity createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static AttendCity getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AttendCity>(create);
  static AttendCity? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get cityCode => $_getSZ(0);
  @$pb.TagNumber(1)
  set cityCode($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCityCode() => $_has(0);
  @$pb.TagNumber(1)
  void clearCityCode() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get cityName => $_getSZ(1);
  @$pb.TagNumber(2)
  set cityName($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCityName() => $_has(1);
  @$pb.TagNumber(2)
  void clearCityName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get cityNameEn => $_getSZ(2);
  @$pb.TagNumber(3)
  set cityNameEn($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCityNameEn() => $_has(2);
  @$pb.TagNumber(3)
  void clearCityNameEn() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get countryEn => $_getSZ(3);
  @$pb.TagNumber(4)
  set countryEn($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasCountryEn() => $_has(3);
  @$pb.TagNumber(4)
  void clearCountryEn() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get provinceCn => $_getSZ(4);
  @$pb.TagNumber(5)
  set provinceCn($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasProvinceCn() => $_has(4);
  @$pb.TagNumber(5)
  void clearProvinceCn() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get provinceEn => $_getSZ(5);
  @$pb.TagNumber(6)
  set provinceEn($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasProvinceEn() => $_has(5);
  @$pb.TagNumber(6)
  void clearProvinceEn() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get parentCityCode => $_getSZ(6);
  @$pb.TagNumber(7)
  set parentCityCode($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasParentCityCode() => $_has(6);
  @$pb.TagNumber(7)
  void clearParentCityCode() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get timeZone => $_getSZ(7);
  @$pb.TagNumber(8)
  set timeZone($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasTimeZone() => $_has(7);
  @$pb.TagNumber(8)
  void clearTimeZone() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get unit => $_getSZ(8);
  @$pb.TagNumber(9)
  set unit($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasUnit() => $_has(8);
  @$pb.TagNumber(9)
  void clearUnit() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.String get weatherId => $_getSZ(9);
  @$pb.TagNumber(10)
  set weatherId($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasWeatherId() => $_has(9);
  @$pb.TagNumber(10)
  void clearWeatherId() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.String get temp => $_getSZ(10);
  @$pb.TagNumber(11)
  set temp($core.String value) => $_setString(10, value);
  @$pb.TagNumber(11)
  $core.bool hasTemp() => $_has(10);
  @$pb.TagNumber(11)
  void clearTemp() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.int get isLocalCity => $_getIZ(11);
  @$pb.TagNumber(12)
  set isLocalCity($core.int value) => $_setSignedInt32(11, value);
  @$pb.TagNumber(12)
  $core.bool hasIsLocalCity() => $_has(11);
  @$pb.TagNumber(12)
  void clearIsLocalCity() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.String get aqiLevelStr => $_getSZ(12);
  @$pb.TagNumber(13)
  set aqiLevelStr($core.String value) => $_setString(12, value);
  @$pb.TagNumber(13)
  $core.bool hasAqiLevelStr() => $_has(12);
  @$pb.TagNumber(13)
  void clearAqiLevelStr() => $_clearField(13);
}

class CityListResponse extends $pb.GeneratedMessage {
  factory CityListResponse({
    $core.int? errorCode,
    $core.Iterable<AttendCity>? data,
    $core.int? syncType,
    $core.String? language,
    $core.bool? enable,
    $fixnum.Int64? modifyDataTime,
    $core.bool? editEnable,
    $core.int? isLinked,
  }) {
    final result = create();
    if (errorCode != null) result.errorCode = errorCode;
    if (data != null) result.data.addAll(data);
    if (syncType != null) result.syncType = syncType;
    if (language != null) result.language = language;
    if (enable != null) result.enable = enable;
    if (modifyDataTime != null) result.modifyDataTime = modifyDataTime;
    if (editEnable != null) result.editEnable = editEnable;
    if (isLinked != null) result.isLinked = isLinked;
    return result;
  }

  CityListResponse._();

  factory CityListResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory CityListResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CityListResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.weather'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'errorCode')
    ..pPM<AttendCity>(2, _omitFieldNames ? '' : 'data',
        subBuilder: AttendCity.create)
    ..aI(3, _omitFieldNames ? '' : 'syncType')
    ..aOS(4, _omitFieldNames ? '' : 'language')
    ..aOB(5, _omitFieldNames ? '' : 'enable')
    ..aInt64(6, _omitFieldNames ? '' : 'modifyDataTime')
    ..aOB(7, _omitFieldNames ? '' : 'editEnable')
    ..aI(8, _omitFieldNames ? '' : 'isLinked')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CityListResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CityListResponse copyWith(void Function(CityListResponse) updates) =>
      super.copyWith((message) => updates(message as CityListResponse))
          as CityListResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static CityListResponse create() => CityListResponse._();
  @$core.override
  CityListResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static CityListResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CityListResponse>(create);
  static CityListResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get errorCode => $_getIZ(0);
  @$pb.TagNumber(1)
  set errorCode($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasErrorCode() => $_has(0);
  @$pb.TagNumber(1)
  void clearErrorCode() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<AttendCity> get data => $_getList(1);

  @$pb.TagNumber(3)
  $core.int get syncType => $_getIZ(2);
  @$pb.TagNumber(3)
  set syncType($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSyncType() => $_has(2);
  @$pb.TagNumber(3)
  void clearSyncType() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get language => $_getSZ(3);
  @$pb.TagNumber(4)
  set language($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasLanguage() => $_has(3);
  @$pb.TagNumber(4)
  void clearLanguage() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.bool get enable => $_getBF(4);
  @$pb.TagNumber(5)
  set enable($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasEnable() => $_has(4);
  @$pb.TagNumber(5)
  void clearEnable() => $_clearField(5);

  @$pb.TagNumber(6)
  $fixnum.Int64 get modifyDataTime => $_getI64(5);
  @$pb.TagNumber(6)
  set modifyDataTime($fixnum.Int64 value) => $_setInt64(5, value);
  @$pb.TagNumber(6)
  $core.bool hasModifyDataTime() => $_has(5);
  @$pb.TagNumber(6)
  void clearModifyDataTime() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.bool get editEnable => $_getBF(6);
  @$pb.TagNumber(7)
  set editEnable($core.bool value) => $_setBool(6, value);
  @$pb.TagNumber(7)
  $core.bool hasEditEnable() => $_has(6);
  @$pb.TagNumber(7)
  void clearEditEnable() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.int get isLinked => $_getIZ(7);
  @$pb.TagNumber(8)
  set isLinked($core.int value) => $_setSignedInt32(7, value);
  @$pb.TagNumber(8)
  $core.bool hasIsLinked() => $_has(7);
  @$pb.TagNumber(8)
  void clearIsLinked() => $_clearField(8);
}

class WeatherDetailResponse extends $pb.GeneratedMessage {
  factory WeatherDetailResponse({
    $core.int? errorCode,
    $core.String? locationKey,
    WeatherInfo? data,
    $core.String? language,
  }) {
    final result = create();
    if (errorCode != null) result.errorCode = errorCode;
    if (locationKey != null) result.locationKey = locationKey;
    if (data != null) result.data = data;
    if (language != null) result.language = language;
    return result;
  }

  WeatherDetailResponse._();

  factory WeatherDetailResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory WeatherDetailResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'WeatherDetailResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.weather'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'errorCode')
    ..aOS(2, _omitFieldNames ? '' : 'locationKey')
    ..aOM<WeatherInfo>(3, _omitFieldNames ? '' : 'data',
        subBuilder: WeatherInfo.create)
    ..aOS(4, _omitFieldNames ? '' : 'language')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WeatherDetailResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WeatherDetailResponse copyWith(
          void Function(WeatherDetailResponse) updates) =>
      super.copyWith((message) => updates(message as WeatherDetailResponse))
          as WeatherDetailResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static WeatherDetailResponse create() => WeatherDetailResponse._();
  @$core.override
  WeatherDetailResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static WeatherDetailResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<WeatherDetailResponse>(create);
  static WeatherDetailResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get errorCode => $_getIZ(0);
  @$pb.TagNumber(1)
  set errorCode($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasErrorCode() => $_has(0);
  @$pb.TagNumber(1)
  void clearErrorCode() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get locationKey => $_getSZ(1);
  @$pb.TagNumber(2)
  set locationKey($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLocationKey() => $_has(1);
  @$pb.TagNumber(2)
  void clearLocationKey() => $_clearField(2);

  @$pb.TagNumber(3)
  WeatherInfo get data => $_getN(2);
  @$pb.TagNumber(3)
  set data(WeatherInfo value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasData() => $_has(2);
  @$pb.TagNumber(3)
  void clearData() => $_clearField(3);
  @$pb.TagNumber(3)
  WeatherInfo ensureData() => $_ensure(2);

  @$pb.TagNumber(4)
  $core.String get language => $_getSZ(3);
  @$pb.TagNumber(4)
  set language($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasLanguage() => $_has(3);
  @$pb.TagNumber(4)
  void clearLanguage() => $_clearField(4);
}

class Alert extends $pb.GeneratedMessage {
  factory Alert({
    $core.String? alertsHomeDescription,
    $core.String? alertsDescription,
    $core.String? alertsContent,
    $core.String? alertsSource,
    $core.int? alertsLevel,
    $fixnum.Int64? expiredTime,
  }) {
    final result = create();
    if (alertsHomeDescription != null)
      result.alertsHomeDescription = alertsHomeDescription;
    if (alertsDescription != null) result.alertsDescription = alertsDescription;
    if (alertsContent != null) result.alertsContent = alertsContent;
    if (alertsSource != null) result.alertsSource = alertsSource;
    if (alertsLevel != null) result.alertsLevel = alertsLevel;
    if (expiredTime != null) result.expiredTime = expiredTime;
    return result;
  }

  Alert._();

  factory Alert.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory Alert.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Alert',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.weather'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'alertsHomeDescription')
    ..aOS(2, _omitFieldNames ? '' : 'alertsDescription')
    ..aOS(3, _omitFieldNames ? '' : 'alertsContent')
    ..aOS(4, _omitFieldNames ? '' : 'alertsSource')
    ..aI(5, _omitFieldNames ? '' : 'alertsLevel')
    ..aInt64(6, _omitFieldNames ? '' : 'expiredTime')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Alert clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Alert copyWith(void Function(Alert) updates) =>
      super.copyWith((message) => updates(message as Alert)) as Alert;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static Alert create() => Alert._();
  @$core.override
  Alert createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static Alert getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Alert>(create);
  static Alert? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get alertsHomeDescription => $_getSZ(0);
  @$pb.TagNumber(1)
  set alertsHomeDescription($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAlertsHomeDescription() => $_has(0);
  @$pb.TagNumber(1)
  void clearAlertsHomeDescription() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get alertsDescription => $_getSZ(1);
  @$pb.TagNumber(2)
  set alertsDescription($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAlertsDescription() => $_has(1);
  @$pb.TagNumber(2)
  void clearAlertsDescription() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get alertsContent => $_getSZ(2);
  @$pb.TagNumber(3)
  set alertsContent($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasAlertsContent() => $_has(2);
  @$pb.TagNumber(3)
  void clearAlertsContent() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get alertsSource => $_getSZ(3);
  @$pb.TagNumber(4)
  set alertsSource($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasAlertsSource() => $_has(3);
  @$pb.TagNumber(4)
  void clearAlertsSource() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get alertsLevel => $_getIZ(4);
  @$pb.TagNumber(5)
  set alertsLevel($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasAlertsLevel() => $_has(4);
  @$pb.TagNumber(5)
  void clearAlertsLevel() => $_clearField(5);

  @$pb.TagNumber(6)
  $fixnum.Int64 get expiredTime => $_getI64(5);
  @$pb.TagNumber(6)
  set expiredTime($fixnum.Int64 value) => $_setInt64(5, value);
  @$pb.TagNumber(6)
  $core.bool hasExpiredTime() => $_has(5);
  @$pb.TagNumber(6)
  void clearExpiredTime() => $_clearField(6);
}

class LifeIndex extends $pb.GeneratedMessage {
  factory LifeIndex({
    $core.String? name,
    $core.int? pos,
    $core.int? type,
    $core.String? level,
  }) {
    final result = create();
    if (name != null) result.name = name;
    if (pos != null) result.pos = pos;
    if (type != null) result.type = type;
    if (level != null) result.level = level;
    return result;
  }

  LifeIndex._();

  factory LifeIndex.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory LifeIndex.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LifeIndex',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.weather'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..aI(2, _omitFieldNames ? '' : 'pos')
    ..aI(3, _omitFieldNames ? '' : 'type')
    ..aOS(4, _omitFieldNames ? '' : 'level')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LifeIndex clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LifeIndex copyWith(void Function(LifeIndex) updates) =>
      super.copyWith((message) => updates(message as LifeIndex)) as LifeIndex;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static LifeIndex create() => LifeIndex._();
  @$core.override
  LifeIndex createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static LifeIndex getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<LifeIndex>(create);
  static LifeIndex? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get pos => $_getIZ(1);
  @$pb.TagNumber(2)
  set pos($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPos() => $_has(1);
  @$pb.TagNumber(2)
  void clearPos() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get type => $_getIZ(2);
  @$pb.TagNumber(3)
  set type($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasType() => $_has(2);
  @$pb.TagNumber(3)
  void clearType() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get level => $_getSZ(3);
  @$pb.TagNumber(4)
  set level($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasLevel() => $_has(3);
  @$pb.TagNumber(4)
  void clearLevel() => $_clearField(4);
}

class BandWeather extends $pb.GeneratedMessage {
  factory BandWeather({
    $core.int? errorCode,
    $core.Iterable<BandCityWeather>? data,
    $core.int? syncType,
    $core.String? language,
  }) {
    final result = create();
    if (errorCode != null) result.errorCode = errorCode;
    if (data != null) result.data.addAll(data);
    if (syncType != null) result.syncType = syncType;
    if (language != null) result.language = language;
    return result;
  }

  BandWeather._();

  factory BandWeather.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory BandWeather.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'BandWeather',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.weather'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'errorCode')
    ..pPM<BandCityWeather>(2, _omitFieldNames ? '' : 'data',
        subBuilder: BandCityWeather.create)
    ..aI(3, _omitFieldNames ? '' : 'syncType')
    ..aOS(4, _omitFieldNames ? '' : 'language')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BandWeather clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BandWeather copyWith(void Function(BandWeather) updates) =>
      super.copyWith((message) => updates(message as BandWeather))
          as BandWeather;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static BandWeather create() => BandWeather._();
  @$core.override
  BandWeather createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static BandWeather getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<BandWeather>(create);
  static BandWeather? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get errorCode => $_getIZ(0);
  @$pb.TagNumber(1)
  set errorCode($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasErrorCode() => $_has(0);
  @$pb.TagNumber(1)
  void clearErrorCode() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<BandCityWeather> get data => $_getList(1);

  @$pb.TagNumber(3)
  $core.int get syncType => $_getIZ(2);
  @$pb.TagNumber(3)
  set syncType($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSyncType() => $_has(2);
  @$pb.TagNumber(3)
  void clearSyncType() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get language => $_getSZ(3);
  @$pb.TagNumber(4)
  set language($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasLanguage() => $_has(3);
  @$pb.TagNumber(4)
  void clearLanguage() => $_clearField(4);
}

class BandCityWeather extends $pb.GeneratedMessage {
  factory BandCityWeather({
    $core.String? cityCode,
    $core.String? cityName,
    $core.String? cityNameEn,
    $core.String? countryEn,
    $core.String? provinceCn,
    $core.String? provinceEn,
    $core.String? parentCityCode,
    $core.String? timeZone,
    $core.String? unit,
    $core.String? weatherId,
    $core.String? temp,
    $core.int? isLocalCity,
    $core.String? aqiLevelStr,
    $core.String? realFeelTemp,
    $core.String? windPower,
    $core.int? windDegrees,
    $core.String? windDirection,
    $core.int? uvIndex,
    $core.Iterable<DailyWeather>? weathers,
  }) {
    final result = create();
    if (cityCode != null) result.cityCode = cityCode;
    if (cityName != null) result.cityName = cityName;
    if (cityNameEn != null) result.cityNameEn = cityNameEn;
    if (countryEn != null) result.countryEn = countryEn;
    if (provinceCn != null) result.provinceCn = provinceCn;
    if (provinceEn != null) result.provinceEn = provinceEn;
    if (parentCityCode != null) result.parentCityCode = parentCityCode;
    if (timeZone != null) result.timeZone = timeZone;
    if (unit != null) result.unit = unit;
    if (weatherId != null) result.weatherId = weatherId;
    if (temp != null) result.temp = temp;
    if (isLocalCity != null) result.isLocalCity = isLocalCity;
    if (aqiLevelStr != null) result.aqiLevelStr = aqiLevelStr;
    if (realFeelTemp != null) result.realFeelTemp = realFeelTemp;
    if (windPower != null) result.windPower = windPower;
    if (windDegrees != null) result.windDegrees = windDegrees;
    if (windDirection != null) result.windDirection = windDirection;
    if (uvIndex != null) result.uvIndex = uvIndex;
    if (weathers != null) result.weathers.addAll(weathers);
    return result;
  }

  BandCityWeather._();

  factory BandCityWeather.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory BandCityWeather.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'BandCityWeather',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.weather'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'cityCode')
    ..aOS(2, _omitFieldNames ? '' : 'cityName')
    ..aOS(3, _omitFieldNames ? '' : 'cityNameEn')
    ..aOS(4, _omitFieldNames ? '' : 'countryEn')
    ..aOS(5, _omitFieldNames ? '' : 'provinceCn')
    ..aOS(6, _omitFieldNames ? '' : 'provinceEn')
    ..aOS(7, _omitFieldNames ? '' : 'parentCityCode')
    ..aOS(8, _omitFieldNames ? '' : 'timeZone')
    ..aOS(9, _omitFieldNames ? '' : 'unit')
    ..aOS(10, _omitFieldNames ? '' : 'weatherId')
    ..aOS(11, _omitFieldNames ? '' : 'temp')
    ..aI(12, _omitFieldNames ? '' : 'isLocalCity')
    ..aOS(13, _omitFieldNames ? '' : 'aqiLevelStr')
    ..aOS(14, _omitFieldNames ? '' : 'realFeelTemp')
    ..aOS(15, _omitFieldNames ? '' : 'windPower')
    ..aI(16, _omitFieldNames ? '' : 'windDegrees')
    ..aOS(17, _omitFieldNames ? '' : 'windDirection')
    ..aI(18, _omitFieldNames ? '' : 'uvIndex')
    ..pPM<DailyWeather>(20, _omitFieldNames ? '' : 'weathers',
        subBuilder: DailyWeather.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BandCityWeather clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BandCityWeather copyWith(void Function(BandCityWeather) updates) =>
      super.copyWith((message) => updates(message as BandCityWeather))
          as BandCityWeather;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static BandCityWeather create() => BandCityWeather._();
  @$core.override
  BandCityWeather createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static BandCityWeather getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<BandCityWeather>(create);
  static BandCityWeather? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get cityCode => $_getSZ(0);
  @$pb.TagNumber(1)
  set cityCode($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCityCode() => $_has(0);
  @$pb.TagNumber(1)
  void clearCityCode() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get cityName => $_getSZ(1);
  @$pb.TagNumber(2)
  set cityName($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCityName() => $_has(1);
  @$pb.TagNumber(2)
  void clearCityName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get cityNameEn => $_getSZ(2);
  @$pb.TagNumber(3)
  set cityNameEn($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCityNameEn() => $_has(2);
  @$pb.TagNumber(3)
  void clearCityNameEn() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get countryEn => $_getSZ(3);
  @$pb.TagNumber(4)
  set countryEn($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasCountryEn() => $_has(3);
  @$pb.TagNumber(4)
  void clearCountryEn() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get provinceCn => $_getSZ(4);
  @$pb.TagNumber(5)
  set provinceCn($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasProvinceCn() => $_has(4);
  @$pb.TagNumber(5)
  void clearProvinceCn() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get provinceEn => $_getSZ(5);
  @$pb.TagNumber(6)
  set provinceEn($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasProvinceEn() => $_has(5);
  @$pb.TagNumber(6)
  void clearProvinceEn() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get parentCityCode => $_getSZ(6);
  @$pb.TagNumber(7)
  set parentCityCode($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasParentCityCode() => $_has(6);
  @$pb.TagNumber(7)
  void clearParentCityCode() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get timeZone => $_getSZ(7);
  @$pb.TagNumber(8)
  set timeZone($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasTimeZone() => $_has(7);
  @$pb.TagNumber(8)
  void clearTimeZone() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get unit => $_getSZ(8);
  @$pb.TagNumber(9)
  set unit($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasUnit() => $_has(8);
  @$pb.TagNumber(9)
  void clearUnit() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.String get weatherId => $_getSZ(9);
  @$pb.TagNumber(10)
  set weatherId($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasWeatherId() => $_has(9);
  @$pb.TagNumber(10)
  void clearWeatherId() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.String get temp => $_getSZ(10);
  @$pb.TagNumber(11)
  set temp($core.String value) => $_setString(10, value);
  @$pb.TagNumber(11)
  $core.bool hasTemp() => $_has(10);
  @$pb.TagNumber(11)
  void clearTemp() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.int get isLocalCity => $_getIZ(11);
  @$pb.TagNumber(12)
  set isLocalCity($core.int value) => $_setSignedInt32(11, value);
  @$pb.TagNumber(12)
  $core.bool hasIsLocalCity() => $_has(11);
  @$pb.TagNumber(12)
  void clearIsLocalCity() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.String get aqiLevelStr => $_getSZ(12);
  @$pb.TagNumber(13)
  set aqiLevelStr($core.String value) => $_setString(12, value);
  @$pb.TagNumber(13)
  $core.bool hasAqiLevelStr() => $_has(12);
  @$pb.TagNumber(13)
  void clearAqiLevelStr() => $_clearField(13);

  @$pb.TagNumber(14)
  $core.String get realFeelTemp => $_getSZ(13);
  @$pb.TagNumber(14)
  set realFeelTemp($core.String value) => $_setString(13, value);
  @$pb.TagNumber(14)
  $core.bool hasRealFeelTemp() => $_has(13);
  @$pb.TagNumber(14)
  void clearRealFeelTemp() => $_clearField(14);

  @$pb.TagNumber(15)
  $core.String get windPower => $_getSZ(14);
  @$pb.TagNumber(15)
  set windPower($core.String value) => $_setString(14, value);
  @$pb.TagNumber(15)
  $core.bool hasWindPower() => $_has(14);
  @$pb.TagNumber(15)
  void clearWindPower() => $_clearField(15);

  @$pb.TagNumber(16)
  $core.int get windDegrees => $_getIZ(15);
  @$pb.TagNumber(16)
  set windDegrees($core.int value) => $_setSignedInt32(15, value);
  @$pb.TagNumber(16)
  $core.bool hasWindDegrees() => $_has(15);
  @$pb.TagNumber(16)
  void clearWindDegrees() => $_clearField(16);

  @$pb.TagNumber(17)
  $core.String get windDirection => $_getSZ(16);
  @$pb.TagNumber(17)
  set windDirection($core.String value) => $_setString(16, value);
  @$pb.TagNumber(17)
  $core.bool hasWindDirection() => $_has(16);
  @$pb.TagNumber(17)
  void clearWindDirection() => $_clearField(17);

  @$pb.TagNumber(18)
  $core.int get uvIndex => $_getIZ(17);
  @$pb.TagNumber(18)
  set uvIndex($core.int value) => $_setSignedInt32(17, value);
  @$pb.TagNumber(18)
  $core.bool hasUvIndex() => $_has(17);
  @$pb.TagNumber(18)
  void clearUvIndex() => $_clearField(18);

  @$pb.TagNumber(20)
  $pb.PbList<DailyWeather> get weathers => $_getList(18);
}

class CityListRequest extends $pb.GeneratedMessage {
  factory CityListRequest({
    $core.int? syncType,
    $core.String? language,
  }) {
    final result = create();
    if (syncType != null) result.syncType = syncType;
    if (language != null) result.language = language;
    return result;
  }

  CityListRequest._();

  factory CityListRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory CityListRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CityListRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.weather'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'syncType')
    ..aOS(2, _omitFieldNames ? '' : 'language')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CityListRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CityListRequest copyWith(void Function(CityListRequest) updates) =>
      super.copyWith((message) => updates(message as CityListRequest))
          as CityListRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static CityListRequest create() => CityListRequest._();
  @$core.override
  CityListRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static CityListRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CityListRequest>(create);
  static CityListRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get syncType => $_getIZ(0);
  @$pb.TagNumber(1)
  set syncType($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSyncType() => $_has(0);
  @$pb.TagNumber(1)
  void clearSyncType() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get language => $_getSZ(1);
  @$pb.TagNumber(2)
  set language($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLanguage() => $_has(1);
  @$pb.TagNumber(2)
  void clearLanguage() => $_clearField(2);
}

class WeatherDetailRequest extends $pb.GeneratedMessage {
  factory WeatherDetailRequest({
    $core.String? locationKey,
    $core.String? language,
  }) {
    final result = create();
    if (locationKey != null) result.locationKey = locationKey;
    if (language != null) result.language = language;
    return result;
  }

  WeatherDetailRequest._();

  factory WeatherDetailRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory WeatherDetailRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'WeatherDetailRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.weather'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'locationKey')
    ..aOS(3, _omitFieldNames ? '' : 'language')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WeatherDetailRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WeatherDetailRequest copyWith(void Function(WeatherDetailRequest) updates) =>
      super.copyWith((message) => updates(message as WeatherDetailRequest))
          as WeatherDetailRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static WeatherDetailRequest create() => WeatherDetailRequest._();
  @$core.override
  WeatherDetailRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static WeatherDetailRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<WeatherDetailRequest>(create);
  static WeatherDetailRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get locationKey => $_getSZ(0);
  @$pb.TagNumber(1)
  set locationKey($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasLocationKey() => $_has(0);
  @$pb.TagNumber(1)
  void clearLocationKey() => $_clearField(1);

  @$pb.TagNumber(3)
  $core.String get language => $_getSZ(1);
  @$pb.TagNumber(3)
  set language($core.String value) => $_setString(1, value);
  @$pb.TagNumber(3)
  $core.bool hasLanguage() => $_has(1);
  @$pb.TagNumber(3)
  void clearLanguage() => $_clearField(3);
}

class SyncAttendCity extends $pb.GeneratedMessage {
  factory SyncAttendCity({
    $core.Iterable<AttendCity>? data,
    $core.String? language,
    $fixnum.Int64? modifyDataTime,
    $core.int? isLinked,
  }) {
    final result = create();
    if (data != null) result.data.addAll(data);
    if (language != null) result.language = language;
    if (modifyDataTime != null) result.modifyDataTime = modifyDataTime;
    if (isLinked != null) result.isLinked = isLinked;
    return result;
  }

  SyncAttendCity._();

  factory SyncAttendCity.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SyncAttendCity.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SyncAttendCity',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'oplus.weather'),
      createEmptyInstance: create)
    ..pPM<AttendCity>(1, _omitFieldNames ? '' : 'data',
        subBuilder: AttendCity.create)
    ..aOS(2, _omitFieldNames ? '' : 'language')
    ..aInt64(3, _omitFieldNames ? '' : 'modifyDataTime')
    ..aI(4, _omitFieldNames ? '' : 'isLinked')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SyncAttendCity clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SyncAttendCity copyWith(void Function(SyncAttendCity) updates) =>
      super.copyWith((message) => updates(message as SyncAttendCity))
          as SyncAttendCity;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SyncAttendCity create() => SyncAttendCity._();
  @$core.override
  SyncAttendCity createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static SyncAttendCity getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SyncAttendCity>(create);
  static SyncAttendCity? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<AttendCity> get data => $_getList(0);

  @$pb.TagNumber(2)
  $core.String get language => $_getSZ(1);
  @$pb.TagNumber(2)
  set language($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLanguage() => $_has(1);
  @$pb.TagNumber(2)
  void clearLanguage() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get modifyDataTime => $_getI64(2);
  @$pb.TagNumber(3)
  set modifyDataTime($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasModifyDataTime() => $_has(2);
  @$pb.TagNumber(3)
  void clearModifyDataTime() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get isLinked => $_getIZ(3);
  @$pb.TagNumber(4)
  set isLinked($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasIsLinked() => $_has(3);
  @$pb.TagNumber(4)
  void clearIsLinked() => $_clearField(4);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
