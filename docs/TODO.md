# Roadmap / To-Do

### Accomplished
- [x] Initialized git repository
- [x] Created `docs/AGENTS.md` with ElectroZombie bootstrap block
- [x] Ran `flutter create app`
- [x] Rebuilt the app as a two-tab IPV tool (MVVM: model / view model / views)
- [x] IPV tab renders a `DataTable` whose columns are visible even with no rows
- [x] Removed the old demo counter text ("You have pushed the button this many times")
- [x] `Añadir producto` opens a form (nombre, precio, costo, entradas, ventas, bajas)
- [x] Per-row quick actions: entrada, venta, baja, editar, eliminar
- [x] `Existencia` computed as Entradas − Ventas − Bajas (negative shown in error color)
- [x] `Ajustes` tab with `Dinero` (moneda) and `Productos` (valores por defecto) sections plus a short explanation of how the IPV works
- [x] Currency applies to every price/cost shown in the table
- [x] `dart analyze` clean, 4/4 tests passing
- [x] `flutter build linux --release` succeeds
- [x] Removed the unused `provider` dependency (ViewModel + `ListenableBuilder` is enough)

### Planned
- [ ] Visual review by the user (manual)
- [ ] Persist data between sessions (local storage / SQLite)
- [ ] Export the inventory to CSV
- [ ] Search/filter rows and sort columns
- [ ] Undo/redo for quick counts
- [ ] `docs/API.md` once a programmatic API exists

### Uncompleted
- Visual confirmation of the running app is intentionally left to the user.
