# Developer Entry Point — IPV de tienda

Flutter desktop app for quick inventory counts (productos, precios, costos,
entradas, ventas, bajas) aimed at shop dependents.

## Project layout

```
IPV/
├── app/                # Flutter project
│   ├── lib/
│   │   ├── main.dart
│   │   ├── models/product_entry.dart
│   │   ├── view_models/inventory_view_model.dart
│   │   └── ui/inventory_home_page.dart
│   └── test/widget_test.dart
├── docs/               # Canonical documentation (this folder)
└── graphify-out/       # Project map (graph.json)
```

## Setup

```bash
cd app
flutter pub get
```

## Build & Run

```bash
flutter run                              # debug
flutter build linux --release            # release binary
./build/linux/x64/release/bundle/app     # run the release binary
```

## Verify

```bash
dart analyze     # expect: No issues found!
flutter test     # expect: All tests passed!
```

## Docs

| Doc | Purpose |
|---|---|
| [GUIDELINES.md](GUIDELINES.md) | End-user guide (install, usage, FAQ) |
| [ARCHITECTURE.md](ARCHITECTURE.md) | Layers, components, data flow |
| [TODO.md](TODO.md) | Roadmap and status |
| [MISSING_ELEMENTS.md](MISSING_ELEMENTS.md) | Known gaps by priority |
| [AUDIT.md](AUDIT.md) | Security/dependency audit |
| [CONTRIBUTING.md](CONTRIBUTING.md) | Workflow and conventions |
| [DB_DESIGN.md](DB_DESIGN.md) | Data model (in-memory for now) |
| [STYLES.md](STYLES.md) | Visual style rules |
| [AGENTS.md](AGENTS.md) | Agent instructions |

## License

Internal project. Flutter SDK is Apache-2.0; `cupertino_icons` is MIT.
Attribution requirements apply to redistributed binaries — see `docs/AUDIT.md`.
