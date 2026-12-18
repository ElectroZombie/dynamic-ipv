# Developer Entry Point — IPV de tienda

Flutter desktop app for quick inventory counts (productos, precios, costos,
entradas, ventas, bajas) aimed at shop dependents.

Two tabs: **IPV** (inventory table, columns always visible even when empty) and
**Ajustes** (two tables: Gastos and Ajustes de productos). Data persists in a
small embedded SQLite database. Light and dark themes.

## Project layout

```
IPV/
├── app/                # Flutter project
│   ├── lib/
│   │   ├── main.dart
│   │   ├── data/
│   │   │   ├── app_database.dart
│   │   │   └── repositories/inventory_repository.dart
│   │   ├── models/
│   │   │   ├── product_entry.dart
│   │   │   ├── expense_entry.dart
│   │   │   └── write_off_entry.dart
│   │   ├── view_models/inventory_view_model.dart
│   │   └── ui/
│   │       ├── inventory_home_page.dart
│   │       ├── tabs/{ipv_tab,settings_tab}.dart
│   │       ├── dialogs/{product,expense,write_off}_dialog.dart
│   │       ├── themes/app_themes.dart
│   │       └── widgets/numeric_field.dart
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

Clone from the remote:

```bash
git clone https://github.com/ElectroZombie/dynamic-ipv.git
```

The database is created automatically at
`~/.local/share/<app>/ipv.sqlite`.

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
| [DB_DESIGN.md](DB_DESIGN.md) | SQLite schema |
| [STYLES.md](STYLES.md) | Visual style rules (light + dark) |
| [AGENTS.md](AGENTS.md) | Agent instructions |

## Repository

- Remote: <https://github.com/ElectroZombie/dynamic-ipv>
- Rama principal: `main`
- Hitos: tags anotados semánticos (`vX.Y.Z`)

| Tag | Hito |
|---|---|
| `v0.1.0` | Tabla IPV siempre visible + pestañas IPV/Ajustes |
| `v0.2.0` | Persistencia SQLite, modo nocturno y Ajustes en dos tablas |
| `v0.3.0` | Documentación completa, licencia MIT y publicación en GitHub |

## License

El proyecto se distribuye bajo **MIT License** (ver [`LICENSE`](../LICENSE) del
repo). Los binarios redistribuidos deben incluir los avisos de las dependencias
de terceros: Flutter SDK (Apache-2.0), `cupertino_icons`, `sqlite3` y
`sqflite_common_ffi` (MIT), `path`, `path_provider` y `flutter_lints`
(BSD-3-Clause). Detalle en [AUDIT.md](AUDIT.md).
