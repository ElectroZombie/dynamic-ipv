/// Money put in as an expense, always with a written explanation.
class ExpenseEntry {
  const ExpenseEntry({
    this.id,
    required this.description,
    required this.amount,
    required this.createdAt,
  });

  final int? id;
  final String description;
  final double amount;
  final DateTime createdAt;

  ExpenseEntry copyWith({
    int? id,
    String? description,
    double? amount,
    DateTime? createdAt,
  }) {
    return ExpenseEntry(
      id: id ?? this.id,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'description': description,
    'amount': amount,
    'created_at': createdAt.toIso8601String(),
  };

  factory ExpenseEntry.fromMap(Map<String, Object?> map) {
    return ExpenseEntry(
      id: map['id'] as int?,
      description: map['description'] as String? ?? '',
      amount: (map['amount'] as num?)?.toDouble() ?? 0,
      createdAt:
          DateTime.tryParse(map['created_at'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}
