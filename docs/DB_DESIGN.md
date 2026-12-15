# Database Design (No DB used)

This app stores product data in-memory lists only:

| Table | Columns |
|-------|---------|
| `products` | id, name, quantity, price, cost, sales, loss |

No persistent storage; data lost on app close unless exported manually.
