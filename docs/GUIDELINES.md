# End User Guide — IPV de tienda

App de escritorio para contar inventario en una tienda. Código abierto bajo
licencia MIT: <https://github.com/ElectroZombie/dynamic-ipv>.

## Install / Run

```bash
git clone https://github.com/ElectroZombie/dynamic-ipv.git
cd dynamic-ipv/app
flutter pub get
flutter run            # development
flutter build linux --release   # binary at build/linux/x64/release/bundle/app
```

Los datos se guardan en una base de datos SQLite pequeña (`ipv.sqlite`) en el
directorio de soporte de la aplicación. **No se pierde nada al cerrar la app.**
Para empezar de cero, borra ese fichero: la app recrea la base vacía.

## Usage

Dos pestañas: **IPV** e **Ajustes**. El botón de la luna ☾/sol ☀ en la barra
superior cambia entre **modo diurno** y **modo nocturno** (el tema se guarda).

### Tab 1 — IPV

Tabla de inventario. Las columnas se muestran siempre, aunque no haya
productos:

| Columna | Significado |
|---|---|
| Producto | Nombre del artículo |
| Precio | Precio de venta por unidad |
| Costo | Costo por unidad |
| Entradas | Unidades que entraron |
| Ventas | Unidades vendidas |
| Bajas | Unidades dadas de baja (justificadas en Ajustes) |
| Existencia | Entradas − Ventas − Bajas |

- **Añadir producto** abre un formulario con Nombre, Precio unitario, Costo
  unitario, Entradas, Ventas y Bajas. **Guardar** añade la fila.
- Acciones rápidas por fila:
  - ➕ **Registrar entrada** — suma 1 a Entradas.
  - ➖ **Registrar venta** — suma 1 a Ventas.
  - ✏️ **Editar** — reabre el formulario con los valores actuales.
  - 🗑️ **Eliminar** — borra la fila.
- Una Existencia negativa se muestra en rojo.
- Los campos numéricos **no aceptan letras**: solo dígitos y un separador
  (coma o punto). Si el valor es incorrecto, el formulario avisa y no guarda.

### Tab 2 — Ajustes

Dos tablas:

**1. Gastos** — dinero que se pone de gasto.

| Columna | Significado |
|---|---|
| Importe | Cuánto dinero se gastó |
| Explicación | Por qué se gastó (obligatoria) |
| Fecha | Cuándo se registró |

- **Añadir gasto** abre un formulario con Importe y Explicación del gasto. La
  explicación es obligatoria: sin ella no se puede guardar.
- La cabecera muestra el **total** de todos los gastos.

**2. Ajustes de productos** — productos que se dan de baja justificados.

| Columna | Significado |
|---|---|
| Producto | Producto que se ajusta |
| Unidades | Cuántas unidades se dan de baja |
| Costo unitario | **Se toma automáticamente del producto en la pestaña IPV** |
| Total | Unidades × Costo unitario |
| Explicación | Por qué se da de baja (obligatoria) |
| Fecha | Cuándo se registró |

- **Añadir ajuste** abre un formulario con el selector de producto, las
  unidades y la explicación. Al elegir el producto, el **costo unitario se
  rellena solo** con el costo que tiene en el IPV, y se muestra el total.
- Al guardar el ajuste, esas unidades **se descuentan de las Bajas** del
  producto en el IPV, por lo que la Existencia baja automáticamente.
- Al borrar un ajuste, las unidades **se devuelven** al producto.
- La cabecera muestra el **total** del dinero ajustado.

## FAQ

**¿Por qué no puedo escribir letras en el precio?** Los campos numéricos están
controlados a propósito: solo admiten dígitos y un separador decimal, y se
validan antes de guardar. Usa el campo de texto normal para las explicaciones.

**¿Se guarda todo al cerrar?** Sí. Productos, gastos, ajustes y el tema se
guardan en SQLite.

**¿Puedo cambiar la moneda?** El selector de moneda está en
`Ajustes → Dinero`... *(no implementado todavía; la moneda actual es EUR)*.

**¿Cómo encuentro la base de datos?** En Linux:
`~/.local/share/<app>/ipv.sqlite`.

## Troubleshooting

- Si la app no arranca, ejecútala desde el directorio `app/` y comprueba que
  hay sesión gráfica (`echo $DISPLAY`).
- La ventana puede abrirse detrás de otras: usa la barra de tareas.
- Si la base se corrompe, bórrala (`ipv.sqlite`) y la app la recrea vacía.
