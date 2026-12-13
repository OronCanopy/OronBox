import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/app/generated/app_localizations_en.dart';
import 'package:oronbox/src/commands/command_protocol.dart';
import 'package:oronbox/src/features/messages/application/message_center.dart';
import 'package:oronbox/src/features/messages/application/message_presentation.dart';
import 'package:oronbox/src/host/application_host_provider.dart';

void main() {
  test('creator inbox maps review targets and keeps operations separate from OronBox messages', () async {
    final host = _CreatorMessageHost();
    final container = ProviderContainer(
      overrides: [applicationHostProvider.overrideWithValue(host)],
    );
    addTearDown(container.dispose);
    final subscription = container.listen(creatorInboxProvider, (_, _) {});
    addTearDown(subscription.close);
    final initial = await container.read(creatorInboxProvider.future);
    expect(
      initial.messages.single.targetLocation,
      '/resources/creator/reviews/12',
    );
    expect(initial.messages.single.read, isFalse);
    expect(initial.unread, 1);
    await container.read(creatorInboxProvider.notifier).read('notice');
    expect(
      container.read(creatorInboxProvider).requireValue.messages.single.read,
      isTrue,
    );
    expect(
      await container.read(creatorInboxProvider.notifier).clear(),
      isFalse,
    );
    await container.read(creatorInboxProvider.notifier).remove('notice');
    expect(container.read(creatorInboxProvider).requireValue.messages, isEmpty);
    expect(host.methods, isNot(contains('message.clear')));
    expect(host.methods, contains('creator.inbox.read'));
    expect(host.methods, contains('creator.inbox.delete'));
  });
  test('creator messages remain visible when unread counting fails', () async {
    final host = _FailingUnreadHost();
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [applicationHostProvider.overrideWithValue(host)],
    );
    addTearDown(container.dispose);
    final subscription = container.listen(creatorInboxProvider, (_, _) {});
    addTearDown(subscription.close);
    final unread = container.listen(creatorInboxUnreadProvider, (_, _) {});
    addTearDown(unread.close);
    await expectLater(
      container.read(creatorInboxUnreadProvider.future),
      throwsA(isA<CommandError>()),
    );
    final result = await container.read(creatorInboxProvider.future);
    expect(result.messages.single.id, 'notice');
    expect(result.unread, 1);
  });
  test('empty read_at remains unread', () {
    final message = UserMessage.fromJson({'id': 'm', 'read_at': ''});
    expect(message.read, isFalse);
  });

  test(
    'opening a target marks the message read without waiting for network',
    () async {
      final host = _MessageHost();
      final container = ProviderContainer(
        overrides: [applicationHostProvider.overrideWithValue(host)],
      );
      addTearDown(container.dispose);

      await container.read(messageCenterProvider.future);
      final pending = container.read(messageCenterProvider.notifier).read('m1');
      await Future<void>.delayed(Duration.zero);

      final optimistic = container.read(messageCenterProvider).requireValue;
      expect(optimistic.messages.single.read, isTrue);
      expect(optimistic.unread, 0);

      host.readGate.complete();
      await pending;
    },
  );

  test('parses structured metadata and localizes its presentation', () {
    final message = UserMessage.fromJson({
      'id': 'm2',
      'kind': 'review_result',
      'event': 'review.rejected',
      'data': {
        'resource_id': 'resource-2',
        'revision_id': 'revision-2',
        'note': 'Add a clearer preview',
      },
      'created_at': '2026-08-28T10:00:00Z',
    });

    final presentation = MessagePresentation.localize(
      AppLocalizationsEn(),
      message,
    );

    expect(message.targetResourceId, 'resource-2');
    expect(presentation.title, 'Resource needs changes');
    expect(presentation.body, 'Review note: Add a clearer preview');
  });

  test('formats rich metadata when resource_name and version are present', () {
    final message = UserMessage.fromJson({
      'id': 'm2b',
      'kind': 'review_result',
      'event': 'review.approved',
      'data': {
        'resource_id': 'com.shell.terminal',
        'resource_name': 'Shell++',
        'version': '1.0.2',
      },
      'created_at': '2026-10-26T01:00:00Z',
    });

    final presentation = MessagePresentation.localize(
      AppLocalizationsEn(),
      message,
    );

    expect(presentation.title, 'Shell++ 1.0.2 · Resource approved');
    expect(presentation.body, 'Your submission passed review.');
  });

  test('keeps resource target metadata without comment targets', () {
    final message = UserMessage.fromJson({
      'id': 'm3',
      'kind': 'comment_reply',
      'event': 'legacy.comment_reply',
      'data': {'ref': 'comment-3', 'resource_id': 'resource-3'},
      'created_at': '2026-08-28T10:00:00Z',
    });

    expect(message.targetResourceId, 'resource-3');
    expect(message.targetResourceId, 'resource-3');
  });

  test('parses review case deep links from message metadata', () {
    final message = UserMessage.fromJson({
      'id': 'm4',
      'kind': 'review_result',
      'event': 'review.rejected',
      'data': {'review_case_id': 'review-4'},
      'created_at': '2026-08-28T10:00:00Z',
    });

    expect(message.targetReviewId, 'review-4');
  });

  test('formats comprehensive rich metadata across message domains', () {
    final en = AppLocalizationsEn();

    // Review messages retain their generic review state and reviewer.
    final approvedMsg = UserMessage.fromJson({
      'id': 'msg-approved',
      'kind': 'review_result',
      'event': 'review.approved',
      'data': {
        'resource_name': 'Retro Dial',
        'version': '2.1.0',
        'reviewer_name': 'bob_reviewer',
      },
      'created_at': '2026-10-26T01:00:00Z',
    });
    final approvedPresentation = MessagePresentation.localize(en, approvedMsg);
    expect(approvedPresentation.title, 'Retro Dial 2.1.0 · Resource approved');
    expect(approvedPresentation.body, 'Reviewer: bob_reviewer');

    // 4. review.rejected with checklist items and note
    final rejectedMsg = UserMessage.fromJson({
      'id': 'msg-rejected',
      'kind': 'review_result',
      'event': 'review.rejected',
      'data': {
        'resource_name': 'Retro Dial',
        'version': '2.1.1',
        'reviewer_name': 'bob_reviewer',
        'note': 'Please re-export icon at 128x128',
      },
      'created_at': '2026-10-26T01:00:00Z',
    });
    final rejectedPresentation = MessagePresentation.localize(en, rejectedMsg);
    expect(
      rejectedPresentation.title,
      'Retro Dial 2.1.1 · Resource needs changes',
    );
    expect(
      rejectedPresentation.body,
      'Review note: Please re-export icon at 128x128\nReviewer: bob_reviewer',
    );

    // Resource and account status messages remain supported.
    final suspendedMsg = UserMessage.fromJson({
      'id': 'msg-suspended',
      'kind': 'moderation',
      'event': 'resource.suspended',
      'data': {
        'resource_name': 'Astral Watch',
        'reason': 'Copyright infringement complaint',
        'operator_name': 'OrPudding',
      },
      'created_at': '2026-10-26T01:00:00Z',
    });
    final suspendedPresentation = MessagePresentation.localize(
      en,
      suspendedMsg,
    );
    expect(suspendedPresentation.title, 'Astral Watch · Resource delisted');
    expect(
      suspendedPresentation.body,
      'Reason: Copyright infringement complaint\nOperator: OrPudding',
    );

    final banMsg = UserMessage.fromJson({
      'id': 'msg-ban',
      'kind': 'account',
      'event': 'account.ban',
      'data': {
        'reason': 'Malicious payload in uploaded package',
        'operator_name': 'OrPudding',
      },
      'created_at': '2026-10-26T01:00:00Z',
    });
    final banPresentation = MessagePresentation.localize(en, banMsg);
    expect(banPresentation.title, 'Account suspended');
    expect(
      banPresentation.body,
      'Reason: Malicious payload in uploaded package\nOperator: OrPudding',
    );
  });
}

