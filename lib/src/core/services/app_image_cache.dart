import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
// Already shipped by cached_network_image; no additional runtime dependency.
// ignore: depend_on_referenced_packages
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

void initializeAppImageCache() {
  if (kIsWeb) return;
  CachedNetworkImageProvider.defaultCacheManager = CacheManager(
    Config('oronboxImageCache', fileSystem: IOFileSystem('oronbox/images')),
  );
}

Future<void> clearAppImageCache({required bool clearLegacy}) async {
  await CachedNetworkImageProvider.defaultCacheManager.emptyCache();
  if (clearLegacy) await DefaultCacheManager().emptyCache();
}
