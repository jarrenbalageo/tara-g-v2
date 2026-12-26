# Onboarding Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Ship skippable onboarding that stores one local Drift draft, restores the unfinished step after relaunch, and hands off to a placeholder auth page.

**Architecture:** Feature-first Clean Architecture under `mobile/lib/features/onboarding/`. `OnboardingCubit` owns step and selections. The repository writes one Drift row. UI never touches SQLite or HTTP. Laravel preference APIs, auth forms, consent, and Rive stay out of this slice.

**Tech Stack:** Flutter 3.50.3, Dart 3.14.3, flutter_bloc Cubit, GetIt, Drift, existing localization.

## Global Constraints

- Spec: `docs/superpowers/specs/2026-12-26-onboarding-design.md`
- No Rive, `rive_native`, register/login forms, consent, tokens, preference sync API, profile editing, or analytics SDK
- Skip never fills empty fields with default preferences
- No location or notification permission dialogs
- Launch copy is plain English from `mobile/lib/l10n/app_en.arb`
- UI and Cubits never call HTTP or SQLite directly
- Access tokens never go in Drift
- Every HTTP call uses try/catch; this slice makes no HTTP calls
- Do not commit unless the user asks
- Do not add Co-authored-by or trailing author lines
- Home region values: `NCR`, `CAR`, `Region I`, `Region II`, `Region III`, `Region IV-A`, `MIMAROPA`, `Region V`, `Region VI`, `NIR`, `Region VII`, `Region VIII`, `Region IX`, `Region X`, `Region XI`, `Region XII`, `Region XIII`, `BARMM`
- Categories: `peak`, `trail`, `camp`, `viewpoint`, `waterfall`, `landmark`
- Difficulties: `minor`, `major`, `technical`

## File map

Create:

- `mobile/lib/features/onboarding/domain/entities/onboarding_draft.dart`
- `mobile/lib/features/onboarding/domain/repositories/onboarding_repository.dart`
- `mobile/lib/features/onboarding/domain/usecases/load_onboarding_draft.dart`
- `mobile/lib/features/onboarding/domain/usecases/save_onboarding_draft.dart`
- `mobile/lib/features/onboarding/data/models/onboarding_draft_model.dart`
- `mobile/lib/features/onboarding/data/datasources/onboarding_local_data_source.dart`
- `mobile/lib/features/onboarding/data/repositories/onboarding_repository_impl.dart`
- `mobile/lib/features/onboarding/presentation/cubit/onboarding_cubit.dart`
- `mobile/lib/features/onboarding/presentation/cubit/onboarding_state.dart`
- `mobile/lib/features/onboarding/presentation/pages/onboarding_page.dart`
- `mobile/lib/features/onboarding/presentation/pages/placeholder_auth_page.dart`
- `mobile/test/features/onboarding/onboarding_repository_test.dart`
- `mobile/test/features/onboarding/onboarding_cubit_test.dart`
- `mobile/test/features/onboarding/onboarding_page_test.dart`

Modify:

- `database/local/schema.sql`
- `mobile/lib/core/storage/app_database.dart`
- `mobile/lib/core/storage/app_database.g.dart` via build_runner
- `mobile/test/core/app_database_test.dart`
- `mobile/lib/core/di/injection.dart`
- `mobile/test/core/injection_test.dart`
- `mobile/lib/core/router/app_router.dart`
- `mobile/lib/main.dart`
- `mobile/lib/l10n/app_en.arb`
- `mobile/test/widget_test.dart`
- `mobile/test/l10n/app_localizations_test.dart`

---

### Task 1: Drift onboarding draft table

**Files:**
- Modify: `database/local/schema.sql`
- Modify: `mobile/lib/core/storage/app_database.dart`
- Modify: `mobile/test/core/app_database_test.dart`
- Generate: `mobile/lib/core/storage/app_database.g.dart`

**Interfaces:**
- Consumes: existing `AppDatabase`
- Produces: table `onboarding_drafts` with columns `id`, `current_step`, `categories`, `difficulties`, `home_region`, `completed_locally`, `updated_at`; `schemaVersion` 2

- [ ] **Step 1: Write the failing test**

In `mobile/test/core/app_database_test.dart`, add `'onboarding_drafts'` to `containsAll`.

