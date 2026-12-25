// This is a generated file - do not edit.
//
// Generated from weather.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports
// ignore_for_file: unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use weatherInfoDescriptor instead')
const WeatherInfo$json = {
  '1': 'WeatherInfo',
  '2': [
    {'1': 'city_code', '3': 1, '4': 1, '5': 9, '10': 'cityCode'},
    {'1': 'city_name', '3': 2, '4': 1, '5': 9, '10': 'cityName'},
    {'1': 'time_zone', '3': 3, '4': 1, '5': 9, '10': 'timeZone'},
    {'1': 'weather_id', '3': 4, '4': 1, '5': 5, '10': 'weatherId'},
    {'1': 'temp', '3': 5, '4': 1, '5': 5, '10': 'temp'},
    {'1': 'real_feel_temp', '3': 6, '4': 1, '5': 9, '10': 'realFeelTemp'},
    {'1': 'wind_power', '3': 7, '4': 1, '5': 9, '10': 'windPower'},
    {'1': 'wind_degrees', '3': 8, '4': 1, '5': 5, '10': 'windDegrees'},
    {'1': 'wind_direction', '3': 9, '4': 1, '5': 9, '10': 'windDirection'},
    {'1': 'uv_index', '3': 10, '4': 1, '5': 5, '10': 'uvIndex'},
    {'1': 'uv_desc', '3': 11, '4': 1, '5': 9, '10': 'uvDesc'},
    {'1': 'humidity', '3': 12, '4': 1, '5': 9, '10': 'humidity'},
    {'1': 'visibility', '3': 13, '4': 1, '5': 9, '10': 'visibility'},
    {'1': 'pressure', '3': 14, '4': 1, '5': 9, '10': 'pressure'},
    {'1': 'rain_probability', '3': 15, '4': 1, '5': 9, '10': 'rainProbability'},
    {'1': 'sunrise_time', '3': 16, '4': 1, '5': 3, '10': 'sunriseTime'},
    {'1': 'sunset_time', '3': 17, '4': 1, '5': 3, '10': 'sunsetTime'},
    {
      '1': 'date_time_in_mills',
      '3': 18,
      '4': 1,
      '5': 3,
      '10': 'dateTimeInMills'
    },
    {'1': 'avg_pm25', '3': 19, '4': 1, '5': 9, '10': 'avgPm25'},
    {'1': 'avg_aqi', '3': 20, '4': 1, '5': 9, '10': 'avgAqi'},
    {'1': 'aqi_level', '3': 21, '4': 1, '5': 9, '10': 'aqiLevel'},
    {'1': 'aqi_c_o', '3': 22, '4': 1, '5': 9, '10': 'aqiCO'},
    {'1': 'aqi_n_o', '3': 23, '4': 1, '5': 9, '10': 'aqiNO'},
    {'1': 'aqi_n_o2', '3': 24, '4': 1, '5': 9, '10': 'aqiNO2'},
    {'1': 'aqi_o3', '3': 25, '4': 1, '5': 9, '10': 'aqiO3'},
    {'1': 'aqi_s_o', '3': 26, '4': 1, '5': 9, '10': 'aqiSO'},
    {'1': 'aqi_pm10', '3': 27, '4': 1, '5': 9, '10': 'aqiPm10'},
    {
      '1': 'alert_info',
      '3': 28,
      '4': 3,
      '5': 11,
      '6': '.oplus.weather.Alert',
      '10': 'alertInfo'
    },
    {
      '1': 'life_index',
      '3': 29,
      '4': 3,
      '5': 11,
      '6': '.oplus.weather.LifeIndex',
      '10': 'lifeIndex'
    },
    {
      '1': 'hourly_weather',
      '3': 30,
      '4': 3,
      '5': 11,
      '6': '.oplus.weather.HourlyWeather',
      '10': 'hourlyWeather'
    },
    {
      '1': 'daily_weather',
      '3': 31,
      '4': 3,
      '5': 11,
      '6': '.oplus.weather.DailyWeather',
      '10': 'dailyWeather'
    },
  ],
};

