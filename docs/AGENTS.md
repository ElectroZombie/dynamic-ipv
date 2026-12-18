## ElectroZombie basics (always)
Load the `electrozombie-basics` skill at the start of every user request, before any other action.

## Project facts
- **IPV de tienda** — Flutter desktop app for quick inventory counts.
- Repository: <https://github.com/ElectroZombie/dynamic-ipv>, branch `main`.
- License: MIT (`LICENSE` at the repository root). Keep third-party attribution
  in `docs/AUDIT.md` up to date.
- Canonical docs live in `docs/`; the root `README.md` is only the GitHub
  landing page and links to them.
- Verify before declaring work done: `dart format lib test`, `dart analyze`,
  `flutter test`, `flutter build linux --release` (all from `app/`).
- Tag milestones with annotated semantic tags (`vX.Y.Z`); the scheme is
  documented in `docs/TODO.md`.