- [ ] **Step 2: Run test to verify it fails**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/mobile
flutter test test/core/app_database_test.dart
```

Expected: FAIL, `onboarding_drafts` missing.

- [ ] **Step 3: Write minimal implementation**

Append to `database/local/schema.sql`:

```sql
CREATE TABLE IF NOT EXISTS onboarding_drafts (
    id TEXT PRIMARY KEY,
    current_step INTEGER NOT NULL,
    categories TEXT NOT NULL,
    difficulties TEXT NOT NULL,
    home_region TEXT,
    completed_locally INTEGER NOT NULL DEFAULT 0,
    updated_at TEXT NOT NULL
);
```

Add to `mobile/lib/core/storage/app_database.dart`:

```dart
class OnboardingDrafts extends Table {
  TextColumn get id => text()();
  IntColumn get currentStep => integer()();
  TextColumn get categories => text()();
  TextColumn get difficulties => text()();
  TextColumn get homeRegion => text().nullable()();
  IntColumn get completedLocally => integer().withDefault(const Constant(0))();
  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {id};
}
```

Register `OnboardingDrafts` in `@DriftDatabase(tables: [...])`. Set `schemaVersion` to `2`. Add:

```dart
@override
MigrationStrategy get migration => MigrationStrategy(
  onCreate: (m) => m.createAll(),
  onUpgrade: (m, from, to) async {
    if (from < 2) {
      await m.createTable(onboardingDrafts);
    }
  },
);
```

- [ ] **Step 4: Generate Drift code and pass the test**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/mobile
dart run build_runner build --delete-conflicting-outputs
flutter test test/core/app_database_test.dart
```

Expected: PASS

- [ ] **Step 5: Commit**

Skip unless the user asks.

---

### Task 2: Domain draft, repository contract, use cases

**Files:**
- Create: `mobile/lib/features/onboarding/domain/entities/onboarding_draft.dart`
- Create: `mobile/lib/features/onboarding/domain/repositories/onboarding_repository.dart`
- Create: `mobile/lib/features/onboarding/domain/usecases/load_onboarding_draft.dart`
- Create: `mobile/lib/features/onboarding/domain/usecases/save_onboarding_draft.dart`
- Test: `mobile/test/features/onboarding/onboarding_repository_test.dart` (created in Task 3; this task only adds domain types)

**Interfaces:**
- Consumes: none
- Produces:
  - `OnboardingDraft({required int currentStep, required List<String> categories, required List<String> difficulties, String? homeRegion, required bool completedLocally})`
  - `OnboardingDraft.initial()` with step 1, empty lists, null region, `completedLocally: false`
  - `OnboardingDraft.normalized()` clamps invalid step to 1
  - `abstract class OnboardingRepository { Future<OnboardingDraft> load(); Future<void> save(OnboardingDraft draft); }`
  - `LoadOnboardingDraft(repository).call()`
  - `SaveOnboardingDraft(repository).call(draft)`

- [ ] **Step 1: Write the entity and contracts**

`onboarding_draft.dart`:

```dart
class OnboardingDraft {
  const OnboardingDraft({
    required this.currentStep,
    required this.categories,
    required this.difficulties,
    required this.completedLocally,
    this.homeRegion,
  });

  factory OnboardingDraft.initial() => const OnboardingDraft(
    currentStep: 1,
    categories: [],
    difficulties: [],
    completedLocally: false,
  );

  final int currentStep;
  final List<String> categories;
  final List<String> difficulties;
  final String? homeRegion;
  final bool completedLocally;

  OnboardingDraft copyWith({
    int? currentStep,
    List<String>? categories,
    List<String>? difficulties,
    String? homeRegion,
    bool clearHomeRegion = false,
    bool? completedLocally,
  }) {
    return OnboardingDraft(
      currentStep: currentStep ?? this.currentStep,
      categories: categories ?? this.categories,
      difficulties: difficulties ?? this.difficulties,
      homeRegion: clearHomeRegion ? null : (homeRegion ?? this.homeRegion),
      completedLocally: completedLocally ?? this.completedLocally,
    );
  }

  OnboardingDraft normalized() {
    final step = currentStep < 1 || currentStep > 4 ? 1 : currentStep;
    return copyWith(currentStep: step);
  }
}
```

`onboarding_repository.dart`:

```dart
import 'package:tarag/features/onboarding/domain/entities/onboarding_draft.dart';

abstract class OnboardingRepository {
  Future<OnboardingDraft> load();
  Future<void> save(OnboardingDraft draft);
}
```

