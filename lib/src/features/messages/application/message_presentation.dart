import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/features/messages/application/message_center.dart';

class MessagePresentation {
  const MessagePresentation({required this.title, required this.body});

  final String title;
  final String body;

  factory MessagePresentation.localize(
    AppLocalizations l10n,
    UserMessage message,
  ) {
    final data = message.data;
    String text(String key) => data[key]?.toString().trim() ?? '';
    String formatSubject(String baseTitle) {
      final name = text('resource_name').isNotEmpty
          ? text('resource_name')
          : (text('title').isNotEmpty && text('title') != baseTitle)
          ? text('title')
          : '';
      final version = text('version');
      if (name.isEmpty && version.isEmpty) return baseTitle;
      if (name.isNotEmpty && version.isNotEmpty) {
        return '$name $version · $baseTitle';
      }
      if (name.isNotEmpty) return '$name · $baseTitle';
      return '$version · $baseTitle';
    }

    String accountRole(String role) => switch (role) {
      'user' => l10n.messageRoleUser,
      'reviewer' => l10n.messageRoleReviewer,
      'admin' => l10n.messageRoleAdministrator,
      _ => role,
    };

    final event = message.event;
    switch (event) {
      case 'review.approved':
        final note = text('note');
        final reviewer = text('reviewer_name');
        final paragraphs = <String>[];
        if (note.isNotEmpty) {
          paragraphs.add(l10n.messageReviewNoteBody(note));
        } else if (reviewer.isEmpty) {
          paragraphs.add(l10n.messageApprovedBody);
        }
        if (reviewer.isNotEmpty) {
          paragraphs.add(l10n.messageReviewerPrefix(reviewer));
        }
        return MessagePresentation(
          title: formatSubject(l10n.messageReviewApprovedTitle),
          body: paragraphs.join('\n'),
        );
      case 'review.rejected':
        final note = text('note').isNotEmpty ? text('note') : text('reason');
        final reviewer = text('reviewer_name');
        final paragraphs = <String>[];
        if (note.isNotEmpty) {
          paragraphs.add(l10n.messageReviewNoteBody(note));
        } else {
          paragraphs.add(l10n.messageNeedsChangesBody);
        }
        if (reviewer.isNotEmpty) {
          paragraphs.add(l10n.messageReviewerPrefix(reviewer));
        }
        return MessagePresentation(
          title: formatSubject(l10n.messageReviewRejectedTitle),
          body: paragraphs.join('\n'),
        );
      case 'resource.suspended':
      case 'resource.frozen':
      case 'resource.deleted':
      case 'resource.restored':
        final title = switch (event) {
          'resource.suspended' => formatSubject(
            l10n.messageResourceSuspendedTitle,
          ),
          'resource.frozen' => formatSubject(l10n.messageResourceFrozenTitle),
          'resource.deleted' => formatSubject(l10n.messageResourceDeletedTitle),
          _ => formatSubject(l10n.messageResourceRestoredTitle),
        };
        final lines = <String>[];
        final reason = text('reason');
        if (reason.isNotEmpty) {
          lines.add(l10n.messageReasonBody(reason));
        } else {
          lines.add(l10n.messageStatusChangedBody);
        }
        final operator = text('operator_name').isNotEmpty
            ? text('operator_name')
            : text('moderator_name');
        if (operator.isNotEmpty) {
          lines.add(l10n.messageOperatorPrefix(operator));
        }
        return MessagePresentation(title: title, body: lines.join('\n'));
      case 'account.ban':
      case 'account.freeze_creator':
        final title = event == 'account.ban'
            ? l10n.messageAccountBannedTitle
            : l10n.messageCreatorFrozenTitle;
        final lines = <String>[];
        final reason = text('reason');
        if (reason.isNotEmpty) {
          lines.add(l10n.messageReasonBody(reason));
        } else {
          lines.add(l10n.messageStatusChangedBody);
        }
        final operator = text('operator_name');
        if (operator.isNotEmpty) {
          lines.add(l10n.messageOperatorPrefix(operator));
        }
        return MessagePresentation(title: title, body: lines.join('\n'));
      case 'account.unban':
      case 'account.unfreeze_creator':
        final title = event == 'account.unban'
            ? l10n.messageAccountUnbannedTitle
            : l10n.messageCreatorUnfrozenTitle;
        final lines = <String>[l10n.messageStatusChangedBody];
        final operator = text('operator_name');
        if (operator.isNotEmpty) {
          lines.add(l10n.messageOperatorPrefix(operator));
        }
        return MessagePresentation(title: title, body: lines.join('\n'));
      case 'account.set_role':
        final lines = <String>[
          l10n.messageRoleChangedBody(accountRole(text('role'))),
        ];
        final operator = text('operator_name');
        if (operator.isNotEmpty) {
          lines.add(l10n.messageOperatorPrefix(operator));
        }
        return MessagePresentation(
          title: l10n.messageRoleChangedTitle,
          body: lines.join('\n'),
        );
      case 'admin.message':
      case 'announcement.published':
        return MessagePresentation(title: text('title'), body: text('body'));
      default:
        if (message.legacyTitle.isNotEmpty || message.legacyBody.isNotEmpty) {
          return MessagePresentation(
            title: message.legacyTitle,
            body: message.legacyBody,
          );
        }
        return MessagePresentation(
          title: l10n.messageUnknownTitle,
          body: l10n.messageUnknownBody,
        );
    }
  }
}
