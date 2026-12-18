import 'package:flutter/material.dart';

import '../models/product_entry.dart';
import '../view_models/inventory_view_model.dart';

class InventoryHomePage extends StatefulWidget {
  const InventoryHomePage({super.key});

  @override
  State<InventoryHomePage> createState() => _InventoryHomePageState();
}

class _InventoryHomePageState extends State<InventoryHomePage> {
  final InventoryViewModel _vm = InventoryViewModel();

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('IPV de tienda'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.inventory_2_outlined), text: 'IPV'),
              Tab(icon: Icon(Icons.tune), text: 'Ajustes'),
            ],
          ),
        ),
        body: ListenableBuilder(
          listenable: _vm,
          builder: (context, _) {
            return TabBarView(children: [_buildInventoryTab(), _settingsTab()]);
          },
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Pestaña IPV
  // ---------------------------------------------------------------------------

  Widget _buildInventoryTab() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Inventario',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              FilledButton.icon(
                onPressed: () => _openProductDialog(),
                icon: const Icon(Icons.add),
                label: const Text('Añadir producto'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(child: _buildTable()),
        ],
      ),
    );
  }

  Widget _buildTable() {
    final products = _vm.products;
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
                  for (var i = 0; i < products.length; i++)
                    _buildRow(products[i], i),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  DataRow _buildRow(ProductEntry product, int index) {
    return DataRow(
      key: ValueKey('row-$index-${product.name}'),
      cells: [
        DataCell(
          Text(
            product.name,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        DataCell(Text(_vm.formatMoney(product.price))),
        DataCell(Text(_vm.formatMoney(product.cost))),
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
                onPressed: () => _vm.adjustProduct(index, entries: 1),
              ),
              IconButton(
                tooltip: 'Registrar venta',
                icon: const Icon(Icons.remove_circle_outline),
                onPressed: () => _vm.adjustProduct(index, sales: 1),
              ),
              IconButton(
                tooltip: 'Registrar baja',
                icon: const Icon(Icons.report_gmailerrorred_outlined),
                onPressed: () => _vm.adjustProduct(index, losses: 1),
              ),
              IconButton(
                tooltip: 'Editar',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () =>
                    _openProductDialog(product: product, index: index),
              ),
              IconButton(
                tooltip: 'Eliminar',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _vm.removeProduct(index),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _openProductDialog({
    ProductEntry? product,
    int index = -1,
  }) async {
    final result = await showDialog<ProductEntry>(
      context: context,
      builder: (dialogContext) => _ProductDialog(
        product: product,
        currencySymbol: _vm.currencySymbol,
        defaultPrice: _vm.defaultPrice,
        defaultCost: _vm.defaultCost,
      ),
    );

    if (result == null) return;

    if (product == null) {
      _vm.addProduct(result);
    } else {
      _vm.updateProduct(index, result);
    }
  }

  // ---------------------------------------------------------------------------
  // Pestaña Ajustes
  // ---------------------------------------------------------------------------

  Widget _settingsTab() {
    return _SettingsTab(vm: _vm);
  }
}

/// Diálogo de alta/edición. Es Stateful para que sus controllers vivan
/// exactamente lo mismo que el widget.
class _ProductDialog extends StatefulWidget {
  const _ProductDialog({
    required this.currencySymbol,
    required this.defaultPrice,
    required this.defaultCost,
    this.product,
  });

  final ProductEntry? product;
  final String currencySymbol;
  final double defaultPrice;
  final double defaultCost;

  @override
  State<_ProductDialog> createState() => _ProductDialogState();
}

class _ProductDialogState extends State<_ProductDialog> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _costCtrl;
  late final TextEditingController _entriesCtrl;
  late final TextEditingController _salesCtrl;
  late final TextEditingController _lossesCtrl;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _nameCtrl = TextEditingController(text: p?.name ?? '');
    _priceCtrl = TextEditingController(
      text: p != null
          ? p.price.toString()
          : (widget.defaultPrice == 0 ? '' : widget.defaultPrice.toString()),
    );
    _costCtrl = TextEditingController(
      text: p != null
          ? p.cost.toString()
          : (widget.defaultCost == 0 ? '' : widget.defaultCost.toString()),
    );
    _entriesCtrl = TextEditingController(text: '${p?.entries ?? 0}');
    _salesCtrl = TextEditingController(text: '${p?.sales ?? 0}');
    _lossesCtrl = TextEditingController(text: '${p?.losses ?? 0}');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _costCtrl.dispose();
    _entriesCtrl.dispose();
    _salesCtrl.dispose();
    _lossesCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;
    Navigator.of(context).pop(
      ProductEntry(
        name: name,
        price: double.tryParse(_priceCtrl.text.trim()) ?? 0,
        cost: double.tryParse(_costCtrl.text.trim()) ?? 0,
        entries: int.tryParse(_entriesCtrl.text.trim()) ?? 0,
        sales: int.tryParse(_salesCtrl.text.trim()) ?? 0,
        losses: int.tryParse(_lossesCtrl.text.trim()) ?? 0,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.product != null;
    return AlertDialog(
      title: Text(isEdit ? 'Editar producto' : 'Nuevo producto'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nombre del producto',
                  border: OutlineInputBorder(),
                ),
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _priceCtrl,
                      decoration: InputDecoration(
                        labelText: 'Precio unitario',
                        suffixText: widget.currencySymbol,
                        border: const OutlineInputBorder(),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _costCtrl,
                      decoration: InputDecoration(
                        labelText: 'Costo unitario',
                        suffixText: widget.currencySymbol,
                        border: const OutlineInputBorder(),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _entriesCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Entradas',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _salesCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Ventas',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _lossesCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Bajas',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _save, child: const Text('Guardar')),
      ],
    );
  }
}

/// Pestaña de ajustes de dinero y productos.
class _SettingsTab extends StatefulWidget {
  const _SettingsTab({required this.vm});

  final InventoryViewModel vm;

  @override
  State<_SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<_SettingsTab> {
  late final TextEditingController _defaultPriceCtrl;
  late final TextEditingController _defaultCostCtrl;

  @override
  void initState() {
    super.initState();
    _defaultPriceCtrl = TextEditingController(
      text: widget.vm.defaultPrice == 0
          ? ''
          : widget.vm.defaultPrice.toString(),
    );
    _defaultCostCtrl = TextEditingController(
      text: widget.vm.defaultCost == 0 ? '' : widget.vm.defaultCost.toString(),
    );
  }

  @override
  void dispose() {
    _defaultPriceCtrl.dispose();
    _defaultCostCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.vm;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Ajustes de dinero y productos',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Define cómo se muestran los importes y los valores que se '
            'proponen al dar de alta un producto nuevo.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          _settingsSection(
            icon: Icons.payments_outlined,
            title: 'Dinero',
            description:
                'La moneda se aplica a los precios y costos de toda la tabla '
                'del IPV.',
            child: DropdownButtonFormField<String>(
              key: ValueKey(vm.currencyCode),
              initialValue: vm.currencyCode,
              decoration: const InputDecoration(
                labelText: 'Moneda',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'EUR', child: Text('EUR (€)')),
                DropdownMenuItem(value: 'USD', child: Text('USD (US\$)')),
                DropdownMenuItem(value: 'MXN', child: Text('MXN (MX\$)')),
                DropdownMenuItem(value: 'CUP', child: Text('CUP (CUP\$)')),
              ],
              onChanged: (value) {
                if (value != null) vm.setCurrency(value);
              },
            ),
          ),
          const SizedBox(height: 16),
          _settingsSection(
            icon: Icons.inventory_2_outlined,
            title: 'Productos',
            description:
                'Estos valores se cargan automáticamente en el formulario de '
                'alta y puedes cambiarlos en cada producto.',
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _defaultPriceCtrl,
                    decoration: InputDecoration(
                      labelText: 'Precio por defecto',
                      suffixText: vm.currencySymbol,
                      border: const OutlineInputBorder(),
                    ),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _defaultCostCtrl,
                    decoration: InputDecoration(
                      labelText: 'Costo por defecto',
                      suffixText: vm.currencySymbol,
                      border: const OutlineInputBorder(),
                    ),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.icon(
              onPressed: () {
                vm.setProductDefaults(
                  price: double.tryParse(_defaultPriceCtrl.text.trim()) ?? 0,
                  cost: double.tryParse(_defaultCostCtrl.text.trim()) ?? 0,
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Valores por defecto guardados'),
                  ),
                );
              },
              icon: const Icon(Icons.save_outlined),
              label: const Text('Guardar valores por defecto'),
            ),
          ),
          const SizedBox(height: 32),
          Text(
            'Cómo funciona el IPV',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          const Text(
            'Entradas son las unidades que entran al inventario. Ventas son las '
            'que salen por venta y Bajas las que se pierden, se rompen o se '
            'devuelven. La Existencia se calcula como Entradas menos Ventas '
            'menos Bajas.',
          ),
        ],
      ),
    );
  }

  Widget _settingsSection({
    required IconData icon,
    required String title,
    required String description,
    required Widget child,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon),
                const SizedBox(width: 8),
                Text(title, style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 6),
            Text(description, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}
