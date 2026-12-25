import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/core/providers/theme_locale_providers.dart';

enum AirQualityBand {
  good,
  moderate,
  unhealthyForSensitiveGroups,
  unhealthy,
  veryUnhealthy,
  hazardous,
  unknown,
}

/// Converts Xiaomi's server-side AQI labels into the labels used by the app.
///
/// The official endpoint currently returns English labels even when the
/// request locale is Chinese. Prefer the numeric AQI when it is available,
/// then fall back to the known labels returned by Xiaomi and other weather
/// endpoints. Localization is kept in ARB files instead of this parser.
class AirQualityNormalizer {
  const AirQualityNormalizer._();

  static String normalize({
    required int? aqi,
    required String? raw,
    Locale? locale,
  }) {
    final band = bandFor(aqi: aqi, raw: raw);
    if (band == AirQualityBand.unknown) return '';

    final l10n = lookupAppLocalizations(locale ?? defaultLocale());
    return switch (band) {
      AirQualityBand.good => l10n.weatherAqiGood,
      AirQualityBand.moderate => l10n.weatherAqiModerate,
      AirQualityBand.unhealthyForSensitiveGroups =>
        l10n.weatherAqiSensitive,
      AirQualityBand.unhealthy => l10n.weatherAqiUnhealthy,
      AirQualityBand.veryUnhealthy => l10n.weatherAqiVeryUnhealthy,
      AirQualityBand.hazardous => l10n.weatherAqiHazardous,
      AirQualityBand.unknown => '',
    };
  }

  static AirQualityBand bandFor({
    required int? aqi,
    required String? raw,
  }) {
    if (aqi != null && aqi >= 0) return _bandForAqi(aqi);

    final value = raw?.trim().toLowerCase();
    if (value == null || value.isEmpty) return AirQualityBand.unknown;

    return switch (value) {
      'good' ||
      'excellent' ||
      '优' ||
      '優' ||
      '優良' ||
      '良好' => AirQualityBand.good,
      'moderate' ||
      'fair' ||
      '良' ||
      '中等' ||
      '普通' => AirQualityBand.moderate,
      'unhealthy for sensitive groups' ||
      'unhealthy for sensitive group' ||
      '轻度污染' ||
      '輕度污染' => AirQualityBand.unhealthyForSensitiveGroups,
      'unhealthy' || '不健康' || '中度污染' => AirQualityBand.unhealthy,
      'very unhealthy' ||
      '非常不健康' ||
      '重度污染' => AirQualityBand.veryUnhealthy,
      'hazardous' ||
      '危险' ||
      '危險' ||
      '严重污染' ||
      '嚴重污染' => AirQualityBand.hazardous,
      'unknown' || 'unknow' || '未知' => AirQualityBand.unknown,
      _ => AirQualityBand.unknown,
    };
  }

  static Locale defaultLocale() {
    try {
      final configured = LocaleSettings.load().materialLocale;
      return configured ?? PlatformDispatcher.instance.locale;
    } on StateError {
      // Unit tests and early-startup protocol code can run before shared
      // preferences are initialized. Keep the historical Chinese default for
      // those paths, while normal app runs use the configured/system locale.
      return const Locale('zh', 'CN');
    }
  }

  static AirQualityBand _bandForAqi(int aqi) {
    if (aqi <= 50) return AirQualityBand.good;
    if (aqi <= 100) return AirQualityBand.moderate;
    if (aqi <= 150) {
      return AirQualityBand.unhealthyForSensitiveGroups;
    }
    if (aqi <= 200) return AirQualityBand.unhealthy;
    if (aqi <= 300) return AirQualityBand.veryUnhealthy;
    return AirQualityBand.hazardous;
  }
}
