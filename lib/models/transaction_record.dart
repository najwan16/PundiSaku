import 'package:intl/intl.dart';

enum TransactionType { income, expense }

class TransactionRecord {
  final String id;
  final String userId;
  final String? categoryId;
  final String? categoryName;
  final TransactionType type;
  final double amount;
  final String? description;
  final DateTime transactionDate;
  final DateTime createdAt;

  const TransactionRecord({
    required this.id,
    required this.userId,
    required this.categoryId,
    required this.categoryName,
    required this.type,
    required this.amount,
    required this.description,
    required this.transactionDate,
    required this.createdAt,
  });

  bool get isIncome => type == TransactionType.income;

  factory TransactionRecord.fromMap(Map<String, dynamic> map) {
    final category = map['categories'];
    return TransactionRecord(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      categoryId: map['category_id'] as String?,
      categoryName: category is Map<String, dynamic>
          ? category['name'] as String?
          : null,
      type: map['type'] == 'income'
          ? TransactionType.income
          : TransactionType.expense,
      amount: (map['amount'] as num).toDouble(),
      description: map['description'] as String?,
      transactionDate: DateTime.parse(map['transaction_date'] as String),
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  String get formattedAmount {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(amount);
  }
}

class CategoryOption {
  final String id;
  final String name;

  const CategoryOption({required this.id, required this.name});

  factory CategoryOption.fromMap(Map<String, dynamic> map) {
    return CategoryOption(id: map['id'] as String, name: map['name'] as String);
  }
}
