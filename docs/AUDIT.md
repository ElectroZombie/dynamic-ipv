# Audit Report — Flutter App (rev. 3)

## Security
- Dependencias de producción: `cupertino_icons` (MIT), `sqflite_common_ffi`
  (MIT), `sqlite3` (MIT), `sqlite3_flutter_libs`, `path` (BSD-3-Clause),
  `path_provider` (BSD-3-Clause). `flutter_lints` solo en desarrollo.
- Sin llamadas de red, sin permisos Declarados en los manifests, sin datos
  sensibles enviados a terceros.
- **SQLite con consultas parametrizadas**: todos los `where` usan
  `whereArgs` (`?`), nunca concatenación de strings → sin riesgo de inyección SQL.
- Entradas numéricas filtradas en el widget (`FilteringTextInputFormatter`) y
  validadas antes de persistir (`double.tryParse` / `int.tryParse` con valores
  por defecto seguros).
- Los campos de texto libre (nombre, explicaciones) se guardan tal cual; la app
  los muestra solo como `Text`, sin `Html` ni evaluación de código.
- Las bajas justificadas exigen producto, unidades > 0 y explicación no vacía
  (validación en el ViewModel y en el formulario).

## Data Privacy
- Los datos se almacenan **localmente** en `ipv.sqlite` (directorio de soporte
  de la aplicación). Nada sale del equipo.
- El fichero SQLite no está cifrado: contiene datos de negocio (precios,
  costos, gastos). En equipos compartidos, proteger el directorio de soporte.

## Compliance / Licenses
- Flutter SDK: Apache-2.0.
- `cupertino_icons`: MIT. `sqflite_common_ffi`/`sqlite3`: MIT.
  `path`/`path_provider`: BSD-3-Clause. `flutter_lints`: BSD-3-Clause.
- Sin conflictos de licencias conocidos. Atribución documentada en
  `docs/README.md` y `docs/GUIDELINES.md`.

## Findings
- `dart analyze`: **No issues found** (0 errores, 0 warnings, 0 infos).
- `flutter test`: suite completa pasando (validación numérica, persistencia,
  write-offs, gastos, tema y widget tests).
- `flutter build linux --release`: correcto.
- Riesgo residual: `sqlite3` enlaza con la librería SQLite del sistema en
  Linux; conviene mantenerla actualizada en el sistema.

## Next Audit
- Al añadir exportación a CSV, exportación de red o cualquier dependencia
  externa, repetir la revisión de superficie de ataque.
