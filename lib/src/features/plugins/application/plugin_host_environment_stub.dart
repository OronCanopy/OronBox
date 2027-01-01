import 'package:oronbox/src/core/errors/platform_capability_error.dart';

import 'dart:ui';
import 'dart:typed_data';

Future<void> writePluginInstallBytes(String path, Uint8List bytes) async =>
    throw const PlatformCapabilityError('Native install files');

String pluginHostPlatform() => 'web';

String pluginHostArchitecture() => 'unknown';

String pluginHostVersion() => 'unknown';

String pluginHostHostname() => 'unknown';

String pluginHostLocale() => PlatformDispatcher.instance.locale.toString();
