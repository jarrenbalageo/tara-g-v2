import 'package:tarag/core/offline/outbox_store.dart';

class OutboxProcessor {
  OutboxProcessor({required this.store, required this.send});

  final OutboxStore store;
  final Future<void> Function(OutboxEntry mutation) send;

  Future<void> processPending() async {
    final pending = await store.pending();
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