class _CreatorMessageHost implements OronBoxCommandBus {
  final methods = <String>[];
  bool removed = false;
  @override
  Stream<CommandEvent> get events => const Stream.empty();
  @override
  Future<void> close() async {}
  @override
  Future<CommandResult> execute(OronBoxCommand command) async {
    methods.add(command.method);
    return CommandResult.success(switch (command.method) {
      'creator.inbox.list' => {
        'items': [
          if (!removed)
            {
              'id': 'notice',
              'kind': 'cc-notice',
              'title': 'Review',
              'body': 'Changes requested',
              'createdAt': '2026-12-10T12:00:00Z',
              'readAt': null,
              'metadata': {'prNumber': 12},
            },
        ],
        'hasMore': false,
        'nextCursor': null,
      },
      'creator.inbox.unread' => {'count': removed ? 0 : 1},
      'creator.inbox.delete' => {'ok': removed = true},
      _ => {'ok': true},
    });
  }
}

class _MessageHost implements OronBoxCommandBus {
  final readGate = Completer<void>();

  @override
  Stream<CommandEvent> get events => const Stream.empty();

  @override
  Future<CommandResult> execute(OronBoxCommand command) async {
    if (command.method == 'message.list') {
      return CommandResult.success({
        'unread': 1,
        'messages': [
          {
            'id': 'm1',
            'kind': 'comment',
            'title': 'Reply',
            'body': 'Body',
            'created_at': '2026-07-27T12:00:00Z',
            'target_resource_id': 'resource-1',
          },
        ],
      });
    }
    if (command.method == 'message.read') {
      await readGate.future;
      return const CommandResult.success(<String, Object?>{});
    }
    return CommandResult.failure(CommandError('unexpected', command.method));
  }

  @override
  Future<void> close() async {}
}

class _FailingUnreadHost extends _CreatorMessageHost {
  @override
  Future<CommandResult> execute(OronBoxCommand command) async =>
      command.method == 'creator.inbox.unread'
      ? const CommandResult.failure(CommandError('network_error', 'Offline'))
      : super.execute(command);
}