/// Descriptor for `WeatherInfo`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List weatherInfoDescriptor = $convert.base64Decode(
    'CgtXZWF0aGVySW5mbxIbCgljaXR5X2NvZGUYASABKAlSCGNpdHlDb2RlEhsKCWNpdHlfbmFtZR'
    'gCIAEoCVIIY2l0eU5hbWUSGwoJdGltZV96b25lGAMgASgJUgh0aW1lWm9uZRIdCgp3ZWF0aGVy'
    'X2lkGAQgASgFUgl3ZWF0aGVySWQSEgoEdGVtcBgFIAEoBVIEdGVtcBIkCg5yZWFsX2ZlZWxfdG'
    'VtcBgGIAEoCVIMcmVhbEZlZWxUZW1wEh0KCndpbmRfcG93ZXIYByABKAlSCXdpbmRQb3dlchIh'
    'Cgx3aW5kX2RlZ3JlZXMYCCABKAVSC3dpbmREZWdyZWVzEiUKDndpbmRfZGlyZWN0aW9uGAkgAS'
    'gJUg13aW5kRGlyZWN0aW9uEhkKCHV2X2luZGV4GAogASgFUgd1dkluZGV4EhcKB3V2X2Rlc2MY'
    'CyABKAlSBnV2RGVzYxIaCghodW1pZGl0eRgMIAEoCVIIaHVtaWRpdHkSHgoKdmlzaWJpbGl0eR'
    'gNIAEoCVIKdmlzaWJpbGl0eRIaCghwcmVzc3VyZRgOIAEoCVIIcHJlc3N1cmUSKQoQcmFpbl9w'
    'cm9iYWJpbGl0eRgPIAEoCVIPcmFpblByb2JhYmlsaXR5EiEKDHN1bnJpc2VfdGltZRgQIAEoA1'
    'ILc3VucmlzZVRpbWUSHwoLc3Vuc2V0X3RpbWUYESABKANSCnN1bnNldFRpbWUSKwoSZGF0ZV90'
    'aW1lX2luX21pbGxzGBIgASgDUg9kYXRlVGltZUluTWlsbHMSGQoIYXZnX3BtMjUYEyABKAlSB2'
    'F2Z1BtMjUSFwoHYXZnX2FxaRgUIAEoCVIGYXZnQXFpEhsKCWFxaV9sZXZlbBgVIAEoCVIIYXFp'
    'TGV2ZWwSFgoHYXFpX2NfbxgWIAEoCVIFYXFpQ08SFgoHYXFpX25fbxgXIAEoCVIFYXFpTk8SGA'
    'oIYXFpX25fbzIYGCABKAlSBmFxaU5PMhIVCgZhcWlfbzMYGSABKAlSBWFxaU8zEhYKB2FxaV9z'
    'X28YGiABKAlSBWFxaVNPEhkKCGFxaV9wbTEwGBsgASgJUgdhcWlQbTEwEjMKCmFsZXJ0X2luZm'
    '8YHCADKAsyFC5vcGx1cy53ZWF0aGVyLkFsZXJ0UglhbGVydEluZm8SNwoKbGlmZV9pbmRleBgd'
    'IAMoCzIYLm9wbHVzLndlYXRoZXIuTGlmZUluZGV4UglsaWZlSW5kZXgSQwoOaG91cmx5X3dlYX'
    'RoZXIYHiADKAsyHC5vcGx1cy53ZWF0aGVyLkhvdXJseVdlYXRoZXJSDWhvdXJseVdlYXRoZXIS'
    'QAoNZGFpbHlfd2VhdGhlchgfIAMoCzIbLm9wbHVzLndlYXRoZXIuRGFpbHlXZWF0aGVyUgxkYW'
    'lseVdlYXRoZXI=');

