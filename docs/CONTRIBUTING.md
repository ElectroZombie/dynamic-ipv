# Contributing

Follow these conventions for future work on `app/`.

## Workflow
1. Summon the `electrozombie-basics` skill before starting.
2. Break changes into smallest logical steps; commit each step.
3. Keep `graphify-out/graph.json` up to date (`/graphify --update`).
4. Commit with user's global identity (`git config user.name/email`).

## Conventions
- Use `const` where possible.
- Follow existing style in `lib/main.dart`.
- Add doc comments for public APIs.

## Review
- Run `flutter analyze` and lint checks.
- Ensure tests exist for non-trivial logic.
