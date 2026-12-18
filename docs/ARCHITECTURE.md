# Architecture

## Overview
A Flutter desktop app ("IPV de tienda") for quick inventory counts: products,
prices, costs, entries, sales and losses. Two tabs: **IPV** and **Ajustes**.

Repository: <https://github.com/ElectroZombie/dynamic-ipv> (branch `main`).
The structure below mirrors the project map in `graphify-out/graph.json`.

## Layers (MVVM + Repository)

```
lib/
├── main.dart                      # Bootstrap: DB → repository → view model
├── data/
│   ├── app_database.dart          # SQLite (sqflite_common_ffi) + schema
│   └── repositories/
│       └── inventory_repository.dart  # CRUD + settings
├── models/
│   ├── product_entry.dart         # Producto + Existencia calculada
│   ├── expense_entry.dart         # Gasto (importe + explicación)
│   └── write_off_entry.dart       # Baja justificada (unidades + motivo)
├── view_models/
│   └── inventory_view_model.dart  # ChangeNotifier: estado + comandos
└── ui/
    ├── inventory_home_page.dart   # Tabs, tema, carga/error
    ├── tabs/
    │   ├── ipv_tab.dart           # Tabla de inventario
    │   └── settings_tab.dart      # Tablas de gastos y ajustes
    ├── dialogs/
    │   ├── product_dialog.dart
    │   ├── expense_dialog.dart
    │   └── write_off_dialog.dart
    ├── themes/app_themes.dart     # Tema claro y oscuro (Material 3)
    └── widgets/numeric_field.dart # Campo numérico con filtrado + validación
```

### Model
- `ProductEntry`: `name`, `price`, `cost`, `entries`, `sales`, `losses`.
  `stock => entries - sales - losses`.
- `ExpenseEntry`: `description` (obligatoria), `amount`, `createdAt`.
- `WriteOffEntry`: `productId`, `productName`, `units`, `unitCost`, `reason`,
  `createdAt`. `total => units * unitCost`.

### Data — `AppDatabase` + `InventoryRepository`
- SQLite embebido vía `sqflite_common_ffi` (funciona en Linux/Windows/macOS).
- Fichero `ipv.sqlite` en el directorio de soporte de la aplicación.
- Tablas: `products`, `expenses`, `write_offs`, `settings` (clave/valor).
- `write_offs.product_id` referencia `products(id)` con `ON DELETE CASCADE`.
- El repositorio es la única fuente de verdad; el ViewModel no habla SQL.

### ViewModel — `InventoryViewModel` (ChangeNotifier)
- Carga asíncrona (`load()`) de productos, gastos, ajustes y ajustes de app.
- Comandos de escritura: `addProduct`, `updateProduct`, `deleteProduct`,
  `adjustProduct`, `addExpense`, `deleteExpense`, `addWriteOff`,
  `deleteWriteOff`, `setThemeMode`, `setCurrency`, `setProductDefaults`.
- Al registrar una baja justificada: se copia el **costo del producto del IPV**
  y se descuentan las unidades de `losses` (la Existencia baja). Al borrar la
  baja, las unidades se devuelven.
- `materialThemeMode` traduce el modo de tema a `ThemeMode` de Flutter.

### View
- `InventoryApp` → `MaterialApp` con `theme`/`darkTheme`/`themeMode` reaccionado
  a los cambios del ViewModel (modo nocturno con el botón de la AppBar).
- **IPV**: `DataTable` con Producto, Precio, Costo, Entradas, Ventas, Bajas,
  Existencia, Acciones. Encabezados siempre visibles aunque no haya filas.
  Acciones rápidas por fila: entrada (+1), venta (+1), editar, eliminar.
- **Ajustes**: dos tarjetas con tablas.
  1. **Gastos** → Importe, Explicación, Fecha. Total acumulado en la cabecera.
  2. **Ajustes de productos** → Producto, Unidades, Costo unitario (copiado
     del IPV), Total, Explicación, Fecha. Total acumulado en la cabecera.

### Campos numéricos
`NumericField` centraliza el control:
- `FilteringTextInputFormatter` con regex → solo dígitos y un separador
  (`,` o `.`); sin letras ni símbolos.
- `LengthLimitingTextInputFormatter` (9 caracteres enteros, 14 decimales).
- `validateNumeric` → mensajes en claro: vacío, no numérico, negativo, más de
  2 decimales, o entero cuando no se permite decimal.
- `parseNumeric` / `parseNumericInt` normalizan coma y punto.

## Tech Stack
- Flutter SDK 3.47.9 stable / Dart 3.13.7
- Material 3, color semilla `Colors.indigo`, temas claro y oscuro
- `sqflite_common_ffi` + `sqlite3_flutter_libs` + `path` + `path_provider`
- `cupertino_icons` (iconos), `flutter_lints` (dev)

## Hardware
Desktop-first (GTK 3). Binario: `build/linux/x64/release/bundle/app`.
