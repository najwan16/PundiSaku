import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pundi_saku/models/transaction_record.dart';
import 'package:pundi_saku/repositories/transaction_repository.dart';

class CreateReportPage extends StatefulWidget {
  final TransactionRecord? transaction;
  final double? initialAmount;
  final DateTime? initialDate;
  final String? initialDescription;
  final String? receiptScanId;

  const CreateReportPage({
    super.key,
    this.transaction,
    this.initialAmount,
    this.initialDate,
    this.initialDescription,
    this.receiptScanId,
  });

  @override
  State<CreateReportPage> createState() => _CreateReportPageState();
}

class _CreateReportPageState extends State<CreateReportPage> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _repository = TransactionRepository();
  late TransactionType _type;
  late DateTime _date;
  List<CategoryOption> _categories = const [];
  String? _categoryId;
  bool _loadingCategories = true;
  bool _saving = false;
  String? _error;

  bool get _editing => widget.transaction != null;

  @override
  void initState() {
    super.initState();
    final transaction = widget.transaction;
    _type = transaction?.type ?? TransactionType.expense;
    _date =
        transaction?.transactionDate ?? widget.initialDate ?? DateTime.now();
    if (transaction != null) {
      _amountController.text = transaction.amount.toStringAsFixed(0);
      _descriptionController.text = transaction.description ?? '';
      _categoryId = transaction.categoryId;
    } else if (widget.initialAmount != null) {
      _amountController.text = widget.initialAmount!.toStringAsFixed(0);
      _descriptionController.text = widget.initialDescription ?? '';
    }
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      final categories = await _repository.listCategories();
      if (!mounted) return;
      setState(() {
        _categories = categories;
        _loadingCategories = false;
        if (_categoryId != null &&
            !_categories.any((item) => item.id == _categoryId))
          _categoryId = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadingCategories = false;
        _error = 'Kategori gagal dimuat: $error';
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final amount = double.tryParse(
      _amountController.text.replaceAll('.', '').replaceAll(',', '.'),
    );
    if (amount == null || amount <= 0) {
      setState(() => _error = 'Nominal harus lebih besar dari 0.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      if (_editing) {
        await _repository.updateTransaction(
          id: widget.transaction!.id,
          type: _type,
          amount: amount,
          date: _date,
          categoryId: _categoryId,
          description: _descriptionController.text,
        );
      } else {
        await _repository.createTransaction(
          type: _type,
          amount: amount,
          date: _date,
          categoryId: _categoryId,
          description: _descriptionController.text,
          receiptScanId: widget.receiptScanId,
        );
        if (widget.receiptScanId != null) {
          await _repository.confirmReceiptScan(widget.receiptScanId!);
        }
      }
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'Transaksi gagal disimpan: $error';
      });
    }
  }

  Future<void> _pickDate() async {
    final result = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (result != null) setState(() => _date = result);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_editing ? 'Ubah Transaksi' : 'Tambah Transaksi'),
        backgroundColor: const Color(0xFF011A5A),
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            SegmentedButton<TransactionType>(
              segments: const [
                ButtonSegment(
                  value: TransactionType.expense,
                  label: Text('Pengeluaran'),
                  icon: Icon(Icons.arrow_upward),
                ),
                ButtonSegment(
                  value: TransactionType.income,
                  label: Text('Pendapatan'),
                  icon: Icon(Icons.arrow_downward),
                ),
              ],
              selected: {_type},
              onSelectionChanged: (selection) =>
                  setState(() => _type = selection.first),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Nominal',
                prefixText: 'Rp ',
                border: OutlineInputBorder(),
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Nominal wajib diisi'
                  : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _categoryId,
              decoration: const InputDecoration(
                labelText: 'Kategori',
                border: OutlineInputBorder(),
              ),
              hint: _loadingCategories
                  ? const Text('Memuat kategori...')
                  : const Text('Pilih kategori'),
              items: _categories
                  .map(
                    (category) => DropdownMenuItem(
                      value: category.id,
                      child: Text(category.name),
                    ),
                  )
                  .toList(),
              onChanged: _loadingCategories
                  ? null
                  : (value) => setState(() => _categoryId = value),
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Tanggal transaksi'),
              subtitle: Text(DateFormat('dd MMMM yyyy', 'id_ID').format(_date)),
              trailing: const Icon(Icons.calendar_today),
              onTap: _pickDate,
            ),
            TextFormField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Catatan',
                border: OutlineInputBorder(),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: Colors.red)),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF827BFF),
                padding: const EdgeInsets.all(16),
              ),
              child: _saving
                  ? const CircularProgressIndicator()
                  : Text(_editing ? 'Simpan Perubahan' : 'Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}
