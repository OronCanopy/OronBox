import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/app/modal/unofficial_build_dialog.dart';
import 'package:oronbox/src/app/utils/error_localization.dart';
import 'package:oronbox/src/app/widgets/app_scaffold_messenger.dart';
import 'package:oronbox/src/features/accounts/application/host_accounts.dart';
import 'package:oronbox/src/features/accounts/services/oplus_account_web_bridge.dart';
import 'package:oronbox/src/features/accounts/services/oplus_account_web_login.dart';

Future<void> showOPlusAccountLogin(
  BuildContext context, {
  bool importDevices = false,
}) async {
  if (!await ensureOfficialFeature(context, OfficialFeature.oplusCloud)) return;
  if (!context.mounted) return;
  final l10n = AppLocalizations.of(context)!;
  final container = ProviderScope.containerOf(context);
  final accounts = container.read(hostAccountsProvider.notifier);
  final current = container.read(hostAccountsProvider).oplus;
  if (current.isBusy) return;
  try {
    if (current.isSignedIn && !importDevices) {
      final signOut = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n.settingsOPlusAccount),
          content: Text(
            current.username?.isNotEmpty == true
                ? current.username!
                : current.userId ?? '',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.settingsCancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.bandBbsLogout),
            ),
          ],
        ),
      );
      if (signOut == true) await accounts.logout('oplus');
      return;
    }
    var account = await accounts.loginOPlus((request) async {
      if (!context.mounted) return null;
      return openOPlusAccountWebLogin(
        context,
        loginUrl: request.url,
        allowedOrigins: request.origins,
        bridge: OPlusAccountWebBridge(
          clientHeaders: request.headers,
          clientContext: request.context,
          envInfo: request.environment,
          apiDomain: request.apiDomain,
          onToast: (message) {
            if (!context.mounted) return;
            appScaffoldMessengerOf(context)
                .showSnackBar(SnackBar(content: Text(message)));
          },
        ),
      );
    });
    if (importDevices && account.isSignedIn) {
      account = await accounts.importDevices('oplus');
    }
    if (context.mounted && account.isSignedIn) {
      appScaffoldMessengerOf(context).showSnackBar(
        SnackBar(
          content: Text(
            importDevices
                ? l10n.deviceAccountImportedDevices(account.syncedDevices)
                : l10n.settingsOPlusAccountSignedIn,
          ),
        ),
      );
    }
  } catch (error) {
    if (context.mounted) {
      appScaffoldMessengerOf(context).showSnackBar(
        SnackBar(content: Text(localizedErrorMessage(l10n, error))),
      );
    }
  }
}
