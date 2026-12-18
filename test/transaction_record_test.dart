import 'package:flutter_test/flutter_test.dart';
import 'package:pundi_saku/models/transaction_record.dart';

void main() {
  test('parses an expense transaction and formats its amount', () {
    final transaction = TransactionRecord.fromMap({
      'id': 'transaction-1',
      'user_id': 'user-1',
      'category_id': 'category-1',
      'categories': {'id': 'category-1', 'name': 'Makanan'},
      'type': 'expense',
      'amount': 43500,
      'description': 'Makan siang',
      'transaction_date': '2026-12-18',
      'created_at': '2026-12-18T10:00:00Z',
    });

    expect(transaction.isIncome, isFalse);
    expect(transaction.categoryName, 'Makanan');
    expect(transaction.amount, 43500);
    expect(transaction.formattedAmount, contains('43.500'));
  });

  test('maps income transaction type', () {
    final transaction = TransactionRecord.fromMap({
      'id': 'transaction-2',
      'user_id': 'user-1',
      'category_id': null,
      'categories': null,
      'type': 'income',
      'amount': 1000000,
      'description': null,
      'transaction_date': '2026-12-18',
      'created_at': '2026-12-18T10:00:00Z',
    });

    expect(transaction.isIncome, isTrue);
    expect(transaction.categoryName, isNull);
  });
}
