class Expense {
  String name;
  double amount;
  bool isPaid;
  DateTime createdAt;
  String? category;

  Expense({
    required this.name,
    required this.amount,
    this.isPaid = false,
    DateTime? createdAt,
    this.category,
  }) : createdAt = createdAt ?? DateTime.now();

  // ✅ Convert Expense → JSON
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'amount': amount,
      'isPaid': isPaid,
      'createdAt': createdAt.toIso8601String(),
      'category': category,
    };
  }

  // ✅ Convert JSON → Expense
  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      name: json['name'],
      amount: (json['amount'] as num).toDouble(),
      isPaid: json['isPaid'] ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      category: json['category'],
    );
  }
}
