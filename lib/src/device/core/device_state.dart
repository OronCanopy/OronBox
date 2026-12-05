import 'package:oronbox/src/core/errors/coded_error.dart';

/// Device connection and protocol lifecycle state.
enum ProtocolState {
  disconnected,
  connecting,
  connected,
  authenticating,
  ready,
  error,
}

/// Generic protocol or hardware communication failure.
class ProtocolException implements Exception {
  const ProtocolException(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() => cause == null ? message : '$message (caused by $cause)';
}

class DeviceNotConnectedException implements CodedError {
  const DeviceNotConnectedException(this.deviceId);

  final String deviceId;

  @override
  String get code => 'device_not_connected';
  @override
  String get message => 'Device is not connected';
  @override
  Object get details => {'deviceId': deviceId};

  @override
  String toString() => '$code: $message';
}
