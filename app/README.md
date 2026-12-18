# app

Flutter desktop app — **IPV de tienda**: conteos rápidos de inventario para
dependientes de tienda (productos, precios, costos, entradas, ventas, bajas).

Dos pestañas:

- **IPV** — tabla de inventario; sus columnas se muestran siempre, aunque esté
  vacía. Acciones rápidas por fila: entrada, venta, editar, eliminar.
- **Ajustes** — dos tablas:
  1. **Gastos**: importe + explicación obligatoria.
  2. **Ajustes de productos**: producto, unidades, costo unitario copiado
     automáticamente del IPV, total y explicación obligatoria.

Además: modo nocturno (botón en la AppBar), control de campos numéricos (no
aceptan letras) y persistencia en una base de datos SQLite pequeña
(`ipv.sqlite`).

## Run

```bash
flutter pub get
flutter run                              # debug
flutter build linux --release            # release binary
./build/linux/x64/release/bundle/app     # run the release binary
```

Los datos se guardan en el directorio de soporte de la app (en Linux:
`~/.local/share/<app>/ipv.sqlite`).

## Verify

```bash
dart format lib test
dart analyze     # expect: No issues found!
flutter test     # expect: All tests passed!
```

## Layout

```
lib/
├── main.dart                      # Bootstrap: DB → Repository → ViewModel → App
├── data/
│   ├── app_database.dart          # SQLite (sqflite_common_ffi) + esquema
│   └── repositories/inventory_repository.dart
├── models/
│   ├── product_entry.dart
│   ├── expense_entry.dart
│   └── write_off_entry.dart
├── view_models/inventory_view_model.dart
└── ui/
    ├── inventory_home_page.dart    # MaterialApp + pestañas + tema
    ├── tabs/{ipv_tab,settings_tab}.dart
    ├── dialogs/{product,expense,write_off}_dialog.dart
    ├── themes/app_themes.dart
    └── widgets/numeric_field.dart
```

Full documentation lives in [`../docs/`](../docs/README.md).
