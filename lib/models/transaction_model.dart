class TransactionModel {
    int? id;
    double amount;
    String categoryId;
    DateTime date;
    String note;
    bool isIncome;


TransactionModel({
    this.id,
    required this.amount,
    required this.categoryId,
    required this.date,
    this.note = '',
    required this.isIncome,
    });


Map<String, dynamic> toMap() {
    return {
    'id': id,
    'amount': amount,
    'categoryId': categoryId,
    'date': date.millisecondsSinceEpoch,
    'note': note,
    'isIncome': isIncome ? 1 : 0,
    };
    }

factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
    id: map['id'] as int?,
    amount: (map['amount'] as num).toDouble(),
    categoryId: map['categoryId'] as String,
    date: DateTime.fromMillisecondsSinceEpoch(map['date'] as int),
    note: map['note'] ?? '',
    isIncome: (map['isIncome'] as int) == 1,
    );
  }
}