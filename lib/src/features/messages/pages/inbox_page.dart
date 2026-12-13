import 'package:oronbox/src/app/widgets/app_scaffold_messenger.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/widgets/inline_markdown_text.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/app/utils/error_localization.dart';
import 'package:oronbox/src/app/widgets/app_state_view.dart';
import 'package:oronbox/src/app/widgets/page_container.dart';
import 'package:oronbox/src/app/widgets/sys_app_bar.dart';
import 'package:oronbox/src/features/messages/application/message_center.dart';
import 'package:oronbox/src/features/messages/application/message_presentation.dart';

class InboxPage extends ConsumerStatefulWidget {
  const InboxPage({super.key, this.creator = false});
  final bool creator;
  @override
  ConsumerState<InboxPage> createState() => _InboxPageState();
}

class _InboxPageState extends ConsumerState<InboxPage> {
  bool get creator => widget.creator;
  AppLifecycleListener? _lifecycle;
  @override
  void initState() {
    super.initState();
    if (creator) {
      _lifecycle = AppLifecycleListener(
        onResume: () {
          if (mounted) ref.invalidate(creatorInboxProvider);
        },
      );
    }
  }

  @override
  void dispose() {
    _lifecycle?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = creator ? creatorInboxProvider : messageCenterProvider;
    final state = ref.watch(provider);
    return Scaffold(
      appBar: SysAppBar(
        secondary: true,
        title: Text(l10n.inbox),
        actions: [
          if (!creator)
            IconButton(
              tooltip: l10n.inboxClear,
              onPressed: state.value?.messages.isNotEmpty == true
                  ? () async {
                      final cleared = await ref.read(provider.notifier).clear();
                      if (!cleared && context.mounted) {
                        appScaffoldMessengerOf(context).showSnackBar(
                          SnackBar(content: Text(l10n.inboxClearFailed)),
                        );
                      }
                    }
                  : null,
              icon: const Icon(Icons.clear_all),
            ),
        ],
      ),
      body: state.when(
        loading: () => LoadingView(message: l10n.inboxLoading),
        error: (error, _) => ErrorStateView(
          message: localizedErrorMessage(l10n, error),
          onRetry: () => ref.read(provider.notifier).refresh(),
        ),
        data: (value) => RefreshIndicator(
          onRefresh: () => ref.read(provider.notifier).refresh(),
          child: value.messages.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.only(
                    bottom: bottomContentPadding(context),
                  ),
                  children: [
                    PageContainer(
                      child: SizedBox(
                        height: MediaQuery.sizeOf(context).height * .65,
                        child: EmptyStateView(
                          icon: Icons.notifications_none_rounded,
                          title: l10n.inboxEmpty,
                        ),
                      ),
                    ),
                  ],
                )
              : ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.only(
                    bottom: bottomContentPadding(context),
                  ),
                  children: [
                    PageContainer(
                      child: Column(
                        children: [
                          ...value.messages.map((message) {
                            final presentation = MessagePresentation.localize(
                              l10n,
                              message,
                            );
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              color: Theme.of(context)
                                  .colorScheme
                                  .surfaceContainerHighest
                                  .withValues(alpha: .5),
                              clipBehavior: Clip.antiAlias,
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                leading: Icon(
                                  message.read
                                      ? Icons.mail_outline
                                      : Icons.mark_email_unread,
                                ),
                                trailing: creator
                                    ? IconButton(
                                        tooltip: l10n.delete,
                                        icon: const Icon(Icons.delete_outline),
                                        onPressed: () async {
                                          try {
                                            await ref
                                                .read(provider.notifier)
                                                .remove(message.id);
                                          } catch (error) {
                                            if (context.mounted) {
                                              appScaffoldMessengerOf(context)
                                                  .showSnackBar(
                                                    SnackBar(
                                                      content: Text(
                                                        localizedErrorMessage(
                                                          l10n,
                                                          error,
                                                        ),
                                                      ),
                                                    ),
                                                  );
                                            }
                                          }
                                        },
                                      )
                                    : null,
                                title: Text(
                                  presentation.title,
                                  style: TextStyle(
                                    fontWeight: message.read
                                        ? null
                                        : FontWeight.bold,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    InlineMarkdownText(presentation.body),
                                    const SizedBox(height: 4),
                                    Text(
                                      _messageTime(message.createdAt),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                  ],
                                ),
                                onTap: () async {
                                  final read = ref
                                      .read(provider.notifier)
                                      .read(message.id);
                                  final target = message.targetLocation;
                                  if (target != null) context.go(target);
                                  await read;
                                },
                              ),
                            );
                          }),
                          if (value.hasMore)
                            TextButton(
                              onPressed: value.loadingMore
                                  ? null
                                  : () async {
                                      try {
                                        await ref
                                            .read(provider.notifier)
                                            .loadMore();
                                      } catch (error) {
                                        if (context.mounted) {
                                          appScaffoldMessengerOf(context)
                                              .showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    localizedErrorMessage(
                                                      l10n,
                                                      error,
                                                    ),
                                                  ),
                                                ),
                                              );
                                        }
                                      }
                                    },
                              child: value.loadingMore
                                  ? const CircularProgressIndicator()
                                  : Text(l10n.loadMore),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  String _messageTime(DateTime value) {
    final date = value.toLocal();
    String two(int number) => number.toString().padLeft(2, '0');
    return '${date.year}-${two(date.month)}-${two(date.day)} '
        '${two(date.hour)}:${two(date.minute)}';
  }
}
