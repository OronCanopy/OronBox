import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/theme/app_theme.dart';

void main() {
  for (final brightness in Brightness.values) {
    test('health accents stay distinguishable in ${brightness.name}', () {
      final colors = AppSemanticColors.defaults(brightness);
      final accents = {
        'heartRate': colors.healthHeartRate,
        'restingHeartRate': colors.healthRestingHeartRate,
        'bloodOxygen': colors.healthBloodOxygen,
        'stress': colors.healthStress,
        'vitality': colors.healthVitality,
        'sleep': colors.healthSleep,
        'activeCalories': colors.healthActiveCalories,
        'steps': colors.healthSteps,
        'standing': colors.healthStanding,
        'hrv': colors.healthHrv,
        'wristTemperature': colors.healthWristTemperature,
        'sunlight': colors.healthSunlight,
        'respiration': colors.healthRespiration,
        'pace': colors.healthPace,
        'power': colors.healthPower,
      }.entries.toList();
      for (var i = 0; i < accents.length; i++) {
        for (var j = i + 1; j < accents.length; j++) {
          expect(
            _distance(accents[i].value, accents[j].value),
            greaterThan(.095),
            reason: '${accents[i].key} vs ${accents[j].key}',
          );
        }
      }
    });
  }
}

/// Perceptual (OKLab) distance.
double _distance(Color a, Color b) {
  final (l1, a1, b1) = _oklab(a);
  final (l2, a2, b2) = _oklab(b);
  return math.sqrt(
    math.pow(l1 - l2, 2) + math.pow(a1 - a2, 2) + math.pow(b1 - b2, 2),
  );
}

(double, double, double) _oklab(Color color) {
  double linear(double v) =>
      v <= .04045 ? v / 12.92 : math.pow((v + .055) / 1.055, 2.4).toDouble();
  double root(double v) => math.pow(v, 1 / 3).toDouble();
  final r = linear(color.r), g = linear(color.g), b = linear(color.b);
  final l = root(.4122214708 * r + .5363325363 * g + .0514459929 * b);
  final m = root(.2119034982 * r + .6806995451 * g + .1073969566 * b);
  final s = root(.0883024619 * r + .2817188376 * g + .6299787005 * b);
  return (
    .2104542553 * l + .793617785 * m - .0040720468 * s,
    1.9779984951 * l - 2.428592205 * m + .4505937099 * s,
    .0259040371 * l + .7827717662 * m - .808675766 * s,
  );
}
