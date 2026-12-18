# Visual Style

- Material 3 con dos temas completos: **claro** y **oscuro** (`AppThemes.light()` /
  `AppThemes.dark()`), color semilla `Colors.indigo`.
- `debugShowCheckedModeBanner: false`.
- El modo se cambia con el botón de la AppBar (☾ / ☀) y se guarda en SQLite.
- Inputs con `OutlineInputBorder` mediante `InputDecorationTheme`.
- AppBar: título "IPV de tienda" + `TabBar` con 2 pestañas (icono + texto):
  - `Icons.inventory_2_outlined` → **IPV**
  - `Icons.tune` → **Ajustes**
- Tablas: `DataTable` con cabecera en `surfaceContainerHighest`, `columnSpacing: 28`.
  Columnas numéricas alineadas a la derecha (`numeric: true`).
- Existencia en negrita; en rojo (`colorScheme.error`) si es negativa.
- Botones: `FilledButton.icon` para la acción principal, `TextButton` para
  cancelar, `IconButton` con `tooltip` para las acciones por fila.
- En Ajustes, cada tabla va en una `Card` con borde `outlineVariant`, icono,
  título, descripción breve y total acumulado en la cabecera.
- `const` siempre que sea posible; formato con `dart format`.
