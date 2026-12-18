import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../app_database.dart';
import '../../models/expense_entry.dart';
import '../../models/product_entry.dart';
import '../../models/write_off_entry.dart';

/// Single source of truth for the inventory data (SQLite backed).
class InventoryRepository {
  InventoryRepository(this._appDatabase);

  final AppDatabase _appDatabase;

  // ---------------------------------------------------------------------------
  // Products
  // ---------------------------------------------------------------------------

  Future<List<ProductEntry>> fetchProducts() async {
    final rows = await _appDatabase.db.query(
      'products',
      orderBy: 'name COLLATE NOCASE ASC',
    );
    return rows.map(ProductEntry.fromMap).toList();
  }

  Future<ProductEntry> insertProduct(ProductEntry product) async {
    final id = await _appDatabase.db.insert(
      'products',
      product.toMap()..remove('id'),
    );
    return product.copyWith(id: id);
  }

  Future<void> updateProduct(ProductEntry product) async {
    if (product.id == null) return;
    await _appDatabase.db.update(
      'products',
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<void> deleteProduct(int id) async {
    await _appDatabase.db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  // ---------------------------------------------------------------------------
  // Expenses (money out, with explanation)
  // ---------------------------------------------------------------------------

  Future<List<ExpenseEntry>> fetchExpenses() async {
    final rows = await _appDatabase.db.query(
      'expenses',
      orderBy: 'created_at DESC, id DESC',
    );
    return rows.map(ExpenseEntry.fromMap).toList();
  }

  Future<ExpenseEntry> insertExpense(ExpenseEntry expense) async {
    final id = await _appDatabase.db.insert(
      'expenses',
      expense.toMap()..remove('id'),
    );
    return expense.copyWith(id: id);
  }

  Future<void> deleteExpense(int id) async {
    await _appDatabase.db.delete('expenses', where: 'id = ?', whereArgs: [id]);
  }

  // ---------------------------------------------------------------------------
  // Write-offs (justified stock reductions)
  // ---------------------------------------------------------------------------

  Future<List<WriteOffEntry>> fetchWriteOffs() async {
    final rows = await _appDatabase.db.query(
      'write_offs',
      orderBy: 'created_at DESC, id DESC',
    );
    return rows.map(WriteOffEntry.fromMap).toList();
  }

  Future<WriteOffEntry> insertWriteOff(WriteOffEntry writeOff) async {
    final id = await _appDatabase.db.insert(
      'write_offs',
      writeOff.toMap()..remove('id'),
    );
    return writeOff.copyWith(id: id);
  }

  Future<void> deleteWriteOff(int id) async {
    await _appDatabase.db.delete(
      'write_offs',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ---------------------------------------------------------------------------
  // Settings
  // ---------------------------------------------------------------------------

  Future<Map<String, String>> fetchSettings() async {
    final rows = await _appDatabase.db.query('settings');
    return {
      for (final row in rows) row['key'] as String: row['value'] as String,
    };
  }

  Future<void> saveSetting(String key, String value) async {
    await _appDatabase.db.insert('settings', {
      'key': key,
      'value': value,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
