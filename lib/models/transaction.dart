class Transaction {
  final int? id;
  final String userEmail;
  final String title;
  final double amount;
  final String category;
  final DateTime date;
  final bool isIncome;
  final String description;

  const Transaction({
    this.id,
    this.userEmail = '',
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    required this.isIncome,
    this.description = '',
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'user_email': userEmail,
      'title': title,
      'amount': amount,
      'category': category,
      'date': date.toIso8601String(),
      'is_income': isIncome ? 1 : 0,
      'description': description,
    };
  }

  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'] as int?,
      userEmail: map['user_email'] as String? ?? '',
      title: map['title'] as String? ?? '',
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      category: map['category'] as String? ?? 'Other',
      date: map['date'] != null
          ? DateTime.parse(map['date'] as String)
          : DateTime.now(),
      isIncome: map['is_income'] == 1,
      description: map['description'] as String? ?? '',
    );
  }

  Transaction copyWith({
    int? id,
    String? userEmail,
    String? title,
    double? amount,
    String? category,
    DateTime? date,
    bool? isIncome,
    String? description,
  }) {
    return Transaction(
      id: id ?? this.id,
      userEmail: userEmail ?? this.userEmail,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date ?? this.date,
      isIncome: isIncome ?? this.isIncome,
      description: description ?? this.description,
    );
  }
}