@$core.Deprecated('Use dailyWeatherDescriptor instead')
const DailyWeather$json = {
  '1': 'DailyWeather',
  '2': [
    {'1': 'day_weather_id', '3': 1, '4': 1, '5': 5, '10': 'dayWeatherId'},
    {'1': 'night_weather_id', '3': 2, '4': 1, '5': 5, '10': 'nightWeatherId'},
    {'1': 'day_temp', '3': 3, '4': 1, '5': 5, '10': 'dayTemp'},
    {'1': 'night_temp', '3': 4, '4': 1, '5': 5, '10': 'nightTemp'},
    {
      '1': 'date_time_in_mills',
      '3': 5,
      '4': 1,
      '5': 3,
      '10': 'dateTimeInMills'
    },
    {'1': 'sunrise_time', '3': 6, '4': 1, '5': 3, '10': 'sunriseTime'},
    {'1': 'sunset_time', '3': 7, '4': 1, '5': 3, '10': 'sunsetTime'},
  ],
};

/// Descriptor for `DailyWeather`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List dailyWeatherDescriptor = $convert.base64Decode(
    'CgxEYWlseVdlYXRoZXISJAoOZGF5X3dlYXRoZXJfaWQYASABKAVSDGRheVdlYXRoZXJJZBIoCh'
    'BuaWdodF93ZWF0aGVyX2lkGAIgASgFUg5uaWdodFdlYXRoZXJJZBIZCghkYXlfdGVtcBgDIAEo'
    'BVIHZGF5VGVtcBIdCgpuaWdodF90ZW1wGAQgASgFUgluaWdodFRlbXASKwoSZGF0ZV90aW1lX2'
    'luX21pbGxzGAUgASgDUg9kYXRlVGltZUluTWlsbHMSIQoMc3VucmlzZV90aW1lGAYgASgDUgtz'
    'dW5yaXNlVGltZRIfCgtzdW5zZXRfdGltZRgHIAEoA1IKc3Vuc2V0VGltZQ==');

@$core.Deprecated('Use hourlyWeatherDescriptor instead')
const HourlyWeather$json = {
  '1': 'HourlyWeather',
  '2': [
    {'1': 'hour', '3': 1, '4': 1, '5': 3, '10': 'hour'},
    {'1': 'temp', '3': 2, '4': 1, '5': 5, '10': 'temp'},
    {'1': 'weather_id', '3': 3, '4': 1, '5': 5, '10': 'weatherId'},
    {'1': 'rain_probability', '3': 4, '4': 1, '5': 9, '10': 'rainProbability'},
  ],
};

/// Descriptor for `HourlyWeather`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List hourlyWeatherDescriptor = $convert.base64Decode(
    'Cg1Ib3VybHlXZWF0aGVyEhIKBGhvdXIYASABKANSBGhvdXISEgoEdGVtcBgCIAEoBVIEdGVtcB'
    'IdCgp3ZWF0aGVyX2lkGAMgASgFUgl3ZWF0aGVySWQSKQoQcmFpbl9wcm9iYWJpbGl0eRgEIAEo'
    'CVIPcmFpblByb2JhYmlsaXR5');

@$core.Deprecated('Use attendCityDescriptor instead')
const AttendCity$json = {
  '1': 'AttendCity',
  '2': [
    {'1': 'city_code', '3': 1, '4': 1, '5': 9, '10': 'cityCode'},
    {'1': 'city_name', '3': 2, '4': 1, '5': 9, '10': 'cityName'},
    {'1': 'city_name_en', '3': 3, '4': 1, '5': 9, '10': 'cityNameEn'},
    {'1': 'country_en', '3': 4, '4': 1, '5': 9, '10': 'countryEn'},
    {'1': 'province_cn', '3': 5, '4': 1, '5': 9, '10': 'provinceCn'},
    {'1': 'province_en', '3': 6, '4': 1, '5': 9, '10': 'provinceEn'},
    {'1': 'parent_city_code', '3': 7, '4': 1, '5': 9, '10': 'parentCityCode'},
    {'1': 'time_zone', '3': 8, '4': 1, '5': 9, '10': 'timeZone'},
    {'1': 'unit', '3': 9, '4': 1, '5': 9, '10': 'unit'},
    {'1': 'weather_id', '3': 10, '4': 1, '5': 9, '10': 'weatherId'},
    {'1': 'temp', '3': 11, '4': 1, '5': 9, '10': 'temp'},
    {'1': 'is_local_city', '3': 12, '4': 1, '5': 5, '10': 'isLocalCity'},
    {'1': 'aqi_level_str', '3': 13, '4': 1, '5': 9, '10': 'aqiLevelStr'},
  ],
};