`load_onboarding_draft.dart`:

```dart
import 'package:tarag/features/onboarding/domain/entities/onboarding_draft.dart';
import 'package:tarag/features/onboarding/domain/repositories/onboarding_repository.dart';

class LoadOnboardingDraft {
  LoadOnboardingDraft(this._repository);
  final OnboardingRepository _repository;
  Future<OnboardingDraft> call() => _repository.load();
}
```

`save_onboarding_draft.dart`:

```dart
import 'package:tarag/features/onboarding/domain/entities/onboarding_draft.dart';
import 'package:tarag/features/onboarding/domain/repositories/onboarding_repository.dart';

class SaveOnboardingDraft {
  SaveOnboardingDraft(this._repository);
  final OnboardingRepository _repository;
  Future<void> call(OnboardingDraft draft) => _repository.save(draft);
}
```

- [ ] **Step 2: Analyze**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/mobile
flutter analyze lib/features/onboarding/domain
```

Expected: no issues.

- [ ] **Step 3: Commit**

Skip unless the user asks.

---

### Task 3: Local data source and repository

**Files:**
- Create: `mobile/lib/features/onboarding/data/models/onboarding_draft_model.dart`
- Create: `mobile/lib/features/onboarding/data/datasources/onboarding_local_data_source.dart`
- Create: `mobile/lib/features/onboarding/data/repositories/onboarding_repository_impl.dart`
- Test: `mobile/test/features/onboarding/onboarding_repository_test.dart`

**Interfaces:**
- Consumes: `AppDatabase`, `OnboardingDraft`, `OnboardingRepository`
- Produces: `OnboardingRepositoryImpl` that loads `OnboardingDraft.initial()` when no row exists, persists JSON lists, maps Drift errors to `Failure(code: 'server_error', message: ...)`

- [ ] **Step 1: Write the failing test**

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:tarag/core/storage/app_database.dart';
import 'package:tarag/features/onboarding/data/datasources/onboarding_local_data_source.dart';
import 'package:tarag/features/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'package:tarag/features/onboarding/domain/entities/onboarding_draft.dart';

void main() {
  late AppDatabase db;
  late OnboardingRepositoryImpl repo;

  setUp(() {
    db = AppDatabase.memory();
    repo = OnboardingRepositoryImpl(OnboardingLocalDataSource(db));
  });

  tearDown(() => db.close());

  test('missing draft loads initial step 1', () async {
    final draft = await repo.load();
    expect(draft.currentStep, 1);
    expect(draft.categories, isEmpty);
    expect(draft.completedLocally, isFalse);
  });

  test('save then load restores selections and step', () async {
    await repo.save(
      const OnboardingDraft(
        currentStep: 3,
        categories: ['peak'],
        difficulties: ['major'],
        homeRegion: 'CAR',
        completedLocally: false,
      ),
    );
    final draft = await repo.load();
    expect(draft.currentStep, 3);
    expect(draft.categories, ['peak']);
    expect(draft.difficulties, ['major']);
    expect(draft.homeRegion, 'CAR');
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/mobile
flutter test test/features/onboarding/onboarding_repository_test.dart
```

Expected: FAIL, libraries missing.

- [ ] **Step 3: Write minimal implementation**

`onboarding_draft_model.dart` maps Drift row <-> entity with `jsonEncode`/`jsonDecode` for lists.

`onboarding_local_data_source.dart`:

```dart
class OnboardingLocalDataSource {
  OnboardingLocalDataSource(this._db);
  final AppDatabase _db;
  static const rowId = 'local';

  Future<OnboardingDraftData?> read() {
    return (_db.select(_db.onboardingDrafts)
          ..where((t) => t.id.equals(rowId)))
        .getSingleOrNull();
  }

  Future<void> upsert(OnboardingDraftsCompanion row) {
    return _db.into(_db.onboardingDrafts).insertOnConflictUpdate(row);
  }
}
```

`onboarding_repository_impl.dart` wraps reads/writes in try/catch and throws `Failure(code: 'server_error', message: 'Could not load onboarding draft')` or save equivalent. `load()` returns `initial().normalized()` when empty.

