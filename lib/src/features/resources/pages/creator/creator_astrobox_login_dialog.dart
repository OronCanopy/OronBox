import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/commands/command_protocol.dart';
import 'package:oronbox/src/features/accounts/services/account_authorization_webview.dart';
import 'package:oronbox/src/host/application_host_provider.dart';
import 'package:oronbox/src/features/messages/application/message_center.dart';
import 'package:oronbox/src/features/resources/application/creator/creator_workspace_controller.dart';

Future<bool?> showCreatorAstroBoxLogin(BuildContext context) async {
  final container = ProviderScope.containerOf(context);
  final host = container.read(applicationHostProvider);
  final title = AppLocalizations.of(context)!.creatorAstroBoxLogin;
  final started = await host.execute(
    const OronBoxCommand(method: 'creator.astrobox.start'),
  );
  if (!started.ok) throw started.error!;
  if (!context.mounted) return false;
  final value = started.value as Map;
  final callback = await openAccountAuthorizationWebView(
    context,
    title: title,
    account: 'astrobox',
    url: value['authorization_url'] as String,
    callbacks: [value['callback'] as String],
  );
  if (callback == null) return false;
  final result = await host.execute(
    OronBoxCommand(
      method: 'creator.astrobox.login',
      params: {'callback': callback},
    ),
  );
  if (!result.ok) throw result.error!;
  await container.read(creatorWorkspaceProvider.notifier).refresh();
  container.invalidate(creatorInboxUnreadProvider);
  return true;
}