/// Descriptor for `AttendCity`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List attendCityDescriptor = $convert.base64Decode(
    'CgpBdHRlbmRDaXR5EhsKCWNpdHlfY29kZRgBIAEoCVIIY2l0eUNvZGUSGwoJY2l0eV9uYW1lGA'
    'IgASgJUghjaXR5TmFtZRIgCgxjaXR5X25hbWVfZW4YAyABKAlSCmNpdHlOYW1lRW4SHQoKY291'
    'bnRyeV9lbhgEIAEoCVIJY291bnRyeUVuEh8KC3Byb3ZpbmNlX2NuGAUgASgJUgpwcm92aW5jZU'
    'NuEh8KC3Byb3ZpbmNlX2VuGAYgASgJUgpwcm92aW5jZUVuEigKEHBhcmVudF9jaXR5X2NvZGUY'
    'ByABKAlSDnBhcmVudENpdHlDb2RlEhsKCXRpbWVfem9uZRgIIAEoCVIIdGltZVpvbmUSEgoEdW'
    '5pdBgJIAEoCVIEdW5pdBIdCgp3ZWF0aGVyX2lkGAogASgJUgl3ZWF0aGVySWQSEgoEdGVtcBgL'
    'IAEoCVIEdGVtcBIiCg1pc19sb2NhbF9jaXR5GAwgASgFUgtpc0xvY2FsQ2l0eRIiCg1hcWlfbG'
    'V2ZWxfc3RyGA0gASgJUgthcWlMZXZlbFN0cg==');

@$core.Deprecated('Use cityListResponseDescriptor instead')
const CityListResponse$json = {
  '1': 'CityListResponse',
  '2': [
    {'1': 'error_code', '3': 1, '4': 1, '5': 5, '10': 'errorCode'},
    {
      '1': 'data',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.oplus.weather.AttendCity',
      '10': 'data'
    },
    {'1': 'sync_type', '3': 3, '4': 1, '5': 5, '10': 'syncType'},
    {'1': 'language', '3': 4, '4': 1, '5': 9, '10': 'language'},
    {'1': 'enable', '3': 5, '4': 1, '5': 8, '10': 'enable'},
    {'1': 'modify_data_time', '3': 6, '4': 1, '5': 3, '10': 'modifyDataTime'},
    {'1': 'edit_enable', '3': 7, '4': 1, '5': 8, '10': 'editEnable'},
    {'1': 'is_linked', '3': 8, '4': 1, '5': 5, '10': 'isLinked'},
  ],
};

/// Descriptor for `CityListResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cityListResponseDescriptor = $convert.base64Decode(
    'ChBDaXR5TGlzdFJlc3BvbnNlEh0KCmVycm9yX2NvZGUYASABKAVSCWVycm9yQ29kZRItCgRkYX'
    'RhGAIgAygLMhkub3BsdXMud2VhdGhlci5BdHRlbmRDaXR5UgRkYXRhEhsKCXN5bmNfdHlwZRgD'
    'IAEoBVIIc3luY1R5cGUSGgoIbGFuZ3VhZ2UYBCABKAlSCGxhbmd1YWdlEhYKBmVuYWJsZRgFIA'
    'EoCFIGZW5hYmxlEigKEG1vZGlmeV9kYXRhX3RpbWUYBiABKANSDm1vZGlmeURhdGFUaW1lEh8K'
    'C2VkaXRfZW5hYmxlGAcgASgIUgplZGl0RW5hYmxlEhsKCWlzX2xpbmtlZBgIIAEoBVIIaXNMaW'
    '5rZWQ=');

