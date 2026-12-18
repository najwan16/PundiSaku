import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pundi_saku/repositories/transaction_repository.dart';
import 'package:pundi_saku/screens/create_report_page.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final _picker = ImagePicker();
  final _repository = TransactionRepository();
  bool _processing = false;
  String? _error;
  String? _recognizedText;

  Future<void> _scan(ImageSource source) async {
    if (kIsWeb) {
      setState(() => _error = 'Scan OCR tersedia di aplikasi Android.');
      return;
    }
    setState(() {
      _processing = true;
      _error = null;
    });
    try {
      final image = await _picker.pickImage(source: source, imageQuality: 90);
      if (image == null) {
        if (mounted) setState(() => _processing = false);
        return;
      }
      final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
      final result = await recognizer.processImage(
        InputImage.fromFilePath(image.path),
      );
      await recognizer.close();
      final text = result.text.trim();
      if (text.isEmpty)
        throw StateError(
          'Teks pada struk tidak terbaca. Coba foto dengan pencahayaan lebih baik.',
        );
      final amount = _extractAmount(text);
      final date = _extractDate(text);
      if (!mounted) return;
      setState(() {
        _processing = false;
        _recognizedText = text;
      });
      await _openReview(text: text, amount: amount, date: date);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _processing = false;
        _error = 'Scan gagal: $error';
      });
    }
  }

  Future<void> _openReview({
    required String text,
    required double? amount,
    required DateTime? date,
  }) async {
    final receiptId = await _repository.createReceiptScan(
      extractedText: text,
      extractedAmount: amount,
      extractedDate: date,
    );
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CreateReportPage(
          initialAmount: amount,
          initialDate: date,
          initialDescription:
              'Hasil scan struk\n${text.length > 240 ? '${text.substring(0, 240)}...' : text}',
          receiptScanId: receiptId,
        ),
      ),
    );
  }

  double? _extractAmount(String text) {
    final matches = RegExp(
      r'(?:total|grand\s*total|jumlah|bayar)[^\d]{0,30}(\d[\d.,]*)',
      caseSensitive: false,
    ).allMatches(text).toList();
    String? candidate;
    if (matches.isNotEmpty) {
      candidate = matches.last.group(1);
    } else {
      final fallback = RegExp(
        r'\b\d{1,3}(?:[.,]\d{3})+(?:[.,]\d{2})?\b',
      ).allMatches(text).toList();
      if (fallback.isNotEmpty) candidate = fallback.last.group(0);
    }
    if (candidate == null) return null;
    final normalized = candidate.contains(',') && candidate.contains('.')
        ? candidate.replaceAll('.', '').replaceAll(',', '.')
        : candidate.replaceAll(RegExp(r'[^\d]'), '');
    return double.tryParse(normalized);
  }

  DateTime? _extractDate(String text) {
    final match = RegExp(
      r'\b(\d{1,2})[/-](\d{1,2})[/-](\d{2,4})\b',
    ).firstMatch(text);
    if (match == null) return null;
    final year = int.parse(match.group(3)!);
    return DateTime(
      year < 100 ? year + 2000 : year,
      int.parse(match.group(2)!),
      int.parse(match.group(1)!),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Struk'),
        backgroundColor: const Color(0xFF011A5A),
        foregroundColor: Colors.white,
      ),
      body: _processing
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Membaca struk...'),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const Icon(
                  Icons.document_scanner_outlined,
                  size: 88,
                  color: Color(0xFF827BFF),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Foto struk untuk membaca nominal dan tanggal secara otomatis.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () => _scan(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Ambil foto struk'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF011A5A),
                    padding: const EdgeInsets.all(16),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => _scan(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library),
                  label: const Text('Pilih dari galeri'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.all(16),
                  ),
                ),
                if (_recognizedText != null) ...[
                  const SizedBox(height: 24),
                  const Text(
                    'Teks terakhir terbaca:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  SelectableText(_recognizedText!),
                ],
                if (_error != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    _error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red),
                  ),
                ],
                const SizedBox(height: 16),
                Text(
                  'Nominal dan tanggal tetap harus dikonfirmasi sebelum disimpan.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
    );
  }
}
