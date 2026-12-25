export 'device_weather.dart';

import 'package:oronbox/src/device/xiaomi/protocol/generated/wear_clock.pb.dart'
    as pb_clock;
import 'package:oronbox/src/device/xiaomi/protocol/generated/wear_common.pb.dart'
    as pb_common;

class XiaomiAlarm {
  const XiaomiAlarm({
    required this.id,
    required this.hour,
    required this.minute,
    required this.clockMode,
    required this.weekDays,
    required this.enabled,
    required this.label,
  });

  final int id;
  final int hour;
  final int minute;
  final int clockMode;
  final int weekDays;
  final bool enabled;
  final String label;

  factory XiaomiAlarm.fromProto(pb_clock.ClockInfo info) {
    final data = info.data;
    return XiaomiAlarm(
      id: info.id,
      hour: data.time.hour,
      minute: data.time.minuter,
      clockMode: data.clockMode.value,
      weekDays: data.weekDays,
      enabled: data.enable,
      label: data.label,
    );
  }

  factory XiaomiAlarm.fromJson(Map<String, Object?> json) => XiaomiAlarm(
    id: (json['id'] as num?)?.toInt() ?? 0,
    hour: (json['hour'] as num?)?.toInt() ?? 0,
    minute: (json['minute'] as num?)?.toInt() ?? 0,
    clockMode: (json['clockMode'] as num?)?.toInt() ?? 1,
    weekDays: (json['weekDays'] as num?)?.toInt() ?? 0,
    enabled: json['enabled'] as bool? ?? true,
    label: json['label']?.toString() ?? '',
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'hour': hour,
    'minute': minute,
    'clockMode': clockMode,
    'weekDays': weekDays,
    'enabled': enabled,
    'label': label,
  };

  XiaomiAlarm copyWith({
    int? id,
    int? hour,
    int? minute,
    int? clockMode,
    int? weekDays,
    bool? enabled,
    String? label,
  }) => XiaomiAlarm(
    id: id ?? this.id,
    hour: hour ?? this.hour,
    minute: minute ?? this.minute,
    clockMode: clockMode ?? this.clockMode,
    weekDays: weekDays ?? this.weekDays,
    enabled: enabled ?? this.enabled,
    label: label ?? this.label,
  );

  pb_clock.ClockInfo toProto() => pb_clock.ClockInfo(
    id: id,
    data: pb_clock.ClockInfo_Data(
      time: pb_common.Time(hour: hour, minuter: minute),
      clockMode:
          pb_common.ClockMode.valueOf(clockMode) ??
          pb_common.ClockMode.CLOCK_EVERY_DAY,
      weekDays: weekDays,
      enable: enabled,
      label: label,
    ),
  );
}