- [ ] **Step 4: Run test to verify it passes**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/mobile
flutter test test/features/onboarding/onboarding_repository_test.dart
```

Expected: PASS

- [ ] **Step 5: Commit**

Skip unless the user asks.

---

### Task 4: Onboarding Cubit

**Files:**
- Create: `mobile/lib/features/onboarding/presentation/cubit/onboarding_state.dart`
- Create: `mobile/lib/features/onboarding/presentation/cubit/onboarding_cubit.dart`
- Test: `mobile/test/features/onboarding/onboarding_cubit_test.dart`

**Interfaces:**
- Consumes: `LoadOnboardingDraft`, `SaveOnboardingDraft`
- Produces:
  - `OnboardingState({required OnboardingDraft draft, required bool loading, Failure? failure, required bool handedOff})`
  - `OnboardingCubit.restore()`, `next()`, `back()`, `skip()`, `toggleCategory(String)`, `toggleDifficulty(String)`, `setHomeRegion(String?)`, `skipRegion()`
  - `next()` on step 4 saves `completedLocally: true` and sets `handedOff: true`
  - `skip()` saves current selections unchanged, sets `completedLocally: true`, `handedOff: true`
  - save failure keeps the current step and sets `failure`

- [ ] **Step 1: Write the failing test**

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:tarag/core/storage/app_database.dart';
import 'package:tarag/features/onboarding/data/datasources/onboarding_local_data_source.dart';
import 'package:tarag/features/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'package:tarag/features/onboarding/domain/usecases/load_onboarding_draft.dart';
import 'package:tarag/features/onboarding/domain/usecases/save_onboarding_draft.dart';
import 'package:tarag/features/onboarding/presentation/cubit/onboarding_cubit.dart';

void main() {
  late AppDatabase db;
  late OnboardingCubit cubit;
  late OnboardingRepositoryImpl repo;

  setUp(() {
    db = AppDatabase.memory();
    repo = OnboardingRepositoryImpl(OnboardingLocalDataSource(db));
    cubit = OnboardingCubit(
      loadDraft: LoadOnboardingDraft(repo),
      saveDraft: SaveOnboardingDraft(repo),
    );
  });

  tearDown(() async {
    await cubit.close();
    await db.close();
  });

  test('restore starts at step 1', () async {
    await cubit.restore();
    expect(cubit.state.draft.currentStep, 1);
  });

  test('next advances and persists the step', () async {
    await cubit.restore();
    await cubit.next();
    expect(cubit.state.draft.currentStep, 2);
    expect((await repo.load()).currentStep, 2);
  });

  test('skip completes without inventing preferences', () async {
    await cubit.restore();
    await cubit.skip();
    final draft = await repo.load();
    expect(draft.completedLocally, isTrue);
    expect(draft.categories, isEmpty);
    expect(draft.difficulties, isEmpty);
    expect(draft.homeRegion, isNull);
    expect(cubit.state.handedOff, isTrue);
  });

  test('restore returns unfinished step', () async {
    await cubit.restore();
    await cubit.next();
    await cubit.close();
    cubit = OnboardingCubit(
      loadDraft: LoadOnboardingDraft(repo),
      saveDraft: SaveOnboardingDraft(repo),
    );
    await cubit.restore();
    expect(cubit.state.draft.currentStep, 2);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/mobile
flutter test test/features/onboarding/onboarding_cubit_test.dart
```

Expected: FAIL, Cubit missing.

- [ ] **Step 3: Write minimal implementation**

`OnboardingCubit` starts with `OnboardingDraft.initial()`. `restore()` loads and emits. `next()` increments step until 4; on step 4 marks complete. `back()` decrements to min 1. Each mutating method saves through `SaveOnboardingDraft`. Catch `Failure` and emit it without changing step.

