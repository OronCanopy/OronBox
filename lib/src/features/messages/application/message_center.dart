import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oronbox/src/commands/command_protocol.dart';
import 'package:oronbox/src/host/application_host_provider.dart';

final messageCenterProvider =
    AsyncNotifierProvider<MessageCenterController, MessageCenterState>(
      MessageCenterController.new,
    );

final creatorInboxProvider =
    AsyncNotifierProvider.autoDispose<
      MessageCenterController,
      MessageCenterState
    >(() => MessageCenterController(creator: true));

final creatorInboxUnreadProvider = FutureProvider.autoDispose<int>((ref) async {
  final result = await ref
      .read(applicationHostProvider)
      .execute(const OronBoxCommand(method: 'creator.inbox.unread'));
  if (!result.ok) throw result.error!;
  return ((result.value as Map)['count'] as num?)?.toInt() ?? 0;
});

class MessageCenterController extends AsyncNotifier<MessageCenterState> {
  MessageCenterController({this.creator = false});
  final bool creator;
  int _generation = 0;
  @override
  Future<MessageCenterState> build() => _load();

  Future<MessageCenterState> _load({String before = ''}) async {
    final result = await ref
        .read(applicationHostProvider)
        .execute(
          OronBoxCommand(
            method: creator ? 'creator.inbox.list' : 'message.list',
            params: {
              if (!creator) 'size': 20,
              if (before.isNotEmpty) (creator ? 'cursor' : 'before'): before,
            },
          ),
        );
    if (!result.ok) {
      if (result.error?.code == 'auth_required' ||
          result.error?.code == 'unauthorized') {
        return const MessageCenterState();
      }
      throw result.error!;
    }
    final root = (result.value as Map).cast<String, Object?>();
    if (creator) {
      return MessageCenterState(
        unread:
            ref.read(creatorInboxUnreadProvider).asData?.value ??
            (root['items'] as List? ?? const [])
                .whereType<Map>()
                .where((item) => item['readAt'] == null)
                .length,
        messages: [
          for (final item
              in (root['items'] as List? ?? const []).whereType<Map>())
            UserMessage.fromJson({
              'id': item['id'],
              'kind': item['kind'],
              'event': 'cc-notice',
              'title': item['title'],
              'body': item['body'],
              'created_at': item['createdAt'],
              'read_at': item['readAt'],
              'data': {
                'provider': 'astrobox',
                'pull_request_number': (item['metadata'] as Map?)?['prNumber'],
                'resource_id': (item['metadata'] as Map?)?['resourceId'],
              },
            }),
        ],
        nextCursor: root['nextCursor']?.toString() ?? '',
        hasMore: root['hasMore'] == true,
      );
    }
    return MessageCenterState(
      unread: (root['unread'] as num?)?.toInt() ?? 0,
      messages: (root['messages'] as List? ?? const [])
          .whereType<Map>()
          .map((m) => UserMessage.fromJson(m.cast<String, Object?>()))
          .toList(),
      nextCursor: root['next_cursor']?.toString() ?? '',
      hasMore: root['has_more'] == true,
    );
  }

  Future<void> refresh() async {
    final generation = ++_generation;
    final previous = state.value;
    try {
      final next = await _load();
      if (ref.mounted && generation == _generation) state = AsyncData(next);
    } catch (error, stack) {
      if (ref.mounted && generation == _generation) {
        state = previous == null
            ? AsyncError(error, stack)
            : AsyncData(previous);
      }
      rethrow;
    }
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null ||
        !current.hasMore ||
        current.loadingMore ||
        current.nextCursor.isEmpty) {
      return;
    }
    final generation = _generation;
    state = AsyncData(current.copyWith(loadingMore: true));
    try {
      final next = await _load(before: current.nextCursor);
      if (!ref.mounted || generation != _generation) return;
      final latest = state.requireValue;
      final ids = latest.messages.map((m) => m.id).toSet();
      state = AsyncData(
        MessageCenterState(
          messages: [
            ...latest.messages,
            ...next.messages.where((m) => ids.add(m.id)),
          ],
          unread: next.unread,
          hasMore: next.hasMore,
          nextCursor: next.nextCursor,
        ),
      );
    } catch (_) {
      if (ref.mounted && generation == _generation) {
        state = AsyncData(state.requireValue.copyWith(loadingMore: false));
      }
      rethrow;
    }
  }

  Future<void> read(String id) async {
    final current = state.value;
    final generation = _generation;
    final wasUnread =
        current?.messages.any((m) => m.id == id && !m.read) ?? false;
    if (current != null) {
      state = AsyncData(
        current.copyWith(
          unread: wasUnread && current.unread > 0
              ? current.unread - 1
              : current.unread,
          messages: current.messages
              .map((m) => m.id == id ? m.copyWith(read: true) : m)
              .toList(),
        ),
      );
    }
    final result = await ref
        .read(applicationHostProvider)
        .execute(
          OronBoxCommand(
            method: creator ? 'creator.inbox.read' : 'message.read',
            params: {'message': id},
          ),
        );
    if (!result.ok &&
        wasUnread &&
        ref.mounted &&
        generation == _generation &&
        state.value != null) {
      final latest = state.requireValue;
      state = AsyncData(
        latest.copyWith(
          unread: latest.unread + 1,
          messages: latest.messages
              .map((m) => m.id == id ? m.copyWith(read: false) : m)
              .toList(),
        ),
      );
    }
  }

  Future<void> remove(String id) async {
    if (!creator) {
      throw UnsupportedError('Individual message deletion is unavailable');
    }
    final result = await ref
        .read(applicationHostProvider)
        .execute(
          OronBoxCommand(
            method: 'creator.inbox.delete',
            params: {'message': id},
          ),
        );
    if (!result.ok) throw result.error!;
    if (ref.mounted) await refresh();
  }

  Future<bool> clear() async {
    if (creator) return false;
    final generation = _generation;
    final result = await ref
        .read(applicationHostProvider)
        .execute(const OronBoxCommand(method: 'message.clear'));
    if (!result.ok) return false;
    if (ref.mounted && generation == _generation) {
      _generation++;
      state = const AsyncData(MessageCenterState());
    }
    return true;
  }
}

