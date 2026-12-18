import 'package:flutter/material.dart';

import '../../models/product_entry.dart';
import '../../view_models/inventory_view_model.dart';
import '../dialogs/product_dialog.dart';

/// The IPV tab: the inventory table with its quick actions.
class IpvTab extends StatelessWidget {
  const IpvTab({super.key, required this.viewModel});

  final InventoryViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Inventario',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(
                      'Entradas, ventas y bajas de cada producto.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              FilledButton.icon(
                onPressed: () => _openProductDialog(context),
                icon: const Icon(Icons.add),
                label: const Text('Añadir producto'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(child: _buildTable(context)),
        ],
      ),
    );
  }

  Future<void> _openProductDialog(BuildContext context) async {
    await showDialog<bool>(
      context: context,
      builder: (_) => ProductDialog(viewModel: viewModel),
    );
  }

  Widget _buildTable(BuildContext context) {
    final products = viewModel.products;
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: constraints.maxWidth),
            child: SingleChildScrollView(
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(
                  Theme.of(context).colorScheme.surfaceContainerHighest,
                ),
                columnSpacing: 28,
                columns: const [
                  DataColumn(label: Text('Producto')),
                  DataColumn(label: Text('Precio'), numeric: true),
                  DataColumn(label: Text('Costo'), numeric: true),
                  DataColumn(label: Text('Entradas'), numeric: true),
                  DataColumn(label: Text('Ventas'), numeric: true),
                  DataColumn(label: Text('Bajas'), numeric: true),
                  DataColumn(label: Text('Existencia'), numeric: true),
                  DataColumn(label: Text('Acciones')),
                ],
                rows: [
                  for (final product in products) _buildRow(context, product),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  DataRow _buildRow(BuildContext context, ProductEntry product) {
    return DataRow(
      key: ValueKey('row-${product.id}-${product.name}'),
      cells: [
        DataCell(
          Text(
            product.name,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        DataCell(Text(viewModel.formatMoney(product.price))),
        DataCell(Text(viewModel.formatMoney(product.cost))),
        DataCell(Text('${product.entries}')),
        DataCell(Text('${product.sales}')),
        DataCell(Text('${product.losses}')),
        DataCell(
          Text(
            '${product.stock}',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: product.stock < 0
                  ? Theme.of(context).colorScheme.error
                  : null,
            ),
          ),
        ),
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'Registrar entrada',
                icon: const Icon(Icons.add_circle_outline),
                onPressed: () => viewModel.adjustProduct(product, entries: 1),
              ),
              IconButton(
                tooltip: 'Registrar venta',
                icon: const Icon(Icons.remove_circle_outline),
                onPressed: () => viewModel.adjustProduct(product, sales: 1),
              ),
              IconButton(
                tooltip: 'Editar',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => showDialog<bool>(
                  context: context,
                  builder: (_) =>
                      ProductDialog(viewModel: viewModel, product: product),
                ),
              ),
              IconButton(
                tooltip: 'Eliminar',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => viewModel.deleteProduct(product),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
