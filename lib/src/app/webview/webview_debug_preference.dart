import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oronbox/src/core/services/shared_prefs_service.dart';
// Uses the Android implementation already included by webview_all.
// ignore: depend_on_referenced_packages
import 'package:webview_all_android/webview_all_android.dart';

// Platform implementations already shipped by webview_all.
// ignore: depend_on_referenced_packages
import 'package:webview_all_windows/webview_all_windows.dart';
// ignore: depend_on_referenced_packages
import 'package:webview_all_linux/webview_all_linux.dart';
// ignore: depend_on_referenced_packages
import 'package:webview_all_wkwebview/webview_all_wkwebview.dart';
import 'package:webview_all/webview_all.dart';

final webViewDebugListeners = <Future<void> Function(bool)>{};

Future<void> configureWebViewDebugging(
  WebViewController controller,
  bool enabled,
) async {
  final platform = controller.platform;
  if (platform is WindowsWebViewController) {
    await platform.setDevToolsEnabled(enabled);
  } else if (platform is LinuxWebViewController) {
    await platform.setDeveloperExtrasEnabled(enabled);
  } else if (platform is WebKitWebViewController) {
    await platform.setInspectable(enabled);
  }
}

Future<void> openWebViewDevTools(WebViewController controller) async {
  final platform = controller.platform;
  if (platform is WindowsWebViewController) {
    await platform.openDevTools();
  } else if (platform is LinuxWebViewController) {
    await platform.openDevTools();
  }
}

const _key = 'webview.debug.enabled';

Future<void> applyWebViewDebugging(bool enabled) async {
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    await AndroidWebViewController.enableDebugging(enabled);
  }
}

Future<void> restoreWebViewDebugging() =>
    applyWebViewDebugging(SharedPrefsService.instance.getBool(_key) ?? false);

class WebViewDebugNotifier extends Notifier<bool> {
  @override
  bool build() => SharedPrefsService.instance.getBool(_key) ?? false;

  Future<void> setEnabled(bool enabled) async {
    final previous = state;
    try {
      await applyWebViewDebugging(enabled);
      for (final listener in webViewDebugListeners.toList()) {
        await listener(enabled);
      }
      await SharedPrefsService.instance.setBool(_key, enabled);
      state = enabled;
    } catch (_) {
      await applyWebViewDebugging(previous);
      for (final listener in webViewDebugListeners.toList()) {
        await listener(previous);
      }
      rethrow;
    }
  }
}

final webViewDebugProvider = NotifierProvider<WebViewDebugNotifier, bool>(
  WebViewDebugNotifier.new,
);