- [ ] **Step 4: Run test to verify it passes**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/mobile
flutter test test/features/onboarding/onboarding_cubit_test.dart
```

Expected: PASS

- [ ] **Step 5: Commit**

Skip unless the user asks.

---

### Task 5: Screens, localization, router, DI

**Files:**
- Modify: `mobile/lib/l10n/app_en.arb`
- Create: `mobile/lib/features/onboarding/presentation/pages/onboarding_page.dart`
- Create: `mobile/lib/features/onboarding/presentation/pages/placeholder_auth_page.dart`
- Modify: `mobile/lib/core/di/injection.dart`
- Modify: `mobile/test/core/injection_test.dart`
- Modify: `mobile/lib/core/router/app_router.dart`
- Modify: `mobile/lib/main.dart`
- Modify: `mobile/test/widget_test.dart`
- Modify: `mobile/test/l10n/app_localizations_test.dart`
- Test: `mobile/test/features/onboarding/onboarding_page_test.dart`

**Interfaces:**
- Consumes: `OnboardingCubit`, `LoadOnboardingDraft`
- Produces: routes `/` onboarding or placeholder auth, `/auth` placeholder auth; launch shows Discover when draft unfinished

- [ ] **Step 1: Write the failing widget tests**

Update `mobile/test/widget_test.dart` and `mobile/test/l10n/app_localizations_test.dart` to pump `TaragApp` after `configureDependencies(database: AppDatabase.memory())` and expect `Discover`, not `Foundation ready`.

`onboarding_page_test.dart`:

```dart
testWidgets('skip opens placeholder auth and asks no permission', (tester) async {
  await configureDependencies(database: AppDatabase.memory());
  await tester.pumpWidget(const TaragApp());
  await tester.pumpAndSettle();
  expect(find.text('Discover'), findsOneWidget);
  await tester.tap(find.text('Skip'));
  await tester.pumpAndSettle();
  expect(find.text('Register'), findsOneWidget);
  expect(find.text('Sign in'), findsOneWidget);
});
```

Also assert Continue moves to category labels such as `peak`.

- [ ] **Step 2: Run tests to verify they fail**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/mobile
flutter test test/widget_test.dart test/features/onboarding/onboarding_page_test.dart
```

Expected: FAIL

- [ ] **Step 3: Write minimal implementation**

Add arb keys: `skip`, `continueLabel` (`Continue`), `back`, `discover`, `organize`, `conquer`, `compare`, `peak`, `trail`, `camp`, `viewpoint`, `waterfall`, `landmark`, `minor`, `major`, `technical`, `skipRegion`, `register`, `signIn`, plus the 18 home region labels.

`OnboardingPage` uses `BlocBuilder<OnboardingCubit, OnboardingState>`. Step 1 shows the four actions. Step 2 shows category and difficulty chips. Step 3 shows region choices and Skip region. Continue on step 3 sets `currentStep` to 4, `completedLocally` true, and `handedOff` true. The page listens for `handedOff` and navigates to `/auth`.

`PlaceholderAuthPage` shows Register and Sign in as text only.

Router: `initialRoute` `/`. `onGenerateRoute` for `/` loads draft: unfinished -> `OnboardingPage`, finished -> `PlaceholderAuthPage`. `/auth` -> placeholder. Provide Cubit with `BlocProvider`.

Register in GetIt: data source, repository, use cases, Cubit factory.

`main.dart` keeps SyncCoordinator start.

Run `flutter gen-l10n` if needed; project uses `generate: true`.

- [ ] **Step 4: Run tests to verify they pass**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/mobile
flutter test test/widget_test.dart test/l10n/app_localizations_test.dart test/features/onboarding/onboarding_page_test.dart test/core/injection_test.dart
```

Expected: PASS

- [ ] **Step 5: Commit**

Skip unless the user asks.

---

### Task 6: Onboarding acceptance smoke

**Files:**
- Test: existing Laravel and Flutter suites

**Interfaces:**
- Consumes: Tasks 1–5
- Produces: evidence that onboarding acceptance passed

- [ ] **Step 1: Analyze and run Flutter tests**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/mobile
flutter analyze
flutter test
```

Expected: no issues, all tests PASS

- [ ] **Step 2: Run Laravel tests**

```bash
cd /Users/shelbydarlabalageo/Projects/taraG/api
php artisan test
```

Expected: PASS

- [ ] **Step 3: Confirm out-of-scope items are absent**

Search `mobile/lib` for `rive`, `RiveNative`, register form fields, consent, and `/auth/register`. Expected: none of those ship in this slice.

- [ ] **Step 4: Confirm acceptance checklist**

- Skip reaches placeholder auth without fake preferences
- Relaunch restores the unfinished local step
- No platform permission dialog during onboarding
- Launch copy is plain English from the shared localization source
- Preference sync after authentication is not in this slice
- Rive is not in this slice

- [ ] **Step 5: Hot reload if a Flutter app is running**

If a Dart app is connected, hot reload or hot restart. If none is running, record that.

- [ ] **Step 6: Commit**

Skip unless the user asks.