@$core.Deprecated('Use weatherDetailResponseDescriptor instead')
const WeatherDetailResponse$json = {
  '1': 'WeatherDetailResponse',
  '2': [
    {'1': 'error_code', '3': 1, '4': 1, '5': 5, '10': 'errorCode'},
    {'1': 'location_key', '3': 2, '4': 1, '5': 9, '10': 'locationKey'},
    {
      '1': 'data',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.oplus.weather.WeatherInfo',
      '10': 'data'
    },
    {'1': 'language', '3': 4, '4': 1, '5': 9, '10': 'language'},
  ],
};

/// Descriptor for `WeatherDetailResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List weatherDetailResponseDescriptor = $convert.base64Decode(
    'ChVXZWF0aGVyRGV0YWlsUmVzcG9uc2USHQoKZXJyb3JfY29kZRgBIAEoBVIJZXJyb3JDb2RlEi'
    'EKDGxvY2F0aW9uX2tleRgCIAEoCVILbG9jYXRpb25LZXkSLgoEZGF0YRgDIAEoCzIaLm9wbHVz'
    'LndlYXRoZXIuV2VhdGhlckluZm9SBGRhdGESGgoIbGFuZ3VhZ2UYBCABKAlSCGxhbmd1YWdl');

@$core.Deprecated('Use alertDescriptor instead')
const Alert$json = {
  '1': 'Alert',
  '2': [
    {
      '1': 'alerts_home_description',
      '3': 1,
      '4': 1,
      '5': 9,
      '10': 'alertsHomeDescription'
    },
    {
      '1': 'alerts_description',
      '3': 2,
      '4': 1,
      '5': 9,
      '10': 'alertsDescription'
    },
    {'1': 'alerts_content', '3': 3, '4': 1, '5': 9, '10': 'alertsContent'},
    {'1': 'alerts_source', '3': 4, '4': 1, '5': 9, '10': 'alertsSource'},
    {'1': 'alerts_level', '3': 5, '4': 1, '5': 5, '10': 'alertsLevel'},
    {'1': 'expired_time', '3': 6, '4': 1, '5': 3, '10': 'expiredTime'},
  ],
};

/// Descriptor for `Alert`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List alertDescriptor = $convert.base64Decode(
    'CgVBbGVydBI2ChdhbGVydHNfaG9tZV9kZXNjcmlwdGlvbhgBIAEoCVIVYWxlcnRzSG9tZURlc2'
    'NyaXB0aW9uEi0KEmFsZXJ0c19kZXNjcmlwdGlvbhgCIAEoCVIRYWxlcnRzRGVzY3JpcHRpb24S'
    'JQoOYWxlcnRzX2NvbnRlbnQYAyABKAlSDWFsZXJ0c0NvbnRlbnQSIwoNYWxlcnRzX3NvdXJjZR'
    'gEIAEoCVIMYWxlcnRzU291cmNlEiEKDGFsZXJ0c19sZXZlbBgFIAEoBVILYWxlcnRzTGV2ZWwS'
    'IQoMZXhwaXJlZF90aW1lGAYgASgDUgtleHBpcmVkVGltZQ==');

@$core.Deprecated('Use lifeIndexDescriptor instead')
const LifeIndex$json = {
  '1': 'LifeIndex',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
    {'1': 'pos', '3': 2, '4': 1, '5': 5, '10': 'pos'},
    {'1': 'type', '3': 3, '4': 1, '5': 5, '10': 'type'},
    {'1': 'level', '3': 4, '4': 1, '5': 9, '10': 'level'},
  ],
};

/// Descriptor for `LifeIndex`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List lifeIndexDescriptor = $convert.base64Decode(
    'CglMaWZlSW5kZXgSEgoEbmFtZRgBIAEoCVIEbmFtZRIQCgNwb3MYAiABKAVSA3BvcxISCgR0eX'
    'BlGAMgASgFUgR0eXBlEhQKBWxldmVsGAQgASgJUgVsZXZlbA==');

@$core.Deprecated('Use bandWeatherDescriptor instead')
const BandWeather$json = {
  '1': 'BandWeather',
  '2': [
    {'1': 'error_code', '3': 1, '4': 1, '5': 5, '10': 'errorCode'},
    {
      '1': 'data',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.oplus.weather.BandCityWeather',
      '10': 'data'
    },
    {'1': 'sync_type', '3': 3, '4': 1, '5': 5, '10': 'syncType'},
    {'1': 'language', '3': 4, '4': 1, '5': 9, '10': 'language'},
  ],
};

