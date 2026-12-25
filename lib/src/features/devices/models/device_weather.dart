class WeatherAlert {
  const WeatherAlert({
    this.id = '',
    this.type = '',
    this.level = '',
    this.title = '',
    this.detail = '',
  });

  final String id;
  final String type;
  final String level;
  final String title;
  final String detail;

  Map<String, Object?> toJson() => {
    'id': id,
    'type': type,
    'level': level,
    'title': title,
    'detail': detail,
  };

  factory WeatherAlert.fromJson(Map<String, Object?> json) => WeatherAlert(
    id: json['id']?.toString() ?? '',
    type: json['type']?.toString() ?? '',
    level: json['level']?.toString() ?? '',
    title: json['title']?.toString() ?? '',
    detail: json['detail']?.toString() ?? '',
  );
}

class WeatherDay {
  const WeatherDay({
    required this.conditionCode,
    required this.minimumTemperature,
    required this.maximumTemperature,
    this.date = '',
    this.sunrise = '',
    this.sunset = '',
    this.aqi,
    this.aqiLevel = '',
    this.weatherFrom,
    this.weatherTo,
  });

  final int conditionCode;
  final int minimumTemperature;
  final int maximumTemperature;
  final String date;
  final String sunrise;
  final String sunset;
  final int? aqi;
  final String aqiLevel;
  final int? weatherFrom;
  final int? weatherTo;

  Map<String, Object?> toJson() => {
    'conditionCode': conditionCode,
    'minimumTemperature': minimumTemperature,
    'maximumTemperature': maximumTemperature,
    'date': date,
    'sunrise': sunrise,
    'sunset': sunset,
    'aqi': aqi,
    'aqiLevel': aqiLevel,
    'weatherFrom': weatherFrom,
    'weatherTo': weatherTo,
  };

  factory WeatherDay.fromJson(Map<String, Object?> json) => WeatherDay(
    conditionCode: (json['conditionCode'] as num?)?.toInt() ?? 0,
    minimumTemperature: (json['minimumTemperature'] as num?)?.toInt() ?? 0,
    maximumTemperature: (json['maximumTemperature'] as num?)?.toInt() ?? 0,
    date: json['date']?.toString() ?? '',
    sunrise: json['sunrise']?.toString() ?? '',
    sunset: json['sunset']?.toString() ?? '',
    aqi: (json['aqi'] as num?)?.toInt(),
    aqiLevel: json['aqiLevel']?.toString() ?? '',
    weatherFrom: (json['weatherFrom'] as num?)?.toInt(),
    weatherTo: (json['weatherTo'] as num?)?.toInt(),
  );
}

class WeatherHour {
  const WeatherHour({
    required this.conditionCode,
    required this.temperature,
    required this.windSpeedBeaufort,
    required this.windDirection,
    this.time = '',
    this.aqi,
    this.aqiLevel = '',
  });

  final int conditionCode;
  final int temperature;
  final int windSpeedBeaufort;
  final int windDirection;
  final String time;
  final int? aqi;
  final String aqiLevel;

  Map<String, Object?> toJson() => {
    'conditionCode': conditionCode,
    'temperature': temperature,
    'windSpeedBeaufort': windSpeedBeaufort,
    'windDirection': windDirection,
    'time': time,
    'aqi': aqi,
    'aqiLevel': aqiLevel,
  };

  factory WeatherHour.fromJson(Map<String, Object?> json) => WeatherHour(
    conditionCode: (json['conditionCode'] as num?)?.toInt() ?? 0,
    temperature: (json['temperature'] as num?)?.toInt() ?? 0,
    windSpeedBeaufort: (json['windSpeedBeaufort'] as num?)?.toInt() ?? 0,
    windDirection: (json['windDirection'] as num?)?.toInt() ?? 0,
    time: json['time']?.toString() ?? '',
    aqi: (json['aqi'] as num?)?.toInt(),
    aqiLevel: json['aqiLevel']?.toString() ?? '',
  );
}

enum WeatherSource {
  xiaomi('Xiaomi Weather'),
  openMeteo('Open-Meteo'),
  oplus('OPPO');

