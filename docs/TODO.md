# Roadmap / To-Do

### Accomplished
- [x] Initialized git repository
- [x] Created `docs/AGENTS.md` with ElectroZombie bootstrap block
- [x] Ran `flutter create app`
- [x] MVVM + Repository architecture (`models/`, `view_models/`, `data/`, `ui/`)
- [x] IPV tab renders a `DataTable` whose columns are visible even with no rows
- [x] Removed the old demo counter text
- [x] Functional product form (nombre, precio, costo, entradas, ventas, bajas)
- [x] Per-row quick actions: entrada, venta, editar, eliminar
- [x] `Existencia` computed as Entradas − Ventas − Bajas (negative in error color)
- [x] **Numeric field control**: `NumericField` rejects letters/symbols, allows
      only one comma/dot separator, limits length and validates the value
- [x] **Dark mode**: light/dark Material 3 themes + toggle in the AppBar
- [x] **SQLite persistence**: `ipv.sqlite` via `sqflite_common_ffi`
- [x] **Ajustes redesigned as two tables**:
      - Gastos → importe + explicación obligatoria + fecha + total
      - Ajustes de productos → producto, unidades, costo unitario copiado
        automáticamente del IPV, total, explicación obligatoria, fecha
- [x] Write-offs reduce the product's `losses` (Existencia baja); deleting the
      write-off gives the units back
- [x] `dart analyze` clean, full test suite passing
- [x] `flutter build linux --release` succeeds

### Planned
- [ ] Visual review by the user (manual)
- [ ] Selector de moneda visible en la UI (la capa ya lo soporta:
      `InventoryViewModel.setCurrency`)
- [ ] Export the inventory to CSV
- [ ] Search/filter rows and sort columns
- [ ] Undo/redo for quick counts
- [ ] Margin de ganancia por producto
- [ ] Alertas de stock mínimo
- [ ] Multi-almacén / multi-tienda
- [ ] `docs/API.md` once a programmatic API exists
- [ ] CI workflow (analyze + test)

### Uncompleted
- Visual confirmation of the running app is intentionally left to the user.
