import 'package:flutter/material.dart';

import '../data/repositories/inventory_repository.dart';
import '../models/expense_entry.dart';
import '../models/product_entry.dart';
import '../models/write_off_entry.dart';

enum AppThemeMode { system, light, dark }

/// Holds the whole application state and talks to the repository.
class InventoryViewModel extends ChangeNotifier {
  InventoryViewModel(this._repository);

  final InventoryRepository _repository;

  List<ProductEntry> _products = [];
  List<ExpenseEntry> _expenses = [];
  List<WriteOffEntry> _writeOffs = [];

  bool _loading = true;
  bool _saving = false;
  String? _error;
  AppThemeMode _themeMode = AppThemeMode.system;
  String _currencyCode = 'EUR';
  double _defaultPrice = 0;
  double _defaultCost = 0;

  List<ProductEntry> get products => List.unmodifiable(_products);
  List<ExpenseEntry> get expenses => List.unmodifiable(_expenses);
  List<WriteOffEntry> get writeOffs => List.unmodifiable(_writeOffs);
  bool get loading => _loading;
  bool get saving => _saving;
  String? get error => _error;
  AppThemeMode get themeMode => _themeMode;
  String get currencyCode => _currencyCode;
  double get defaultPrice => _defaultPrice;
  double get defaultCost => _defaultCost;

  String get currencySymbol => switch (_currencyCode) {
    'USD' => 'US\$',
    'MXN' => 'MX\$',
    'CUP' => 'CUP\$',
    _ => '€',
  };

  ThemeMode get materialThemeMode => switch (_themeMode) {
    AppThemeMode.system => ThemeMode.system,
    AppThemeMode.light => ThemeMode.light,
    AppThemeMode.dark => ThemeMode.dark,
  };

  double get totalExpenses =>
      _expenses.fold(0, (sum, expense) => sum + expense.amount);

  double get totalWriteOffValue =>
      _writeOffs.fold(0, (sum, writeOff) => sum + writeOff.total);

