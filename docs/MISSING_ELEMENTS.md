# Missing Elements (by priority)

- [ ] **Selector de moneda en la UI**: la capa de datos ya lo soporta
      (`InventoryViewModel.setCurrency`), pero no hay control visible.
- [ ] **Empaquetado de la app**: `.deb` y/o AppImage para instalarla sin
      tener Flutter en la máquina del usuario.
- [ ] **Deshacer**: deshacer los conteos rápidos por fila.
- [ ] **Exportación**: CSV/Excel del inventario, gastos y ajustes.
- [ ] **Búsqueda y orden**: filtrar por nombre y ordenar columnas.
- [ ] **Margen de ganancia**: mostrar `(precio - costo) / precio` por producto.
- [ ] **Alertas de stock mínimo**: umbral configurable por producto.
- [ ] **Historial**: consultar y auditar bajas justificadas por fecha.
- [ ] **Multi-almacén / multi-tienda**: separar inventarios por sucursal.
- [ ] **Copia de seguridad**: exportar/importar el fichero `ipv.sqlite`.
- [ ] **`docs/API.md`**: aún no hay API programática pública.
- [ ] **CI**: workflow de GitHub Actions para `dart analyze` + `flutter test`.
- [ ] **Internacionalización**: los textos están en español hardcodeados.
- [ ] **Rotar el PAT de publicación** tras el primer push (ver
      `docs/AUDIT.md`).
