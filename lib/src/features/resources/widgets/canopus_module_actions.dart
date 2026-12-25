import 'package:oronbox/src/core/models/device.dart';
import 'package:oronbox/src/features/devices/controllers/device_manager.dart';
import 'package:oronbox/src/features/devices/utils/device_address.dart';
import 'package:oronbox/src/device/xiaomi/protocol/generated/wear_factory.pbenum.dart'
    show FactoryMode;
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
  required WidgetRef ref,
  String? device,
}) async {
  final l = AppLocalizations.of(context)!;
  final state = ref.read(deviceManagerProvider);
  final current = state.currentDevice;
  final target = device == null || deviceAddressEquals(current?.addr, device)
      ? current
      : state.pairedDevices
            .where((d) => deviceAddressEquals(d.addr, device))
            .firstOrNull;
  final canRestart = target?.showEngineeringRestart == true;
  final host = ref.read(applicationHostProvider);
  var busy = false;
  String? error;
  await OronBoxDialog.show<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, update) => PopScope(
        canPop: !busy,
        child: AlertDialog(
          title: Text(installed ? l.canopusInstalled : l.canopusRestartTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                canRestart
                    ? (installed
                          ? l.canopusRestartInstalled(name)
                          : l.canopusRestartEnabled(name))
                    : (installed
                          ? l.canopusManualRestartInstalled(name)
                          : l.canopusManualRestartEnabled(name)),
              ),
              if (error != null) ...[
                const SizedBox(height: 12),
                Text(
                  error!,
                  style: TextStyle(color: Theme.of(ctx).colorScheme.error),
                ),
              ],
            ],
          ),
          actions: [
            if (canRestart)
              TextButton(
                onPressed: busy
                    ? null
                    : () async {
                        update(() {
                          busy = true;
                          error = null;
                        });
                        try {
                          final result = await host.execute(
                            OronBoxCommand(
                              method: 'miwear.engineering.mode.set',
                              params: {
                                'mode': FactoryMode.USER.value,
                                'device': target!.addr,
                              },
                            ),
                          );
                          if (!result.ok) throw result.error!;
                          if (ctx.mounted) Navigator.pop(ctx);
                        } catch (failure) {
                          if (!ctx.mounted) return;
                          update(() {
                            busy = false;
                            error = localizedErrorMessage(l, failure);
                          });
                        }
                      },
                child: busy
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l.canopusRestartDevice),
              ),
            FilledButton(
              onPressed: busy ? null : () => Navigator.pop(ctx),
              child: Text(l.resourceAstroBoxPurchaseAction),
            ),
          ],
        ),
      ),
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
              await showCanopusRestart(
                context,
                name,
                installed: false,
                ref: ref,
                device: device,
              );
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
                    child: Center(child: CircularProgressIndicator()),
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
