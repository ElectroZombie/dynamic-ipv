# Contributing

## Workflow
1. Load the `electrozombie-basics` skill (and `ponytail`) before any change.
2. Break the work into the smallest verifiable steps; commit each step.
3. Keep the project map fresh: `/home/blame/.local/bin/graphify . --code-only`.
4. Commit using the user's global git identity (`blame <blame@local>`).

## Architecture rules
- MVVM + Repository: `models/` (immutable data), `data/` (SQLite + repository),
  `view_models/` (ChangeNotifier state and commands), `ui/` (widgets only).
- The UI never talks to the database: it calls ViewModel commands. The ViewModel
  never writes SQL: it calls the repository.
- Any `TextEditingController` must be owned and disposed by a `StatefulWidget`
  that lives exactly as long as the field. Never dispose controllers right
  after `showDialog` returns — the dialog may still be animating out (this
  caused a real crash).
- Use `ListenableBuilder` on the ViewModel to rebuild; do not duplicate state
  in `setState`.
- Numeric inputs must go through `NumericField` (`ui/widgets/numeric_field.dart`):
  it filters the keyboard and validates the value. Do not use a bare
  `TextField` for numbers.
- SQL: always use `whereArgs` with `?` placeholders. Never concatenate strings.

## Testing rules
- Each test needs its own database: use `AppDatabase.openForTest()` (unique
  temporary file + `databaseFactoryFfiNoIsolate`). `inMemoryDatabasePath` is
  cached by the sqflite factory and is **shared between tests**, which produces
  false failures.
- `databaseFactoryFfiNoIsolate` (SQLite in the calling isolate) is required
  inside `testWidgets`; the isolate-based factory hangs the test.

## Verification gate
Run before declaring work done:

```bash
cd app
dart format lib test
dart analyze     # must print: No issues found!
flutter test     # must print: All tests passed!
flutter build linux --release
```

## Conventions
- Spanish UI strings, English code identifiers.
- `const` constructors/values wherever possible.
- Keep dependencies minimal: no package unless it is actually used.
- Update `docs/` after each logical step; each fact has exactly one owner doc.