/// Descriptor for `BandWeather`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List bandWeatherDescriptor = $convert.base64Decode(
    'CgtCYW5kV2VhdGhlchIdCgplcnJvcl9jb2RlGAEgASgFUgllcnJvckNvZGUSMgoEZGF0YRgCIA'
    'MoCzIeLm9wbHVzLndlYXRoZXIuQmFuZENpdHlXZWF0aGVyUgRkYXRhEhsKCXN5bmNfdHlwZRgD'
    'IAEoBVIIc3luY1R5cGUSGgoIbGFuZ3VhZ2UYBCABKAlSCGxhbmd1YWdl');

@$core.Deprecated('Use bandCityWeatherDescriptor instead')
const BandCityWeather$json = {
  '1': 'BandCityWeather',
  '2': [
    {'1': 'city_code', '3': 1, '4': 1, '5': 9, '10': 'cityCode'},
    {'1': 'city_name', '3': 2, '4': 1, '5': 9, '10': 'cityName'},
    {'1': 'city_name_en', '3': 3, '4': 1, '5': 9, '10': 'cityNameEn'},
    {'1': 'country_en', '3': 4, '4': 1, '5': 9, '10': 'countryEn'},
    {'1': 'province_cn', '3': 5, '4': 1, '5': 9, '10': 'provinceCn'},
    {'1': 'province_en', '3': 6, '4': 1, '5': 9, '10': 'provinceEn'},
    {'1': 'parent_city_code', '3': 7, '4': 1, '5': 9, '10': 'parentCityCode'},
    {'1': 'time_zone', '3': 8, '4': 1, '5': 9, '10': 'timeZone'},
    {'1': 'unit', '3': 9, '4': 1, '5': 9, '10': 'unit'},
    {'1': 'weather_id', '3': 10, '4': 1, '5': 9, '10': 'weatherId'},
    {'1': 'temp', '3': 11, '4': 1, '5': 9, '10': 'temp'},
    {'1': 'is_local_city', '3': 12, '4': 1, '5': 5, '10': 'isLocalCity'},
    {'1': 'aqi_level_str', '3': 13, '4': 1, '5': 9, '10': 'aqiLevelStr'},
    {'1': 'real_feel_temp', '3': 14, '4': 1, '5': 9, '10': 'realFeelTemp'},
    {'1': 'wind_power', '3': 15, '4': 1, '5': 9, '10': 'windPower'},
    {'1': 'wind_degrees', '3': 16, '4': 1, '5': 5, '10': 'windDegrees'},
    {'1': 'wind_direction', '3': 17, '4': 1, '5': 9, '10': 'windDirection'},
    {'1': 'uv_index', '3': 18, '4': 1, '5': 5, '10': 'uvIndex'},
    {
      '1': 'weathers',
      '3': 20,
      '4': 3,
      '5': 11,
      '6': '.oplus.weather.DailyWeather',
      '10': 'weathers'
    },
  ],
};

