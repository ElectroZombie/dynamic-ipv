import 'package:flutter/material.dart';

import '../../view_models/inventory_view_model.dart';
import '../widgets/numeric_field.dart';

/// Dialog to register money spent, with a mandatory explanation.
class ExpenseDialog extends StatefulWidget {
  const ExpenseDialog({super.key, required this.viewModel});

  final InventoryViewModel viewModel;

  @override
  State<ExpenseDialog> createState() => _ExpenseDialogState();
}

class _ExpenseDialogState extends State<ExpenseDialog> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();

  @override
  void dispose() {
    _descriptionCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    await widget.viewModel.addExpense(
      description: _descriptionCtrl.text,
      amount: parseNumeric(_amountCtrl.text),
    );

    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nuevo gasto'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              NumericField(
                controller: _amountCtrl,
                label: 'Importe del gasto',
                suffixText: widget.viewModel.currencySymbol,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionCtrl,
                decoration: const InputDecoration(
                  labelText: 'Explicación del gasto',
                  hintText:
                      'Por ejemplo: transporte, luz, reparación del local...',
                  border: OutlineInputBorder(),
                ),
                textCapitalization: TextCapitalization.sentences,
                maxLines: 3,
                minLines: 2,
                validator: (value) {
                  if ((value ?? '').trim().isEmpty) {
                    return 'Cada gasto necesita una explicación';
                  }
                  return null;
                },
              ),
            ],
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
