import 'package:flutter/material.dart';

import '../../models/product_entry.dart';
import '../../view_models/inventory_view_model.dart';
import '../widgets/numeric_field.dart';

/// Dialog to register a new product or edit an existing one.
///
/// Every numeric field is restricted to numeric input and validated before
/// the form can be submitted.
class ProductDialog extends StatefulWidget {
  const ProductDialog({super.key, required this.viewModel, this.product});

  final InventoryViewModel viewModel;
  final ProductEntry? product;

  @override
  State<ProductDialog> createState() => _ProductDialogState();
}

class _ProductDialogState extends State<ProductDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _costCtrl;
  late final TextEditingController _entriesCtrl;
  late final TextEditingController _salesCtrl;
  late final TextEditingController _lossesCtrl;

  bool get _isEdit => widget.product != null;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    final vm = widget.viewModel;
    _nameCtrl = TextEditingController(text: p?.name ?? '');
    _priceCtrl = TextEditingController(
      text: p != null
          ? _trimZeros(p.price)
          : (vm.defaultPrice == 0 ? '' : _trimZeros(vm.defaultPrice)),
    );
    _costCtrl = TextEditingController(
      text: p != null
          ? _trimZeros(p.cost)
          : (vm.defaultCost == 0 ? '' : _trimZeros(vm.defaultCost)),
    );
    _entriesCtrl = TextEditingController(text: p == null ? '' : '${p.entries}');
    _salesCtrl = TextEditingController(text: p == null ? '' : '${p.sales}');
    _lossesCtrl = TextEditingController(text: p == null ? '' : '${p.losses}');
  }

  static String _trimZeros(double value) {
    if (value == value.roundToDouble()) return value.toStringAsFixed(0);
    return value.toString();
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

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;

    final product = ProductEntry(
      id: widget.product?.id,
      name: name,
      price: parseNumeric(_priceCtrl.text),
      cost: parseNumeric(_costCtrl.text),
      entries: parseNumericInt(_entriesCtrl.text),
      sales: parseNumericInt(_salesCtrl.text),
      losses: parseNumericInt(_lossesCtrl.text),
    );

    if (_isEdit) {
      await widget.viewModel.updateProduct(product);
    } else {
      await widget.viewModel.addProduct(product);
    }

    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    return AlertDialog(
      title: Text(_isEdit ? 'Editar producto' : 'Nuevo producto'),
      content: SizedBox(
        width: 460,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nombre del producto',
                    border: OutlineInputBorder(),
                  ),
                  textCapitalization: TextCapitalization.sentences,
                  validator: (value) {
                    if ((value ?? '').trim().isEmpty) {
                      return 'Escribe el nombre del producto';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: NumericField(
                        controller: _priceCtrl,
                        label: 'Precio unitario',
                        suffixText: vm.currencySymbol,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: NumericField(
                        controller: _costCtrl,
                        label: 'Costo unitario',
                        suffixText: vm.currencySymbol,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: NumericField(
                        controller: _entriesCtrl,
                        label: 'Entradas',
                        decimals: false,
                        required: false,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: NumericField(
                        controller: _salesCtrl,
                        label: 'Ventas',
                        decimals: false,
                        required: false,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: NumericField(
                        controller: _lossesCtrl,
                        label: 'Bajas',
                        decimals: false,
                        required: false,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Guardar')),
      ],
    );
  }
}
