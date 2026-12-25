export 'file_log_sink_stub.dart' if (dart.library.io) 'file_log_sink_io.dart';

typedef LogExport = ({String path, String? uri});

class PendingLogExport {
  PendingLogExport(this.name, List<int> bytes, {this.additional = const {}})
    : bytes = List<int>.unmodifiable(bytes);
  final String name;
  final Map<String, List<int>> additional;
  final List<int> bytes;
}
