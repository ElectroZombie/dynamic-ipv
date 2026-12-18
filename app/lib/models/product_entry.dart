class ProductEntry {
  const ProductEntry({
    this.id,
    required this.name,
    required this.price,
    required this.cost,
    required this.entries,
    required this.sales,
    required this.losses,
  });

  final int? id;
  final String name;
  final double price;
  final double cost;
  final int entries;
  final int sales;
  final int losses;

  int get stock => entries - sales - losses;

  ProductEntry copyWith({
    int? id,
    String? name,
    double? price,
    double? cost,
    int? entries,
    int? sales,
    int? losses,
  }) {
    return ProductEntry(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      cost: cost ?? this.cost,
      entries: entries ?? this.entries,
      sales: sales ?? this.sales,
      losses: losses ?? this.losses,
    );
  }

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'name': name,
    'price': price,
    'cost': cost,
    'entries': entries,
    'sales': sales,
    'losses': losses,
  };

  factory ProductEntry.fromMap(Map<String, Object?> map) {
    return ProductEntry(
      id: map['id'] as int?,
      name: map['name'] as String? ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0,
      cost: (map['cost'] as num?)?.toDouble() ?? 0,
      entries: (map['entries'] as num?)?.toInt() ?? 0,
      sales: (map['sales'] as num?)?.toInt() ?? 0,
      losses: (map['losses'] as num?)?.toInt() ?? 0,
    );
  }
}