  const WeatherSource(this.displayName);

  final String displayName;
}

class DeviceWeatherData {
  const DeviceWeatherData({
    required this.locationKey,
    required this.cityName,
    required this.locationName,
    required this.publishedAt,
    required this.conditionCode,
    required this.temperature,
    required this.humidity,
    required this.windSpeedBeaufort,
    required this.windDirection,
    required this.uvIndex,
    required this.aqi,
    required this.pressureHpa,
    required this.daily,
    required this.hourly,
    this.aqiLevel = '',
    this.uvIndexLevel = '',
    this.alerts = const [],
    this.isCurrentLocation = true,
    this.source = WeatherSource.openMeteo,
  });

  final String locationKey;
  final String cityName;
  final String locationName;
  final String publishedAt;
  final int conditionCode;
  final int temperature;
  final int humidity;
  final int windSpeedBeaufort;
  final int windDirection;
  final int uvIndex;
  final int? aqi;
  final double pressureHpa;
  final List<WeatherDay> daily;
  final List<WeatherHour> hourly;
  final String aqiLevel;
  final String uvIndexLevel;
  final List<WeatherAlert> alerts;
  final bool isCurrentLocation;
  final WeatherSource source;

  Map<String, Object?> toJson() => {
    'locationKey': locationKey,
    'cityName': cityName,
    'locationName': locationName,
    'publishedAt': publishedAt,
    'conditionCode': conditionCode,
    'temperature': temperature,
    'humidity': humidity,
    'windSpeedBeaufort': windSpeedBeaufort,
    'windDirection': windDirection,
    'uvIndex': uvIndex,
    'aqi': aqi,
    'pressureHpa': pressureHpa,
    'daily': daily.map((item) => item.toJson()).toList(growable: false),
    'hourly': hourly.map((item) => item.toJson()).toList(growable: false),
    'aqiLevel': aqiLevel,
    'uvIndexLevel': uvIndexLevel,
    'alerts': alerts.map((item) => item.toJson()).toList(growable: false),
    'isCurrentLocation': isCurrentLocation,
    'source': source.name,
  };

  factory DeviceWeatherData.fromJson(Map<String, Object?> json) =>
      DeviceWeatherData(
        locationKey: json['locationKey']?.toString() ?? '',
        cityName: json['cityName']?.toString() ?? '',
        locationName: json['locationName']?.toString() ?? '',
        publishedAt: json['publishedAt']?.toString() ?? '',
        conditionCode: (json['conditionCode'] as num?)?.toInt() ?? 0,
        temperature: (json['temperature'] as num?)?.toInt() ?? 0,
        humidity: (json['humidity'] as num?)?.toInt() ?? 0,
        windSpeedBeaufort: (json['windSpeedBeaufort'] as num?)?.toInt() ?? 0,
        windDirection: (json['windDirection'] as num?)?.toInt() ?? 0,
        uvIndex: (json['uvIndex'] as num?)?.toInt() ?? 0,
        aqi: (json['aqi'] as num?)?.toInt(),
        pressureHpa: (json['pressureHpa'] as num?)?.toDouble() ?? 0,
        daily: ((json['daily'] as List?) ?? const [])
            .whereType<Map>()
            .map((item) => WeatherDay.fromJson(item.cast<String, Object?>()))
            .toList(growable: false),
        hourly: ((json['hourly'] as List?) ?? const [])
            .whereType<Map>()
            .map((item) => WeatherHour.fromJson(item.cast<String, Object?>()))
            .toList(growable: false),
        aqiLevel: json['aqiLevel']?.toString() ?? '',
        uvIndexLevel: json['uvIndexLevel']?.toString() ?? '',
        alerts: ((json['alerts'] as List?) ?? const [])
            .whereType<Map>()
            .map((item) => WeatherAlert.fromJson(item.cast<String, Object?>()))
            .toList(growable: false),
        isCurrentLocation: json['isCurrentLocation'] as bool? ?? true,
        source: WeatherSource.values.firstWhere(
          (item) => item.name == json['source']?.toString(),
          orElse: () => WeatherSource.openMeteo,
        ),
      );
}
