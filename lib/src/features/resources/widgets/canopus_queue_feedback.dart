import 'package:oronbox/src/host/application_host_provider.dart';

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:oronbox/src/app/modal/global_modal_coordinator.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/app/widgets/dialog_helper.dart';

import '../services/install_queue_notifier.dart';
import 'canopus_module_actions.dart';

class CanopusQueueFeedback extends ConsumerStatefulWidget {
  const CanopusQueueFeedback({super.key, required this.child});
  final Widget child;
  @override
  ConsumerState<CanopusQueueFeedback> createState() =>
      _CanopusQueueFeedbackState();
}

class _CanopusQueueFeedbackState extends ConsumerState<CanopusQueueFeedback> {
  final _pending = <InstallTask>[];
  bool _showing = false;
  bool _initialized = false;
  final _states = <String, ResourceTaskStatus>{};

  Future<void> _drain() async {
    if (_showing ||
        !mounted ||
        ref.read(globalModalCoordinatorProvider).activeModal != null) {
      return;
    }
    final context = OronBoxDialog.observer.currentContext;
    if (context == null || !context.mounted) return;
    _showing = true;
    try {
      while (_pending.isNotEmpty && mounted && context.mounted) {
        if (!context.mounted) break;
        final task = _pending.removeAt(0);

        final l = AppLocalizations.of(context)!;
        if (task.errorCode == 'canopus_manager_unresponsive') {
          final retry = await OronBoxDialog.show<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: Text(l.canopusManagerTitle),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.canopusManagerMessage),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(ctx, false);
                      context.push(
                        '/resources/detail/canopus_manager?source=astroboxRepo',
                      );
                    },
                    child: Text(l.canopusManagerGet),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: Text(l.cancel),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: Text(l.canopusManagerRetry),
                ),
              ],
            ),
          );
          final waiting = _pending
              .where(
                (item) =>
                    item.errorCode == 'canopus_manager_unresponsive' &&
                    item.deviceId == task.deviceId,
              )
              .toList();
          _pending.removeWhere((item) => waiting.contains(item));
          if (retry == true && mounted && context.mounted) {
            final queue = ref.read(installQueueProvider.notifier);
            for (final item in [task, ...waiting]) {
              queue.retry(item.id);
            }
            if (kIsWeb) queue.start();
          }
          continue;
        }
        final result = task.canopusResult;
        final id = result?['moduleId']?.toString();
        if (id == null || id.isEmpty) continue;
        final name = task.resource?.name ?? id;
        if (result?['rebootRequired'] == true) {
          if (!context.mounted) break;
          await showCanopusRestart(
            context,
            name,
            installed: true,
            host: ref.read(applicationHostProvider),
            device: task.deviceId,
          );
          continue;
        }
        if (!context.mounted) break;
        final action = await OronBoxDialog.show<int>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(l.canopusInstalled),
            content: Text(l.canopusInstallChoice(name)),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, 0),
                child: Text(l.canopusLater),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, 1),
                child: Text(l.canopusEnableOnly),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, 2),
                child: Text(l.canopusEnableActivate),
              ),
            ],
          ),
        );
        if (!mounted || !context.mounted || action == null || action == 0) {
          continue;
        }
        await enableCanopusModule(
          context,
          ref,
          moduleId: id,
          name: name,
          device: task.deviceId,
          enable: true,
          activate: action == 2,
        );
      }
    } finally {
      _showing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(globalModalCoordinatorProvider, (_, next) {
      if (next.activeModal == null && _pending.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) unawaited(_drain());
        });
      }
    });
    ref.listen(installQueueProvider, (previous, next) {
      if (!next.loaded) return;
      for (final task in next.tasks) {
        final before = _states[task.id];
        if (_initialized &&
            before != task.status &&
            (task.canopusResult != null &&
                    task.status == ResourceTaskStatus.completed ||
                task.errorCode == 'canopus_manager_unresponsive' &&
                    task.status == ResourceTaskStatus.pending)) {
          _pending.add(task);
        }
        _states[task.id] = task.status;
      }
      final ids = next.tasks.map((task) => task.id).toSet();
      _states.removeWhere((id, _) => !ids.contains(id));
      _initialized = true;
      if (_pending.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) unawaited(_drain());
        });
      }
    });
    return widget.child;
  }
}
