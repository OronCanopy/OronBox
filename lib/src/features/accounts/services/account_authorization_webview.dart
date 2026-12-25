import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:oronbox/src/app/webview/app_webview_session.dart';

Future<String?> openAccountAuthorizationWebView(
  BuildContext context, {
  required String title,
  required String account,
  required String url,
  required List<String> callbacks,
}) async {
  final session = AppWebViewSession({
    'title': title,
    'url': url,
    'storage-scope': 'account:$account',
    'intercept-prefixes': callbacks,
  });
  try {
    if (usesDesktopWebViewWindows) {
      await session.initialize(detached: true);
    } else {
      session.presentation = context.push<void>(
        '/accounts/authorize',
        extra: session,
      );
      unawaited(session.initialize().catchError((Object _) {}));
    }
    return await session.intercept.future;
  } on StateError {
    if (session.closed) return null;
    rethrow;
  } finally {
    await session.close();
  }
}