class MessageCenterState {
  const MessageCenterState({
    this.messages = const [],
    this.unread = 0,
    this.hasMore = false,
    this.loadingMore = false,
    this.nextCursor = '',
  });
  final List<UserMessage> messages;
  final int unread;
  final bool hasMore, loadingMore;
  final String nextCursor;
  MessageCenterState copyWith({
    List<UserMessage>? messages,
    int? unread,
    bool? loadingMore,
  }) => MessageCenterState(
    messages: messages ?? this.messages,
    unread: unread ?? this.unread,
    loadingMore: loadingMore ?? this.loadingMore,
    hasMore: hasMore,
    nextCursor: nextCursor,
  );
}

class UserMessage {
  const UserMessage({
    required this.id,
    required this.kind,
    required this.event,
    required this.data,
    required this.legacyTitle,
    required this.legacyBody,
    required this.createdAt,
    required this.read,
    required this.targetResourceId,
    required this.targetReviewId,
  });
  final String id, kind, event, legacyTitle, legacyBody;
  final String targetResourceId, targetReviewId;
  final Map<String, Object?> data;
  final DateTime createdAt;
  final bool read;
  String? get targetLocation {
    String text(String key) => data[key]?.toString() ?? '';
    String path(String value) => Uri.encodeComponent(value);
    final provider = text('provider').toLowerCase();
    final source = text('target_source').toLowerCase();
    final astroBox =
        provider == 'astrobox' ||
        const {'astrobox', 'astroboxrepo', 'astrobox-repo'}.contains(source);
    if (astroBox) {
      final pr =
          int.tryParse(text('pull_request_number')) ??
          int.tryParse(targetReviewId);
      if (pr != null && pr > 0) {
        return '/resources/creator/reviews/$pr';
      }
      if (targetResourceId.isNotEmpty) {
        return '/resources/creator/resources/${path(targetResourceId)}';
      }
    }
    return null;
  }

  UserMessage copyWith({bool? read}) => UserMessage(
    id: id,
    kind: kind,
    event: event,
    data: data,
    legacyTitle: legacyTitle,
    legacyBody: legacyBody,
    createdAt: createdAt,
    read: read ?? this.read,
    targetResourceId: targetResourceId,
    targetReviewId: targetReviewId,
  );

  factory UserMessage.fromJson(Map<String, Object?> json) {
    final data = switch (json['data']) {
      final Map value => value.cast<String, Object?>(),
      _ => const <String, Object?>{},
    };
    String value(String key) => data[key]?.toString() ?? '';
    final targetSource = value('target_source').toLowerCase();
    return UserMessage(
      id: json['id']?.toString() ?? '',
      kind: json['kind']?.toString() ?? '',
      event: json['event']?.toString() ?? '',
      data: data,
      legacyTitle: json['title']?.toString() ?? value('title'),
      legacyBody: json['body']?.toString() ?? value('body'),
      createdAt:
          DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now(),
      read: json['read_at']?.toString().isNotEmpty == true,
      targetResourceId: value('resource_id').isNotEmpty
          ? value('resource_id')
          : targetSource == 'resource' || targetSource == 'oronbox'
          ? value('target_id')
          : json['target_resource_id']?.toString() ?? '',
      targetReviewId: value('review_case_id').isNotEmpty
          ? value('review_case_id')
          : value('review_id').isNotEmpty
          ? value('review_id')
          : json['target_review_id']?.toString() ?? '',
    );
  }
}
