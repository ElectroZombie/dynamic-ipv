# Data Model (in-memory)

No hay base de datos. El estado vive en `InventoryViewModel` durante la sesión.

## ProductEntry (`lib/models/product_entry.dart`)

| Campo | Tipo | Descripción |
|---|---|---|
| `name` | `String` | Nombre del producto |
| `price` | `double` | Precio de venta por unidad |
| `cost` | `double` | Costo por unidad |
| `entries` | `int` | Unidades que entraron |
| `sales` | `int` | Unidades vendidas |
| `losses` | `int` | Bajas (pérdidas, roturas, devoluciones) |
| `stock` (derived) | `int` | `entries - sales - losses` |

## InventoryViewModel (`lib/view_models/inventory_view_model.dart`)

| Estado | Tipo | Por defecto |
|---|---|---|
| `products` | `List<ProductEntry>` | vacío |
| `currencyCode` | `String` | `'EUR'` |
| `defaultPrice` | `double` | `0` |
| `defaultCost` | `double` | `0` |

Monedas soportadas: `EUR` (€), `USD` (US$), `MXN` (MX$), `CUP` (CUP$).

## Relaciones
- Un ViewModel posee N `ProductEntry`.
- No hay relaciones 1:1 ni entidades normalizadas todavía.
