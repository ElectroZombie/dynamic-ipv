# End User Guide — IPV de tienda

## Install / Run

```bash
cd app
flutter pub get
flutter run            # development
flutter build linux --release   # binary at build/linux/x64/release/bundle/app
```

## Usage

The app opens with two tabs.

### Tab 1 — IPV

A table of your inventory. The columns are always visible, even with no
products yet:

| Column | Meaning |
|---|---|
| Producto | Name of the item |
| Precio | Selling price per unit |
| Costo | Cost per unit |
| Entradas | Units that entered the inventory |
| Ventas | Units sold |
| Bajas | Units lost, broken or returned |
| Existencia | Entries − Sales − Losses |

- **Añadir producto** opens a form for Nombre, Precio unitario, Costo unitario,
  Entradas, Ventas and Bajas. Press **Guardar** to add the row.
- Each row has quick buttons:
  - ➕ **Registrar entrada** — adds 1 to Entradas.
  - ➖ **Registrar venta** — adds 1 to Ventas.
  - ⚠ **Registrar baja** — adds 1 to Bajas.
  - ✏️ **Editar** — reopens the form with the current values.
  - 🗑️ **Eliminar** — deletes the row.
- A negative Existencia is shown in red.

### Tab 2 — Ajustes

Two sections plus a short guide:

- **Dinero** — choose the currency (EUR, USD, MXN, CUP). It is applied to every
  price and cost in the IPV table.
- **Productos** — set the default price and default cost. These values are
  pre-filled in the "Añadir producto" form and can still be changed per product.
  Press **Guardar valores por defecto** to apply them.
- **Cómo funciona el IPV** — reminder: Existencia = Entradas − Ventas − Bajas.

## FAQ

**Why is the table empty?** No products have been registered yet. Use
**Añadir producto**.

**Do the values persist when I close the app?** No. Data is kept in memory for
the current session only.

**Can I change the currency later?** Yes, in Ajustes → Dinero. Already recorded
prices are re-formatted with the new symbol.

## Troubleshooting

- If the app does not start, run it from the `app/` directory and make sure a
  display is available (`echo $DISPLAY`).
- The window may open behind other windows; use the taskbar to bring it forward.
