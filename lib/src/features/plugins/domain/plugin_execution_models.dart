import 'package:oronbox/src/core/errors/coded_error.dart';

class PluginRuntimeException implements CodedError {
  const PluginRuntimeException(this.message, {this.code = 'plugin_error'});

  factory PluginRuntimeException.fromJson(Map error) => PluginRuntimeException(
    error['message'] as String,
    code: error['code'] as String,
  );

  @override
  final String code;
  @override
  final String message;
  @override
  Object? get details => null;

  Map<String, Object?> toJson() => {'code': code, 'message': message};

  @override
  String toString() => code == 'plugin_error' ? message : '$code: $message';
}

class PluginExecutionFailure {
  const PluginExecutionFailure({
    required this.pluginId,
    required this.pluginName,
    required this.phase,
    required this.code,
    required this.message,
    required this.occurredAt,
  });

  final String pluginId;
  final String pluginName;
  final String phase;
  final String code;
  final String message;
  final DateTime occurredAt;

  Map<String, Object?> toJson() => {
    'pluginId': pluginId,
    'pluginName': pluginName,
    'phase': phase,
    'code': code,
    'message': message,
    'occurredAt': occurredAt.toIso8601String(),
  };
}

class PluginExecutionException implements CodedError {
  const PluginExecutionException(
    this.pluginId,
    this.pluginName,
    this.message, {
    this.code = 'plugin_error',
  });

  factory PluginExecutionException.fromFailure(
    PluginExecutionFailure failure,
  ) => PluginExecutionException(
    failure.pluginId,
    failure.pluginName,
    failure.message,
    code: failure.code,
  );

  final String pluginId;
  final String pluginName;
  @override
  final String code;
  @override
  final String message;
  @override
  Map<String, Object?> get details => {
    'pluginId': pluginId,
    'pluginName': pluginName,
  };

  @override
  String toString() => '$pluginName: $message';
}
