import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/app/utils/error_localization.dart';
import 'package:oronbox/src/app/widgets/app_scaffold_messenger.dart';
import 'package:oronbox/src/app/widgets/dialog_helper.dart';
import 'package:oronbox/src/features/devices/controllers/device_manager.dart';
import 'package:oronbox/src/features/resources/services/download_queue_notifier.dart';
import 'package:oronbox/src/features/resources/services/install_queue_notifier.dart';

import '../application/update_availability.dart';
import '../services/update_reminder_service.dart';
import 'update_reminder_dialog.dart';

class UpdateActionButton extends ConsumerStatefulWidget {
  const UpdateActionButton({
    super.key,
    required this.checkKey,
    required this.itemId,
  });

  final UpdateCheckKey checkKey;
  final String itemId;

  @override
  ConsumerState<UpdateActionButton> createState() => _UpdateActionButtonState();
}

class _UpdateActionButtonState extends ConsumerState<UpdateActionButton> {
  bool _running = false;

  Future<void> _update(List<UpdateReminderItem> items) async {
    setState(() => _running = true);
    final l10n = AppLocalizations.of(context)!;
    try {
      if (items.length > 1 || items.single.purchaseRequired) {
        await OronBoxDialog.show<void>(
          context: context,
          clickMaskDismiss: false,
          builder: (_) => UpdateReminderDialog(
            kind: widget.checkKey.$1,
            deviceName: null,
            showSilenceOption: false,
            items: items,
            onDismiss: (_, _) {},
            onHandled: () {},
          ),
        );
      } else {
        final item = items.single;
        if (item.available?.call() == false || item.isPending) {
          return;
        }
        if (await item.install?.call() == true) {
          if (widget.checkKey.$1 == UpdateReminderKind.plugins && mounted) {
            ref
                .read(updateAvailabilityProvider.notifier)
                .invalidate(widget.checkKey);
            await ref
                .read(updateAvailabilityProvider.notifier)
                .check(
                  widget.checkKey,
                  ref.read(updateReminderServiceProvider).plugins,
                );
          }
        } else if (mounted) {
          appScaffoldMessengerOf(
            context,
          ).showSnackBar(SnackBar(content: Text(l10n.updateReminderChanged)));
        }
      }
    } catch (error) {
      if (mounted) {
        appScaffoldMessengerOf(context).showSnackBar(
          SnackBar(content: Text(localizedErrorMessage(l10n, error))),
        );
      }
    } finally {
      if (mounted) setState(() => _running = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.checkKey.$1 != UpdateReminderKind.plugins) {
      ref.watch(
        deviceManagerProvider.select(
          (state) => (
            state.currentDevice?.addr,
            state.protocolState,
            state.apps,
            state.watchfaces,
          ),
        ),
      );
    }
    final items =
        (ref.watch(updateAvailabilityProvider)[widget.checkKey]?.items ??
                const <UpdateReminderItem>[])
            .where(
              (item) =>
                  (item.group ?? item.id) == widget.itemId &&
                  (item.available?.call() ?? true),
            )
            .toList();
    if (items.isEmpty) return const SizedBox.shrink();
    if (widget.checkKey.$1 != UpdateReminderKind.plugins) {
      ref.watch(downloadQueueProvider);
      ref.watch(installQueueProvider);
    }
    final progress = items
        .map((item) => item.taskProgress?.call())
        .nonNulls
        .firstOrNull;
    final pending = progress != null;
    final l10n = AppLocalizations.of(context)!;
    final status = progress?.status;
    final percent = ((progress?.progress ?? 0) * 100).round().toString();
    final label = switch (status) {
      ResourceTaskStatus.downloading => l10n.queueStatusDownloading(percent),
      ResourceTaskStatus.installing => l10n.queueStatusInstalling(percent),
      _ => pending ? l10n.queueStatusPending : l10n.updateReminderInstall,
    };
    return TextButton(
      onPressed: _running || pending ? null : () => _update(items),
      child: _running
          ? const SizedBox.square(
              dimension: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Text(label),
    );
  }
}
