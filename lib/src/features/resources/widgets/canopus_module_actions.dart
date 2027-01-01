import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/app/utils/error_localization.dart';
import 'package:oronbox/src/app/widgets/dialog_helper.dart';
import 'package:oronbox/src/app/widgets/app_scaffold_messenger.dart';
import 'package:oronbox/src/commands/command_protocol.dart';
import 'package:oronbox/src/host/application_host_provider.dart';

Future<void> showCanopusRestart(
  BuildContext context,
  String name, {
  required bool installed,
}) async {
  final l = AppLocalizations.of(context)!;
  await OronBoxDialog.show<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(installed ? l.canopusInstalled : l.canopusRestartTitle),
      content: Text(
        installed
            ? l.canopusManualRestartInstalled(name)
            : l.canopusManualRestartEnabled(name),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text(l.resourceAstroBoxPurchaseAction),
        ),
      ],
    ),
  );
}

Future<void> enableCanopusModule(
  BuildContext context,
  WidgetRef ref, {
  required String moduleId,
  required String name,
  String? device,
  required bool enable,
  required bool activate,
}) async {
  final l = AppLocalizations.of(context)!;
  final host = ref.read(applicationHostProvider);
  var needsEnable = enable;
  var enabledHere = false;
  var busy = true;
  String? failure;
  await OronBoxDialog.show<void>(
    context: context,
    clickMaskDismiss: false,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, update) {
        Future<void> run() async {
          try {
            if (needsEnable) {
              final result = await host.execute(
                OronBoxCommand(
                  method: 'device.canopus.enable',
                  params: {
                    'moduleId': moduleId,
                    'enabled': true,
                    if (device != null) 'device': device,
                  },
                ),
              );
              if (!result.ok) throw result.error!;
              needsEnable = false;
              enabledHere = true;
            }
            var reboot = false;
            if (activate) {
              final result = await host.execute(
                OronBoxCommand(
                  method: 'device.canopus.activate',
                  params: {
                    'moduleId': moduleId,
                    if (device != null) 'device': device,
                  },
                ),
              );
              if (!result.ok) throw result.error!;
              reboot = (result.value as Map?)?['rebootRequired'] == true;
            }
            if (!ctx.mounted) return;
            Navigator.pop(ctx);
            if (!context.mounted) return;
            if (reboot) {
              await showCanopusRestart(context, name, installed: false);
            } else {
              appScaffoldMessengerOf(context).showSnackBar(
                SnackBar(
                  content: Text(
                    !activate
                        ? l.canopusEnabled(name)
                        : enabledHere
                        ? l.canopusEnabledActivated(name)
                        : l.canopusActivated(name),
                  ),
                ),
              );
            }
          } catch (error) {
            if (!ctx.mounted) return;
            update(() {
              busy = false;
              failure = localizedErrorMessage(l, error);
            });
          }
        }

        if (busy && failure == null) {
          failure = '';
          Future.microtask(run);
        }
        return PopScope(
          canPop: !busy,
          child: AlertDialog(
            title: Text(
              busy
                  ? (activate ? l.canopusEnableActivate : l.canopusEnableOnly)
                  : needsEnable
                  ? l.canopusEnableFailed
                  : l.canopusActivateFailed,
            ),
            content: busy
                ? const SizedBox(
                    height: 48,
                    child: Center(child: LoadingIndicator()),
                  )
                : Text(
                    needsEnable
                        ? l.canopusEnableFailureBody(name, failure ?? '')
                        : l.canopusActivateFailureBody(name, failure ?? ''),
                  ),
            actions: busy
                ? []
                : [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: Text(l.canopusLater),
                    ),
                    FilledButton(
                      onPressed: () => update(() {
                        failure = null;
                        busy = true;
                      }),
                      child: Text(
                        needsEnable ? l.retry : l.canopusRetryActivate,
                      ),
                    ),
                  ],
          ),
        );
      },
    ),
  );
}
