/// Justified write-off: units of a product removed from the inventory.
///
/// The unit cost is copied from the product row of the IPV tab, so the money
/// lost is always consistent with the inventory valuation.
class WriteOffEntry {
  const WriteOffEntry({
    this.id,
    required this.productId,
    required this.productName,
    required this.units,
    required this.unitCost,
    required this.reason,
    required this.createdAt,
  });

  final int? id;
  final int productId;
  final String productName;
  final int units;
  final double unitCost;
  final String reason;
  final DateTime createdAt;

  double get total => units * unitCost;

  WriteOffEntry copyWith({
    int? id,
    int? productId,
    String? productName,
    int? units,
    double? unitCost,
    String? reason,
    DateTime? createdAt,
  }) {
    return WriteOffEntry(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      units: units ?? this.units,
      unitCost: unitCost ?? this.unitCost,
      reason: reason ?? this.reason,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'product_id': productId,
    'product_name': productName,
    'units': units,
    'unit_cost': unitCost,
    'total': total,
    'reason': reason,
    'created_at': createdAt.toIso8601String(),
  };

  factory WriteOffEntry.fromMap(Map<String, Object?> map) {
    return WriteOffEntry(
      id: map['id'] as int?,
      productId: (map['product_id'] as num?)?.toInt() ?? 0,
      productName: map['product_name'] as String? ?? '',
      units: (map['units'] as num?)?.toInt() ?? 0,
      unitCost: (map['unit_cost'] as num?)?.toDouble() ?? 0,
      reason: map['reason'] as String? ?? '',
      createdAt:
          DateTime.tryParse(map['created_at'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}
