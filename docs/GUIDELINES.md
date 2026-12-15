# End User Guide — Inventory IPV

## Install

1. Install Flutter SDK (already present: v3.47.9 stable).
2. Create the project: `flutter create app` → done.
3. Open `app/` in a terminal or IDE.

## Usage

- Tap **Add Product** to enter a product record.
  - Fill fields: name, quantity, price per unit, cost per unit, number of sales, total loss.
  - Press **Add Product**.
- The list below updates automatically; press **Count Entries** to see total records.

## Features

- Interactive counter of how many times you've added products.
- Scrollable list of saved products showing quantity, price, cost, sales, loss.
- No publishing (`publish_to: none`), so it stays private.

## Troubleshooting

- If the app crashes on first run, ensure `flutter run` is executed from the `app/` directory.
- State does not reset on reload — use hot restart instead.

## Support

See `docs/MISSING_ELEMENTS.md` and `docs/AUDIT.md` for security and audit details.
