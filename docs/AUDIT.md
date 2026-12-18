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
- **Proyecto**: MIT License (`LICENSE` en la raíz del repositorio),
  Copyright (c) 2026 Eric Michel Villavicencio Reyes.
- Flutter SDK: Apache-2.0.
- `cupertino_icons`: MIT. `sqflite_common_ffi`/`sqlite3`/`sqlite3_flutter_libs`: MIT.
  `path`/`path_provider`/`flutter_lints`: BSD-3-Clause.
- Sin conflictos de licencias conocidos. La atribución obligatoria está
  documentada en `docs/README.md`, `docs/CONTRIBUTING.md` y la raíz
  `README.md`; los avisos de terceros deben acompañar a cualquier binario
  redistribuido.

## Repository Publication
- El proyecto se publica en <https://github.com/ElectroZombie/dynamic-ipv>,
  rama `main`, con tags anotados por hito (`v0.1.0`, `v0.2.0`, `v0.3.0`).
- El `.gitignore` raíz excluye `*.sqlite`, `*.db` y artefactos de compilación:
  ningún dato de inventario del desarrollador se versiona.
- **Pendiente para el responsable**: el personal access token (PAT) usado para
  publicar se comparten en texto plano durante la sesión. Revócalo y emite uno
  nuevo con alcance mínimo (`repo` sobre este repositorio) una vez finishes la
  publicación; no lo guardes en `.git/config` ni en el shell.

## Findings
- `dart analyze`: **No issues found** (0 errores, 0 warnings, 0 infos).
- `flutter test`: **14/14 tests en verde** (validación numérica, persistencia,
  write-offs con coste del IPV, devolución de unidades, gastos, tema y widget
  tests).
- `flutter build linux --release`: correcto.
- Riesgo residual: `sqlite3` enlaza con la librería SQLite del sistema en
  Linux; conviene mantenerla actualizada en el sistema.
- Riesgo residual: el fichero `ipv.sqlite` no está cifrado (ver *Data Privacy*).

## Next Audit
- Al añadir exportación a CSV, exportación de red o cualquier dependencia
  externa, repetir la revisión de superficie de ataque.
