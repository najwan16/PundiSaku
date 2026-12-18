import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:pundi_saku/models/transaction_record.dart';

class TransactionRepository {
  final SupabaseClient _client;

  TransactionRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  String get _userId {
    final user = _client.auth.currentUser;
    if (user == null) throw const AuthException('Sesi login tidak ditemukan.');
    return user.id;
  }

  Future<List<TransactionRecord>> listTransactions({
    required DateTime start,
    required DateTime end,
  }) async {
    final rows = await _client
        .from('transactions')
        .select(
          'id,user_id,category_id,type,amount,description,transaction_date,created_at,categories(id,name)',
        )
        .eq('user_id', _userId)
        .gte('transaction_date', _dateOnly(start))
        .lt('transaction_date', _dateOnly(end))
        .order('transaction_date', ascending: false)
        .order('created_at', ascending: false);
    return (rows as List)
        .map((row) => TransactionRecord.fromMap(Map<String, dynamic>.from(row)))
        .toList();
  }

  Future<List<CategoryOption>> listCategories() async {
    final rows = await _client
        .from('categories')
        .select('id,name')
        .or('user_id.is.null,user_id.eq.$_userId')
        .order('name');
    return (rows as List)
        .map((row) => CategoryOption.fromMap(Map<String, dynamic>.from(row)))
        .toList();
  }

  Future<void> createTransaction({
    required TransactionType type,
    required double amount,
    required DateTime date,
    String? categoryId,
    String? description,
    String? receiptScanId,
  }) async {
    await _client.from('transactions').insert({
      'user_id': _userId,
      'category_id': categoryId,
      'type': type == TransactionType.income ? 'income' : 'expense',
      'amount': amount,
      'description': _nullableText(description),
      'transaction_date': _dateOnly(date),
      'receipt_scan_id': receiptScanId,
    });
  }

  Future<String> createReceiptScan({
    required String extractedText,
    double? extractedAmount,
    DateTime? extractedDate,
  }) async {
    final row = await _client
        .from('receipt_scans')
        .insert({
          'user_id': _userId,
          'extracted_text': extractedText,
          'extracted_amount': extractedAmount,
          'extracted_date': extractedDate == null
              ? null
              : _dateOnly(extractedDate),
          'status': 'pending',
        })
        .select('id')
        .single();
    return row['id'] as String;
  }

  Future<void> confirmReceiptScan(String id) async {
    await _client
        .from('receipt_scans')
        .update({'status': 'confirmed'})
        .eq('id', id)
        .eq('user_id', _userId);
  }

  Future<void> updateTransaction({
    required String id,
    required TransactionType type,
    required double amount,
    required DateTime date,
    String? categoryId,
    String? description,
  }) async {
    await _client
        .from('transactions')
        .update({
          'category_id': categoryId,
          'type': type == TransactionType.income ? 'income' : 'expense',
          'amount': amount,
          'description': _nullableText(description),
          'transaction_date': _dateOnly(date),
        })
        .eq('id', id)
        .eq('user_id', _userId);
  }

  Future<void> deleteTransaction(String id) async {
    await _client
        .from('transactions')
        .delete()
        .eq('id', id)
        .eq('user_id', _userId);
  }

  String _dateOnly(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';

  String? _nullableText(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}
