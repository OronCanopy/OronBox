/// Stable machine-readable error exposed across feature and process boundaries.
///
/// UI code localizes [code] and falls back to [message] when the code does not
/// name a cause.
abstract interface class CodedError implements Exception {
  String get code;
  String get message;
  Object? get details;
}

/// Marks an error whose [message] may come from a server. Such a message is
/// shown as written because the server knows the reason better than the code.
abstract interface class ServerAuthoredError implements CodedError {
  bool get serverAuthored;
}

bool isServerAuthored(Object? error) =>
    error is ServerAuthoredError && error.serverAuthored;
