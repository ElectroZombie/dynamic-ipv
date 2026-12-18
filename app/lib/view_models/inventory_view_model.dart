import 'package:flutter/foundation.dart';

import '../models/product_entry.dart';

class InventoryViewModel extends ChangeNotifier {
  static const currencySymbols = <String, String>{
    'EUR': '€',
    'USD': 'US\$',
    'MXN': 'MX\$',
    'CUP': 'CUP\$',
  };

  final List<ProductEntry> _products = [];
  String _currencyCode = 'EUR';
  double _defaultPrice = 0;
  double _defaultCost = 0;

  List<ProductEntry> get products => List.unmodifiable(_products);
  String get currencyCode => _currencyCode;
  double get defaultPrice => _defaultPrice;
  double get defaultCost => _defaultCost;

  void addProduct(ProductEntry product) {
    _products.add(product);
    notifyListeners();
  }

  void updateProduct(int index, ProductEntry product) {
    if (index < 0 || index >= _products.length) return;
    _products[index] = product;
    notifyListeners();
  }

  void removeProduct(int index) {
    if (index < 0 || index >= _products.length) return;
    _products.removeAt(index);
    notifyListeners();
  }

  /// A quick count adjustment used by the row action buttons.
  void adjustProduct(
    int index, {
    int entries = 0,
    int sales = 0,
    int losses = 0,
  }) {
    if (index < 0 || index >= _products.length) return;
    final product = _products[index];
    _products[index] = product.copyWith(
      entries: product.entries + entries,
      sales: product.sales + sales,
      losses: product.losses + losses,
    );
    notifyListeners();
  }

  void setCurrency(String code) {
    if (!currencySymbols.containsKey(code) || code == _currencyCode) return;
    _currencyCode = code;
    notifyListeners();
  }

  void setProductDefaults({required double price, required double cost}) {
    _defaultPrice = price;
    _defaultCost = cost;
    notifyListeners();
  }

  String get currencySymbol => currencySymbols[_currencyCode] ?? '';

  String formatMoney(double value) {
    return '$currencySymbol ${value.toStringAsFixed(2)}';
  }
}
