class Expense {
  final int? id;
  final String title;
  final double amount;
  final DateTime date;
  final String? notes;

  const Expense({
    this.id,
    required this.title,
    required this.amount,
    required this.date,
    this.notes,
  });

  Map<String, Object?> toMap() => {
        'title': title,
        'amount': amount,
        'date': date.toIso8601String(),
        'notes': notes,
      };

  factory Expense.fromMap(Map<String, Object?> map) => Expense(
        id: map['id'] as int?,
        title: map['title'] as String,
        amount: (map['amount'] as num).toDouble(),
        date: DateTime.parse(map['date'] as String),
        notes: map['notes'] as String?,
      );
}
