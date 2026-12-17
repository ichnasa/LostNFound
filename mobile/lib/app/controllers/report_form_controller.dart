import 'dart:io';

import 'package:dio/dio.dart' as dio;
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/ocr_models.dart';
import '../services/api_service.dart';
import '../services/ocr_parser.dart';
import '../services/ocr_service.dart';
import '../services/scanner_service.dart';

class ReportFormController extends GetxController {
  ReportFormController({
    required this.api,
    required this.scanner,
    required this.ocr,
    this.onNotify,
  });

  final ApiService api;
  final ScannerService scanner;
  final OcrService ocr;
  final void Function(String title, String message)? onNotify;

  final reportType = 'found'.obs;
  final category = 'lainnya'.obs;
  final isScanning = false.obs;
  final isSubmitting = false.obs;
  final showBoxes = true.obs;

  final scanResult = Rxn<OcrScanResult>();

  final formKey = GlobalKey<FormState>();

  final titleC = TextEditingController();
  final locationC = TextEditingController();
  final descriptionC = TextEditingController();
  final nimC = TextEditingController();
  final ownerNameC = TextEditingController();
  final keywordsC = TextEditingController();
  final rawOcrC = TextEditingController();

  Future<void> scanAndProcess() async {
    if (isScanning.value) return;
    isScanning.value = true;
    try {
      final output = await scanner.scan();
      if (output == null || output.imagePaths.isEmpty) return;

      final result = await ocr.recognize(output.imagePaths.first);
      scanResult.value = result;
      rawOcrC.text = result.rawText;

      final extracted = OcrParser.parse(result);

      if (titleC.text.trim().isEmpty && extracted.suggestedTitle.isNotEmpty) {
        titleC.text = extracted.suggestedTitle;
      }
      category.value = extracted.suggestedCategory;
      if (extracted.nim != null) nimC.text = extracted.nim!;
      if (extracted.ownerName != null) ownerNameC.text = extracted.ownerName!;
      if (extracted.keywords.isNotEmpty) {
        keywordsC.text = extracted.keywordsJoined;
      }

      _notify(
        'OCR Selesai',
        extracted.nim != null
            ? 'NIM ${extracted.nim} berhasil diekstrak otomatis.'
            : 'Teks berhasil dibaca dan diolah ke formulir.',
        backgroundColor: Colors.teal,
      );
    } catch (e) {
      _notify(
        'Pemindaian Gagal',
        e.toString(),
        backgroundColor: Colors.red,
      );
    } finally {
      isScanning.value = false;
    }
  }

  Future<void> submit() async {
    if (isSubmitting.value) return;

    final formState = formKey.currentState;
    if (formState != null) {
      if (!formState.validate()) {
        _notify(
          'Validasi',
          'Periksa kembali kolom bertanda merah sebelum mengirim.',
          backgroundColor: Colors.orange,
        );
        return;
      }
    } else {
      final title = titleC.text.trim();
      final location = locationC.text.trim();
      if (title.length < 3 ||
          title.length > 150 ||
          location.length < 2 ||
          location.length > 150) {
        _notify(
          'Validasi',
          'Judul (3-150 huruf) dan lokasi (2-150 huruf) wajib diisi.',
          backgroundColor: Colors.orange,
        );
        return;
      }
    }

    isSubmitting.value = true;
    try {
      final fields = <String, dynamic>{
        'report_type': reportType.value,
        'title': titleC.text.trim(),
        'category': category.value,
        'location': locationC.text.trim(),
        'description': descriptionC.text.trim(),
        'ocr_raw_text': rawOcrC.text.trim(),
        'extracted_nim': nimC.text.trim(),
        'extracted_owner_name': ownerNameC.text.trim(),
        'keywords': keywordsC.text.trim(),
      };

      final imagePath = scanResult.value?.imagePath;
      if (imagePath != null &&
          imagePath.isNotEmpty &&
          File(imagePath).existsSync()) {
        fields['image'] = await dio.MultipartFile.fromFile(
          imagePath,
          filename: 'scan_${DateTime.now().millisecondsSinceEpoch}.jpg',
        );
      }

      final res = await api.post(
        '/reports',
        data: dio.FormData.fromMap(fields),
      );
      final data = res['data'] as Map<String, dynamic>;
      final matchCount = data['matched_candidates_count'] as int? ?? 0;

      Get.back(result: true);
      _notify(
        'Laporan Tersimpan',
        matchCount > 0
            ? 'Ditemukan $matchCount kandidat laporan yang cocok!'
            : 'Laporan berhasil dikirim.',
        backgroundColor: Colors.green,
      );
    } catch (e) {
      _notify(
        'Gagal Mengirim',
        e.toString(),
        backgroundColor: Colors.red,
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  void _notify(
    String title,
    String message, {
    Color backgroundColor = Colors.teal,
  }) {
    if (onNotify != null) {
      onNotify!(title, message);
      return;
    }
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: backgroundColor,
      colorText: Colors.white,
    );
  }

  @override
  void onClose() {
    titleC.dispose();
    locationC.dispose();
    descriptionC.dispose();
    nimC.dispose();
    ownerNameC.dispose();
    keywordsC.dispose();
    rawOcrC.dispose();
    ocr.dispose();
    super.onClose();
  }
}
