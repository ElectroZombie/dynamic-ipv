# dynamic-ipv

**IPV de tienda** — aplicación de escritorio (Flutter) para conteos rápidos de
inventario en una tienda: productos, precios, costos, entradas, ventas y bajas.

> Documentación completa en [`docs/`](docs/README.md).

## Qué incluye

| Pestaña | Contenido |
|---|---|
| **IPV** | Tabla de inventario. Sus columnas (Producto, Precio, Costo, Entradas, Ventas, Bajas, Existencia) se muestran **siempre**, aunque esté vacía. Acciones rápidas por fila: entrada, venta, editar, eliminar. |
| **Ajustes** | Dos tablas: **Gastos** (importe + explicación obligatoria) y **Ajustes de productos** (unidades + costo copiado automáticamente del IPV + explicación obligatoria). |

- **Modo nocturno**: botón luna/sol en la barra superior; la preferencia se guarda.
- **Campos numéricos controlados**: no aceptan letras ni símbolos; validan el valor antes de guardar.
- **Persistencia**: base de datos SQLite embebida (`ipv.sqlite`). Los datos sobreviven al cierre de la app.
- **Bajas justificadas**: descuentan unidades de la Existencia del producto; al borrar el ajuste, las unidades se devuelven.

## Requisitos

- Flutter SDK 3.47.9 stable (Dart 3.13.7)
- Linux con GTK 3 (también compila para Windows y macOS)

## Uso rápido

```bash
git clone https://github.com/ElectroZombie/dynamic-ipv.git
cd dynamic-ipv/app
flutter pub get
flutter run                              # desarrollo
flutter build linux --release            # binario
./build/linux/x64/release/bundle/app     # ejecutar el binario
```

La base de datos se crea sola en el directorio de soporte de la app (en Linux:
`~/.local/share/<app>/ipv.sqlite`).

## Verificación

```bash
cd app
dart format lib test
dart analyze     # → No issues found!
flutter test     # → All tests passed!
```

## Documentación

| Documento | Para quién |
|---|---|
| [docs/README.md](docs/README.md) | Punto de entrada para desarrolladores |
| [docs/GUIDELINES.md](docs/GUIDELINES.md) | Guía de uso para el personal de tienda |
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | Arquitectura (MVVM + Repository) |
| [docs/DB_DESIGN.md](docs/DB_DESIGN.md) | Esquema SQLite |
| [docs/STYLES.md](docs/STYLES.md) | Estilos visuales |
| [docs/CONTRIBUTING.md](docs/CONTRIBUTING.md) | Cómo contribuir |
| [docs/AUDIT.md](docs/AUDIT.md) | Auditoría de seguridad y licencias |
| [docs/TODO.md](docs/TODO.md) | Hoja de ruta |

## Versiones

Rama principal: `main`. Tags semánticos (`vX.Y.Z`) marcan los hitos:

| Tag | Hito |
|---|---|
| `v0.1.0` | Tabla IPV siempre visible + pestañas IPV/Ajustes |
| `v0.2.0` | Persistencia SQLite, modo nocturno y Ajustes en dos tablas |
| `v0.3.0` | Documentación completa, licencia MIT y publicación en GitHub |

## Licencia

Proyecto **MIT** — ver [LICENSE](LICENSE).

Dependencias de terceros con sus propias licencias (obligatorias al
redistribuir binarios): Flutter SDK (Apache-2.0), `cupertino_icons`, `sqlite3` y
`sqflite_common_ffi` (MIT), `path` y `path_provider` (BSD-3-Clause),
`flutter_lints` (BSD-3-Clause). Detalle en [docs/AUDIT.md](docs/AUDIT.md).
