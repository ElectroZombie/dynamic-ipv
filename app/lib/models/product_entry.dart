class ProductEntry {
  const ProductEntry({
    required this.name,
    required this.price,
    required this.cost,
    required this.entries,
    required this.sales,
    required this.losses,
  });

  final String name;
  final double price;
  final double cost;
  final int entries;
  final int sales;
  final int losses;

  int get stock => entries - sales - losses;

  ProductEntry copyWith({
    String? name,
    double? price,
    double? cost,
    int? entries,
    int? sales,
    int? losses,
  }) {
    return ProductEntry(
      name: name ?? this.name,
      price: price ?? this.price,
      cost: cost ?? this.cost,
      entries: entries ?? this.entries,
      sales: sales ?? this.sales,
      losses: losses ?? this.losses,
    );
  }
}
