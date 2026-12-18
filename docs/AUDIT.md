# Audit Report — Flutter App (rev. 2)

## Security
- Dependencias de producción: solo `cupertino_icons` (MIT). Se eliminó
  `provider` (se había añadido sin uso) y `flutter_lints` volvió a
  `dev_dependencies`.
- Sin llamadas de red, sin permisos Declarados en los manifests, sin datos
  sensibles persistidos.
- Entradas numéricas parseadas con `double.tryParse` / `int.tryParse` (valores
  inválidos caen a 0, no rompen la app).
- Sin inyección de SQL (no hay base de datos), sin evaluación de código.

## Data Privacy
- Los datos del inventario se guardan únicamente en memoria durante la sesión.
- No se envía información a terceros ni a servicios externos.

## Compliance / Licenses
- Flutter SDK: Apache-2.0.
- `cupertino_icons`: MIT.
- `flutter_lints`: BSD-3-Clause (solo desarrollo).
- Sin conflictos de licencias conocidos. La atribución se documenta en
  `docs/README.md` y `docs/GUIDELINES.md`.

## Findings
- `dart analyze`: **No issues found** (0 errores, 0 warnings, 0 infos).
- `flutter test`: **4/4 tests pasan**.
- `flutter build linux --release`: correcto.
- Riesgo residual: sin persistencia, la pérdida de datos al cerrar la app es
  esperable pero debe documentarse al usuario final (ya está en `GUIDELINES.md`).

## Next Audit
- Al añadir persistencia o dependencias de red, repetir la revisión de
  superficie de ataque y permisos.
