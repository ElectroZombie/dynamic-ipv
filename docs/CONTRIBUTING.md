# Contributing

## Workflow
1. Load the `electrozombie-basics` skill (and `ponytail`) before any change.
2. Break the work into the smallest verifiable steps; commit each step.
3. Keep the project map fresh: `/home/blame/.local/bin/graphify . --code-only`.
4. Commit using the user's global git identity (`blame <blame@local>`).

## Architecture rules
- MVVM: `models/` (immutable data), `view_models/` (ChangeNotifier state and
  commands), `ui/` (widgets only). The UI never mutates state directly; it
  calls ViewModel commands.
- Any `TextEditingController` must be owned and disposed by a `StatefulWidget`
  that lives exactly as long as the field. Never dispose controllers right
  after `showDialog` returns — the dialog may still be animating out (this
  caused a real crash).
- Use `ListenableBuilder` on the ViewModel to rebuild; do not duplicate state
  in `setState`.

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
