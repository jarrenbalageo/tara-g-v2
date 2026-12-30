import 'dart:convert';

import 'package:tarag/core/storage/app_database.dart';
import 'package:tarag/features/community_sites/domain/entities/community_submission.dart';

class CommunitySiteLocalDataSource {
  CommunitySiteLocalDataSource(this._db);

  static const _draftKey = 'community_site:draft';
  final AppDatabase _db;

  Future<SubmissionDraft?> readDraft() async {
    final row = await (_db.select(
      _db.cacheEntries,
    )..where((t) => t.cacheKey.equals(_draftKey))).getSingleOrNull();
    if (row == null) return null;
    final decoded = jsonDecode(row.payload);
    if (decoded is! Map) return null;
    return SubmissionDraft.fromJson(Map<String, dynamic>.from(decoded));
  }

  Future<void> saveDraft(SubmissionDraft draft) async {
    await _db
        .into(_db.cacheEntries)
        .insertOnConflictUpdate(
          CacheEntriesCompanion.insert(
            cacheKey: _draftKey,
            payload: jsonEncode(draft.toJson()),
            fetchedAt: DateTime.now().toUtc().toIso8601String(),
          ),
        );
  }

  Future<void> clearDraft() async {
    await (_db.delete(
      _db.cacheEntries,
    )..where((t) => t.cacheKey.equals(_draftKey))).go();
  }
}
