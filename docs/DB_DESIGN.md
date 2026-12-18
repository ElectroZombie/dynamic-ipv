# Data Model (SQLite)

Base de datos embebida: `ipv.sqlite`, en el directorio de soporte de la
aplicación. Implementación: `sqflite_common_ffi` (funciona en escritorio).

## `products`

| Columna | Tipo | Restricción | Descripción |
|---|---|---|---|
| `id` | INTEGER | PK AUTOINCREMENT | Identificador |
| `name` | TEXT | NOT NULL | Nombre del producto |
| `price` | REAL | NOT NULL DEFAULT 0 | Precio de venta por unidad |
| `cost` | REAL | NOT NULL DEFAULT 0 | Costo por unidad |
| `entries` | INTEGER | NOT NULL DEFAULT 0 | Unidades que entraron |
| `sales` | INTEGER | NOT NULL DEFAULT 0 | Unidades vendidas |
| `losses` | INTEGER | NOT NULL DEFAULT 0 | Unidades dadas de baja |

Existencia (no se almacena, se calcula): `entries - sales - losses`.

## `expenses` — gastos

| Columna | Tipo | Restricción | Descripción |
|---|---|---|---|
| `id` | INTEGER | PK AUTOINCREMENT | Identificador |
| `description` | TEXT | NOT NULL | Explicación obligatoria del gasto |
| `amount` | REAL | NOT NULL DEFAULT 0 | Importe del gasto |
| `created_at` | TEXT | NOT NULL | Fecha ISO-8601 |

## `write_offs` — bajas justificadas

| Columna | Tipo | Restricción | Descripción |
|---|---|---|---|
| `id` | INTEGER | PK AUTOINCREMENT | Identificador |
| `product_id` | INTEGER | NOT NULL, FK → `products(id)` ON DELETE CASCADE | Producto ajustado |
| `product_name` | TEXT | NOT NULL | Copia del nombre (sobrevive al borrado del producto) |
| `units` | INTEGER | NOT NULL DEFAULT 1 | Unidades que se ajustan |
| `unit_cost` | REAL | NOT NULL DEFAULT 0 | Costo unitario copiado del IPV |
| `total` | REAL | NOT NULL DEFAULT 0 | `units * unit_cost` |
| `reason` | TEXT | NOT NULL | Explicación obligatoria de la baja |
| `created_at` | TEXT | NOT NULL | Fecha ISO-8601 |

## `settings` — clave/valor

| Columna | Tipo | Restricción | Descripción |
|---|---|---|---|
| `key` | TEXT | PK | `theme_mode`, `currency_code`, `default_price`, `default_cost` |
| `value` | TEXT | NOT NULL | Valor serializado |

## Relaciones
- Un producto (1) → N bajas justificadas. Al borrar el producto, sus bajas se
  borran en cascada.
- Los gastos son independientes de los productos (no tienen FK).
