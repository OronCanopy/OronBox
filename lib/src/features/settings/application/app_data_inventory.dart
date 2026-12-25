import 'app_data_inventory_stub.dart'
    if (dart.library.io) 'app_data_inventory_io.dart'
    if (dart.library.js_interop) 'app_data_inventory_web.dart'
    as platform;

enum AppDataCategory {
  creator,
  health,
  plugins,
  zeppos,
  logs,
  recovery,
  downloads,
  cache,
  runtime,
  compilation,
  images,
  models,
  documents,
  webview,
  configuration,
}

const appDataDisplayOrder = [
  AppDataCategory.creator,
  AppDataCategory.health,
  AppDataCategory.plugins,
  AppDataCategory.zeppos,
  AppDataCategory.models,
  AppDataCategory.configuration,
  AppDataCategory.recovery,
  AppDataCategory.downloads,
  AppDataCategory.cache,
  AppDataCategory.compilation,
  AppDataCategory.runtime,
  AppDataCategory.images,
  AppDataCategory.documents,
  AppDataCategory.webview,
  AppDataCategory.logs,
];

class AppDataUsage {
  const AppDataUsage(this.category, this.bytes, {this.partial = false});
  final AppDataCategory category;
  final int? bytes;
  final bool partial;
}

class AppDataInventory {
  const AppDataInventory(
    this.usage, {
    this.unclassified = const [],
    this.unclassifiedBytes = 0,
  });
  final List<AppDataUsage> usage;
  // Diagnostic paths only; never turn a difference between metrics into data.
  final List<String> unclassified;
  final int unclassifiedBytes;
}

class AppStorageSummary {
  const AppStorageSummary({
    required this.app,
    required this.data,
    required this.cache,
  });
  final int app, data, cache;
  int get userData => data - cache;
}

Future<AppDataInventory> collectAppDataDetails() =>
    platform.collectFileInventory();
Future<List<AppDataUsage>> collectAppDataInventory() async =>
    (await collectAppDataDetails()).usage;
Future<AppStorageSummary?> collectAppStorageSummary() =>
    platform.collectSystemSummary();
