# Architecture

## Overview
A Flutter desktop app ("IPV de tienda") for quick inventory counts: products,
prices, costs, entries, sales and losses. Two tabs: **IPV** and **Ajustes**.

## Layers (MVVM)

```
lib/
├── main.dart                      # MaterialApp, theme, root widget
├── models/
│   └── product_entry.dart         # Immutable domain model + copyWith
├── view_models/
│   └── inventory_view_model.dart  # ChangeNotifier: state + commands
└── ui/
    └── inventory_home_page.dart   # Tabs, DataTable, dialog, settings
```

### Model — `ProductEntry`
Immutable value object: `name`, `price`, `cost`, `entries`, `sales`, `losses`.
Computed `stock => entries - sales - losses`. `copyWith` supports partial edits.

### ViewModel — `InventoryViewModel` (ChangeNotifier)
- State: `_products`, `_currencyCode`, `_defaultPrice`, `_defaultCost`.
- Commands: `addProduct`, `updateProduct`, `removeProduct`, `adjustProduct`
  (quick counts), `setCurrency`, `setProductDefaults`.
- Formatting: `formatMoney(value)` and `currencySymbol` honour the selected currency.
- No repository/service layer: the app is offline and in-memory by design
  (see `docs/DB_DESIGN.md`).

### View — `InventoryHomePage`
- `DefaultTabController` with 2 tabs; the whole body is rebuilt through a
  `ListenableBuilder` on the ViewModel.
- **IPV tab**: heading + `Añadir producto` button + horizontal-scrollable
  `DataTable` with columns Producto, Precio, Costo, Entradas, Ventas, Bajas,
  Existencia, Acciones. The table shows its header even when there are no rows.
- **Product dialog** (`_ProductDialog`, Stateful): owns and disposes its own
  `TextEditingController`s, so it cannot outlive them.
- **Settings tab** (`_SettingsTab`, Stateful): `Dinero` (currency dropdown) and
  `Productos` (default price/cost) cards, each with a short explanation, plus a
  "Cómo funciona el IPV" note.

## Data Flow
User action → ViewModel command → `notifyListeners()` → `ListenableBuilder`
rebuild → table/settings reflect the new state.

## Tech Stack
- Flutter SDK 3.47.9 stable / Dart 3.13.7
- Material 3, seed color `Colors.indigo`
- `cupertino_icons` (icons only), `flutter_lints` (dev)

## Hardware
Desktop-first (GTK 3). Runs on Linux via `flutter build linux --release`
(binary at `build/linux/x64/release/bundle/app`).
