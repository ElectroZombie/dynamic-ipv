# app

Flutter desktop app — **IPV de tienda**: quick inventory counts for shop
dependents (productos, precios, costos, entradas, ventas, bajas).

Two tabs: **IPV** (inventory table, always shows its columns even when empty)
and **Ajustes** (money + product defaults with a short explanation).

## Run

```bash
flutter pub get
flutter run                              # debug
flutter build linux --release            # release binary
./build/linux/x64/release/bundle/app     # run the release binary
```

## Verify

```bash
dart analyze     # expect: No issues found!
flutter test     # expect: All tests passed!
```

## Layout

```
lib/
├── main.dart                      # MaterialApp + theme
├── models/product_entry.dart      # Immutable model
├── view_models/inventory_view_model.dart
└── ui/inventory_home_page.dart    # Tabs, DataTable, dialog, settings
```

Full documentation lives in [`../docs/`](../docs/README.md).
