import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarag/core/storage/app_database.dart';
import 'package:tarag/features/onboarding/data/datasources/onboarding_local_data_source.dart';
import 'package:tarag/features/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'package:tarag/features/onboarding/domain/entities/onboarding_draft.dart';

void main() {
  test('opens and creates contract tables', () async {
    final db = AppDatabase.memory();
    addTearDown(db.close);
    final names = await db.tableNames();
    expect(
      names,
      containsAll([
        'cache_entries',
        'cached_destinations',
        'cached_checkins',
        'cached_saved_destinations',
        'outbox_mutations',
        'queued_gps_evidence',
        'onboarding_drafts',
      ]),
    );
  });

  test('upgrades schemaVersion 1 installs and keeps cache rows', () async {
    final dir = await Directory.systemTemp.createTemp('tarag-schema-v1');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/tarag.sqlite');

    final v1 = AppDatabase(NativeDatabase(file));
    await v1.customStatement(
      "INSERT INTO cache_entries (cache_key, payload, fetched_at) "
      "VALUES ('sentinel', 'keep-me', '2026-01-01T00:00:00Z')",
    );
    await v1.customStatement('DROP TABLE onboarding_drafts');
    await v1.customStatement('PRAGMA user_version = 1');
    await v1.close();

    final upgraded = AppDatabase(NativeDatabase(file));
    addTearDown(upgraded.close);

    expect(await upgraded.tableNames(), contains('onboarding_drafts'));
    final cached = await upgraded
        .customSelect(
          "SELECT payload FROM cache_entries WHERE cache_key = 'sentinel'",
        )
        .get();
    expect(cached, hasLength(1));
    expect(cached.single.read<String>('payload'), 'keep-me');

    final repo = OnboardingRepositoryImpl(OnboardingLocalDataSource(upgraded));
    await repo.save(
      const OnboardingDraft(
        currentStep: 2,
        categories: ['peak'],
        difficulties: [],
        completedLocally: false,
      ),
    );
    final draft = await repo.load();
    expect(draft.currentStep, 2);
    expect(draft.categories, ['peak']);
  });
}