/// Descriptor for `BandCityWeather`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List bandCityWeatherDescriptor = $convert.base64Decode(
    'Cg9CYW5kQ2l0eVdlYXRoZXISGwoJY2l0eV9jb2RlGAEgASgJUghjaXR5Q29kZRIbCgljaXR5X2'
    '5hbWUYAiABKAlSCGNpdHlOYW1lEiAKDGNpdHlfbmFtZV9lbhgDIAEoCVIKY2l0eU5hbWVFbhId'
    'Cgpjb3VudHJ5X2VuGAQgASgJUgljb3VudHJ5RW4SHwoLcHJvdmluY2VfY24YBSABKAlSCnByb3'
    'ZpbmNlQ24SHwoLcHJvdmluY2VfZW4YBiABKAlSCnByb3ZpbmNlRW4SKAoQcGFyZW50X2NpdHlf'
    'Y29kZRgHIAEoCVIOcGFyZW50Q2l0eUNvZGUSGwoJdGltZV96b25lGAggASgJUgh0aW1lWm9uZR'
    'ISCgR1bml0GAkgASgJUgR1bml0Eh0KCndlYXRoZXJfaWQYCiABKAlSCXdlYXRoZXJJZBISCgR0'
    'ZW1wGAsgASgJUgR0ZW1wEiIKDWlzX2xvY2FsX2NpdHkYDCABKAVSC2lzTG9jYWxDaXR5EiIKDW'
    'FxaV9sZXZlbF9zdHIYDSABKAlSC2FxaUxldmVsU3RyEiQKDnJlYWxfZmVlbF90ZW1wGA4gASgJ'
    'UgxyZWFsRmVlbFRlbXASHQoKd2luZF9wb3dlchgPIAEoCVIJd2luZFBvd2VyEiEKDHdpbmRfZG'
    'VncmVlcxgQIAEoBVILd2luZERlZ3JlZXMSJQoOd2luZF9kaXJlY3Rpb24YESABKAlSDXdpbmRE'
    'aXJlY3Rpb24SGQoIdXZfaW5kZXgYEiABKAVSB3V2SW5kZXgSNwoId2VhdGhlcnMYFCADKAsyGy'
    '5vcGx1cy53ZWF0aGVyLkRhaWx5V2VhdGhlclIId2VhdGhlcnM=');

@$core.Deprecated('Use cityListRequestDescriptor instead')
const CityListRequest$json = {
  '1': 'CityListRequest',
  '2': [
    {'1': 'sync_type', '3': 1, '4': 1, '5': 5, '10': 'syncType'},
    {'1': 'language', '3': 2, '4': 1, '5': 9, '10': 'language'},
  ],
};

/// Descriptor for `CityListRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cityListRequestDescriptor = $convert.base64Decode(
    'Cg9DaXR5TGlzdFJlcXVlc3QSGwoJc3luY190eXBlGAEgASgFUghzeW5jVHlwZRIaCghsYW5ndW'
    'FnZRgCIAEoCVIIbGFuZ3VhZ2U=');

@$core.Deprecated('Use weatherDetailRequestDescriptor instead')
const WeatherDetailRequest$json = {
  '1': 'WeatherDetailRequest',
  '2': [
    {'1': 'location_key', '3': 1, '4': 1, '5': 9, '10': 'locationKey'},
    {'1': 'language', '3': 3, '4': 1, '5': 9, '10': 'language'},
  ],
};

/// Descriptor for `WeatherDetailRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List weatherDetailRequestDescriptor = $convert.base64Decode(
    'ChRXZWF0aGVyRGV0YWlsUmVxdWVzdBIhCgxsb2NhdGlvbl9rZXkYASABKAlSC2xvY2F0aW9uS2'
    'V5EhoKCGxhbmd1YWdlGAMgASgJUghsYW5ndWFnZQ==');

@$core.Deprecated('Use syncAttendCityDescriptor instead')
const SyncAttendCity$json = {
  '1': 'SyncAttendCity',
  '2': [
    {
      '1': 'data',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.oplus.weather.AttendCity',
      '10': 'data'
    },
    {'1': 'language', '3': 2, '4': 1, '5': 9, '10': 'language'},
    {'1': 'modify_data_time', '3': 3, '4': 1, '5': 3, '10': 'modifyDataTime'},
    {'1': 'is_linked', '3': 4, '4': 1, '5': 5, '10': 'isLinked'},
  ],
};

/// Descriptor for `SyncAttendCity`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List syncAttendCityDescriptor = $convert.base64Decode(
    'Cg5TeW5jQXR0ZW5kQ2l0eRItCgRkYXRhGAEgAygLMhkub3BsdXMud2VhdGhlci5BdHRlbmRDaX'
    'R5UgRkYXRhEhoKCGxhbmd1YWdlGAIgASgJUghsYW5ndWFnZRIoChBtb2RpZnlfZGF0YV90aW1l'
    'GAMgASgDUg5tb2RpZnlEYXRhVGltZRIbCglpc19saW5rZWQYBCABKAVSCGlzTGlua2Vk');
