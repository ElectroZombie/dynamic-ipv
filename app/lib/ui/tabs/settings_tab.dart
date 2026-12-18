import 'package:flutter/material.dart';

import '../../models/expense_entry.dart';
import '../../models/write_off_entry.dart';
import '../../view_models/inventory_view_model.dart';
import '../dialogs/expense_dialog.dart';
import '../dialogs/write_off_dialog.dart';

/// The Ajustes tab: two tables.
///
/// 1. **Gastos** — money put out, each entry with its explanation.
/// 2. **Ajustes de productos** — justified write-offs, where the unit cost is
///    taken automatically from the product row of the IPV tab.
class SettingsTab extends StatelessWidget {
  const SettingsTab({super.key, required this.viewModel});

  final InventoryViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: 1, child: _expensesSection(context)),
          const SizedBox(height: 16),
          Expanded(flex: 1, child: _writeOffsSection(context)),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Tabla 1: gastos
  // ---------------------------------------------------------------------------

  Widget _expensesSection(BuildContext context) {
    final expenses = viewModel.expenses;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.payments_outlined),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Gastos',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        'Dinero que se pone de gasto, con su explicación.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Text(
                  'Total: ${viewModel.formatMoney(viewModel.totalExpenses)}',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(width: 12),
                FilledButton.icon(
                  onPressed: () => showDialog<bool>(
                    context: context,
                    builder: (_) => ExpenseDialog(viewModel: viewModel),
                  ),
                  icon: const Icon(Icons.add),
                  label: const Text('Añadir gasto'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: expenses.isEmpty
                  ? const _EmptyTableHint(
                      message: 'Todavía no hay gastos. Añade uno con su explicación.',
                    )
                  : _expensesTable(context, expenses),
            ),
          ],
        ),
      ),
    );
  }

  Widget _expensesTable(BuildContext context, List<ExpenseEntry> expenses) {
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
                columns: const [
                  DataColumn(label: Text('Importe'), numeric: true),
                  DataColumn(label: Text('Explicación')),
                  DataColumn(label: Text('Fecha')),
                  DataColumn(label: Text('')),
                ],
                rows: [
                  for (final expense in expenses)
                    DataRow(
                      key: ValueKey('expense-${expense.id}'),
                      cells: [
                        DataCell(
                          Text(
                            viewModel.formatMoney(expense.amount),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        DataCell(Text(expense.description)),
                        DataCell(Text(_formatDate(expense.createdAt))),
                        DataCell(
                          IconButton(
                            tooltip: 'Eliminar gasto',
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => viewModel.deleteExpense(expense),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Tabla 2: ajustes de productos (bajas justificadas)
  // ---------------------------------------------------------------------------

  Widget _writeOffsSection(BuildContext context) {
    final writeOffs = viewModel.writeOffs;
    final hasProducts = viewModel.products.isNotEmpty;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.remove_shopping_cart_outlined),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ajustes de productos',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        'Productos que se dan de baja, con su justificación. '
                        'El costo se toma del IPV.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Text(
                  'Total: ${viewModel.formatMoney(viewModel.totalWriteOffValue)}',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(width: 12),
                FilledButton.icon(
                  onPressed: hasProducts
                      ? () => showDialog<bool>(
                          context: context,
                          builder: (_) => WriteOffDialog(viewModel: viewModel),
                        )
                      : null,
                  icon: const Icon(Icons.add),
                  label: const Text('Añadir ajuste'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: writeOffs.isEmpty
                  ? _EmptyTableHint(
                      message: hasProducts
                          ? 'Todavía no hay ajustes. Da de baja un producto '
                                'con su explicación.'
                          : 'Primero añade productos en la pestaña IPV para '
                                'poder ajustarlos.',
                    )
                  : _writeOffsTable(context, writeOffs),
            ),
          ],
        ),
      ),
    );
  }

  Widget _writeOffsTable(BuildContext context, List<WriteOffEntry> writeOffs) {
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
                columns: const [
                  DataColumn(label: Text('Producto')),
                  DataColumn(label: Text('Unidades'), numeric: true),
                  DataColumn(label: Text('Costo unitario'), numeric: true),
                  DataColumn(label: Text('Total'), numeric: true),
                  DataColumn(label: Text('Explicación')),
                  DataColumn(label: Text('Fecha')),
                  DataColumn(label: Text('')),
                ],
                rows: [
                  for (final writeOff in writeOffs)
                    DataRow(
                      key: ValueKey('writeoff-${writeOff.id}'),
                      cells: [
                        DataCell(
                          Text(
                            writeOff.productName,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        DataCell(Text('${writeOff.units}')),
                        DataCell(
                          Text(viewModel.formatMoney(writeOff.unitCost)),
                        ),
                        DataCell(
                          Text(
                            viewModel.formatMoney(writeOff.total),
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),
                        DataCell(Text(writeOff.reason)),
                        DataCell(Text(_formatDate(writeOff.createdAt))),
                        DataCell(
                          IconButton(
                            tooltip: 'Eliminar ajuste',
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => viewModel.deleteWriteOff(writeOff),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  static String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$day/$month/${date.year} $hour:$minute';
  }
}

class _EmptyTableHint extends StatelessWidget {
  const _EmptyTableHint({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodySmall,
      ),
    );
  }
}
