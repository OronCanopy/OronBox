import 'file_log_sink.dart' show LogExport, PendingLogExport;

Future<void> initializeFileLogSink({List<String> arguments = const []}) async {}

class LogFileInfo {
  const LogFileInfo({
    required this.name,
    required this.path,
    required this.size,
    required this.modifiedAt,
  });
  final String name;
  final String path;
  final int size;
  final DateTime modifiedAt;
}

void writeFileLogLine(String line) {}
Future<void> closeFileLogSink() async {}
Future<bool> openLogDirectory() async => false;
Future<String?> getLogDirectoryPath() async => null;
Future<int> logDirectorySize() async => 0;
Future<List<LogFileInfo>> listLogFiles() async => const [];
Future<LogExport?> saveDeviceLogFile(String name, List<int> bytes) async =>
    null;
Future<bool> openLogFile(LogFileInfo file) async => false;
Future<int> clearLogFiles() async => 0;
Future<PendingLogExport?> exportLogsZip() async => null;

Future<bool> accessLogExport(LogExport file, {required bool share}) async =>
    false;

Future<bool> sharePendingLog(PendingLogExport pending) async => false;