  // ---------------------------------------------------------------------------
  // Loading
  // ---------------------------------------------------------------------------

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _repository.fetchProducts(),
        _repository.fetchExpenses(),
        _repository.fetchWriteOffs(),
        _repository.fetchSettings(),
      ]);

      _products = results[0] as List<ProductEntry>;
      _expenses = results[1] as List<ExpenseEntry>;
      _writeOffs = results[2] as List<WriteOffEntry>;

      final settings = results[3] as Map<String, String>;
      _themeMode = _parseThemeMode(settings['theme_mode']);
      _currencyCode = settings['currency_code'] ?? 'EUR';
      _defaultPrice = double.tryParse(settings['default_price'] ?? '') ?? 0;
      _defaultCost = double.tryParse(settings['default_cost'] ?? '') ?? 0;
    } catch (e) {
      _error = 'No se pudo cargar la base de datos: $e';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  AppThemeMode _parseThemeMode(String? raw) => switch (raw) {
    'light' => AppThemeMode.light,
    'dark' => AppThemeMode.dark,
    _ => AppThemeMode.system,
  };

  // ---------------------------------------------------------------------------
  // Products
  // ---------------------------------------------------------------------------

  Future<void> addProduct(ProductEntry product) async {
    await _run(() async {
      final inserted = await _repository.insertProduct(product);
      _products = [..._products, inserted];
    });
  }

  Future<void> updateProduct(ProductEntry product) async {
    await _run(() async {
      await _repository.updateProduct(product);
      _products = [
        for (final item in _products)
          if (item.id == product.id) product else item,
      ];
    });
  }

  Future<void> deleteProduct(ProductEntry product) async {
    if (product.id == null) return;
    await _run(() async {
      await _repository.deleteProduct(product.id!);
      _products = _products.where((item) => item.id != product.id).toList();
      _writeOffs = _writeOffs
          .where((writeOff) => writeOff.productId != product.id)
          .toList();
    });
  }

  /// Quick count adjustment used by the row action buttons.
  Future<void> adjustProduct(
    ProductEntry product, {
    int entries = 0,
    int sales = 0,
  }) async {
    await _run(() async {
      final updated = product.copyWith(
        entries: product.entries + entries,
        sales: product.sales + sales,
      );
      await _repository.updateProduct(updated);
      _products = [
        for (final item in _products)
          if (item.id == product.id) updated else item,
      ];
    });
  }

  // ---------------------------------------------------------------------------
  // Expenses (money out)
  // ---------------------------------------------------------------------------

  Future<void> addExpense({
    required String description,
    required double amount,
  }) async {
    final trimmed = description.trim();
    if (trimmed.isEmpty || amount <= 0) return;
    await _run(() async {
      final inserted = await _repository.insertExpense(
        ExpenseEntry(
          description: trimmed,
          amount: amount,
          createdAt: DateTime.now(),
        ),
      );
      _expenses = [inserted, ..._expenses];
    });
  }

  Future<void> deleteExpense(ExpenseEntry expense) async {
    if (expense.id == null) return;
    await _run(() async {
      await _repository.deleteExpense(expense.id!);
      _expenses = _expenses.where((item) => item.id != expense.id).toList();
    });
  }

  // ---------------------------------------------------------------------------
  // Write-offs (justified stock reductions)
  // ---------------------------------------------------------------------------

  Future<void> addWriteOff({
    required ProductEntry product,
    required int units,
    required String reason,
  }) async {
    final trimmed = reason.trim();
    if (product.id == null || units <= 0 || trimmed.isEmpty) return;

    await _run(() async {
      final writeOff = WriteOffEntry(
        productId: product.id!,
        productName: product.name,
        units: units,
        // The unit cost comes from the product row of the IPV tab.
        unitCost: product.cost,
        reason: trimmed,
        createdAt: DateTime.now(),
      );

      final inserted = await _repository.insertWriteOff(writeOff);

      // The stock of the product is reduced by the written-off units.
      final updatedProduct = product.copyWith(losses: product.losses + units);
      await _repository.updateProduct(updatedProduct);
      _products = [
        for (final item in _products)
          if (item.id == product.id) updatedProduct else item,
      ];

      _writeOffs = [inserted, ..._writeOffs];
    });
  }

  Future<void> deleteWriteOff(WriteOffEntry writeOff) async {
    if (writeOff.id == null) return;
    await _run(() async {
      await _repository.deleteWriteOff(writeOff.id!);

      // Give the units back to the product.
      for (final product in _products) {
        if (product.id != writeOff.productId) continue;
        final restored = product.copyWith(
          losses: (product.losses - writeOff.units).clamp(0, 1 << 31),
        );
        await _repository.updateProduct(restored);
        _products = [
          for (final item in _products)
            if (item.id == restored.id) restored else item,
        ];
      }

      _writeOffs = _writeOffs.where((item) => item.id != writeOff.id).toList();
    });
  }

  // ---------------------------------------------------------------------------
  // Settings
  // ---------------------------------------------------------------------------

  Future<void> setThemeMode(AppThemeMode mode) async {
    if (mode == _themeMode) return;
    _themeMode = mode;
    notifyListeners();
    await _repository.saveSetting('theme_mode', mode.name);
  }

  Future<void> setCurrency(String code) async {
    if (code == _currencyCode) return;
    _currencyCode = code;
    notifyListeners();
    await _repository.saveSetting('currency_code', code);
  }

  Future<void> setProductDefaults({
    required double price,
    required double cost,
  }) async {
    _defaultPrice = price;
    _defaultCost = cost;
    notifyListeners();
    await _repository.saveSetting('default_price', '$price');
    await _repository.saveSetting('default_cost', '$cost');
  }

  String formatMoney(double value) =>
      '$currencySymbol ${value.toStringAsFixed(2)}';

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  Future<void> _run(Future<void> Function() action) async {
    _saving = true;
    _error = null;
    notifyListeners();
    try {
      await action();
    } catch (e) {
      _error = 'Error al guardar: $e';
    } finally {
      _saving = false;
      notifyListeners();
    }
  }
}
