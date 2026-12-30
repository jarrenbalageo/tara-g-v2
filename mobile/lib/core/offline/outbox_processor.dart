import 'package:tarag/core/offline/outbox_store.dart';

class OutboxProcessor {
  OutboxProcessor({
    required this.store,
    required this.send,
    this.currentUserId,
  });

  final OutboxStore store;
  final Future<void> Function(OutboxEntry mutation) send;
  final Future<String?> Function()? currentUserId;

  Future<void> processPending() async {
    String? userId;
    if (currentUserId != null) {
      userId = await currentUserId!();
      if (userId == null || userId.isEmpty) return;
    }
    final pending = await store.pending(userId: userId);
    for (final mutation in pending) {
      try {
        await send(mutation);
        await store.markSynced(mutation.id);
      } catch (error) {
        await store.markError(mutation.id, error.toString());
      }
    }
  }
}
