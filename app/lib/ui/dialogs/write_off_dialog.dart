import 'package:flutter/material.dart';

import '../../models/product_entry.dart';
import '../../view_models/inventory_view_model.dart';
import '../widgets/numeric_field.dart';

/// Dialog to register a justified write-off.
///
/// The product is picked from the IPV inventory and its unit cost is copied
/// automatically from that row.
class WriteOffDialog extends StatefulWidget {
  const WriteOffDialog({super.key, required this.viewModel});

  final InventoryViewModel viewModel;

  @override
  State<WriteOffDialog> createState() => _WriteOffDialogState();
}

class _WriteOffDialogState extends State<WriteOffDialog> {
  final _formKey = GlobalKey<FormState>();
  final _unitsCtrl = TextEditingController(text: '1');
  final _reasonCtrl = TextEditingController();
  int? _selectedId;

  @override
  void dispose() {
    _unitsCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final product = _selected;
    if (product == null) return;

    await widget.viewModel.addWriteOff(
      product: product,
      units: parseNumericInt(_unitsCtrl.text),
      reason: _reasonCtrl.text,
    );

    if (mounted) Navigator.of(context).pop(true);
  }

  ProductEntry? get _selected {
    if (_selectedId == null) return null;
    for (final product in widget.viewModel.products) {
      if (product.id == _selectedId) return product;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    final products = vm.products;

    return AlertDialog(
      title: const Text('Baja justificada'),
      content: SizedBox(
        width: 460,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<int>(
                  initialValue: _selectedId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Producto que se da de baja',
                    border: OutlineInputBorder(),
                  ),
                  hint: const Text('Elige un producto del IPV'),
                  items: [
                    for (final product in products)
                      DropdownMenuItem(
                        value: product.id,
                        child: Text(
                          '${product.name} — ${vm.formatMoney(product.cost)}/u',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (value) => setState(() => _selectedId = value),
                  validator: (value) =>
                      value == null ? 'Elige el producto que se ajusta' : null,
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: NumericField(
                        controller: _unitsCtrl,
                        label: 'Unidades que se ajustan',
                        decimals: false,
                        validator: (value) {
                          final base = validateNumeric(
                            value,
                            label: 'Las unidades',
                            decimals: false,
                          );
                          if (base != null) return base;
                          if (parseNumericInt(value) <= 0) {
                            return 'Debe ser al menos 1 unidad';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Costo unitario',
                          border: OutlineInputBorder(),
                        ),
                        child: Text(
                          _selected == null
                              ? '—'
                              : vm.formatMoney(_selected!.cost),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _reasonCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Explicación de la baja',
                    hintText: 'Por ejemplo: producto roto, caducado...',
                    border: OutlineInputBorder(),
                  ),
                  textCapitalization: TextCapitalization.sentences,
                  maxLines: 3,
                  minLines: 2,
                  validator: (value) {
                    if ((value ?? '').trim().isEmpty) {
                      return 'Cada baja necesita una justificación';
                    }
                    return null;
                  },
                ),
                if (_selected != null) ...[
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Total ajustado: '
                      '${vm.formatMoney(_selected!.cost * parseNumericInt(_unitsCtrl.text))}',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                ],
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
