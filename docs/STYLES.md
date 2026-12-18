# Visual Style

- Tema Material 3, color semilla `Colors.indigo` (`ColorScheme.fromSeed`).
- `debugShowCheckedModeBanner: false`.
- Inputs con `OutlineInputBorder` mediante `InputDecorationTheme`.
- AppBar: título "IPV de tienda" + `TabBar` con 2 pestañas (icono + texto):
  - `Icons.inventory_2_outlined` → **IPV**
  - `Icons.tune` → **Ajustes**
- Tabla: `DataTable` con cabecera en `surfaceContainerHighest`, `columnSpacing: 28`.
  Columnas numéricas alineadas a la derecha (`numeric: true`).
- Existencia en negrita; en rojo (`colorScheme.error`) si es negativa.
- Botones: `FilledButton.icon` para la acción principal, `TextButton` para
  cancelar, `IconButton` con `tooltip` para las acciones por fila.
- Secciones de Ajustes en `Card` con icono + título + descripción breve.
- `const` siempre que sea posible; formato con `dart format`.
