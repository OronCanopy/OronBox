import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/webview/app_webview_session.dart';
import 'package:oronbox/src/features/accounts/models/oplus_account_session.dart';
import 'package:oronbox/src/features/accounts/services/oplus_account_web_bridge.dart';

/// Opens the SDK login flow; the caller persists its result.
Future<OPlusAccountSession?> openOPlusAccountWebLogin(
  BuildContext context, {
  required Uri loginUrl,
  required OPlusAccountWebBridge bridge,
  required Set<String> allowedOrigins,
}) async {
  final bootstrap = OPlusAccountWebBridge.bootstrap(allowedOrigins);
  if (loginUrl.scheme != 'https' ||
      loginUrl.userInfo.isNotEmpty ||
      !allowedOrigins.contains(loginUrl.origin)) {
    throw ArgumentError('Login URL must belong to an allowed HTTPS origin');
  }
  final sessions = <AppWebViewSession>[];
  var closing = false;

  Future<void> present(AppWebViewSession session) async {
    if (closing) throw StateError('Login closed');
    if (usesDesktopWebViewWindows) {
      await session.initialize(detached: true);
    } else {
      if (!context.mounted) throw StateError('Login closed');
      session.presentation = context.push<void>(
        '/accounts/authorize',
        extra: session,
      );
      await session.initialize();
    }
  }

  late Future<Map<String, Object?>> Function(Uri, bool) openPage;
  AppWebViewSession createSession(Uri url, OPlusAccountWebBridge pageBridge) {
    final session = AppWebViewSession(
      {
        'title': 'OPPO',
        'url': url.toString(),
        'storage-scope': 'account:oplus',
        'user-agent-suffix': pageBridge.userAgentSuffix,
        'document-start-scripts': [bootstrap],
        'javascript-handlers': [
          {
            'name': OPlusAccountWebBridge.handlerName,
            'origins': allowedOrigins.toList(),
          },
        ],
      },
      onJavaScriptCall: (name, arguments, origin) => pageBridge.dispatch(
        arguments,
        allowedOrigins: allowedOrigins,
        openPage: openPage,
      ),
    );
    sessions.add(session);
    return session;
  }

  openPage = (url, observe) async {
    if (closing) throw StateError('Login closed');
    final finished = Completer<Map<String, Object?>>();
    final childBridge = bridge.pageBridge((result) {
      if (!finished.isCompleted) finished.complete(result);
      if (result['nextAction'] == 'login_success') {
        bridge.handle(['vip.onFinish', result]);
      }
    })..begin();
    final child = createSession(url, childBridge);
    unawaited(
      child.done.then((_) {
        childBridge.cancel();
        if (!finished.isCompleted) finished.complete(const {});
      }),
    );
    Future<void> release() async {
      childBridge.cancel();
      await child.close();
      sessions.remove(child);
    }

    // Return tickets without waiting for native disposal.
    finished.future.then((_) => release()).ignore();
    try {
      await present(child);
      return observe ? await finished.future : const {};
    } catch (_) {
      await release();
      rethrow;
    }
  };

  bridge.begin();
  final session = createSession(loginUrl, bridge);
  unawaited(session.done.then((_) => bridge.cancel()));
  try {
    await present(session);
    return await bridge.result;
  } finally {
    closing = true;
    bridge.cancel();
    // Close children before their parent.
    for (final opened in sessions.reversed.toList()) {
      await opened.close();
    }
  }
}
