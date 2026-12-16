import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/report_form_controller.dart';
import 'widgets/scan_preview.dart';

class ReportFormView extends GetView<ReportFormController> {
  const ReportFormView({super.key});

  static const _categories = {
    'identitas': 'Kartu Identitas (KTM/KTP)',
    'elektronik': 'Elektronik',
    'buku_dokumen': 'Buku / Dokumen',
    'aksesoris': 'Aksesoris',
    'lainnya': 'Lainnya',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buat Laporan (ML Kit)')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Obx(
              () => SegmentedButton<String>(
                segments: const [
                  ButtonSegment(
                    value: 'found',
                    label: Text('Barang Temuan'),
                    icon: Icon(Icons.check_circle_outline),
                  ),
                  ButtonSegment(
                    value: 'lost',
                    label: Text('Barang Hilang'),
                    icon: Icon(Icons.search),
                  ),
                ],
                selected: {controller.reportType.value},
                onSelectionChanged: (s) =>
                    controller.reportType.value = s.first,
              ),
            ),
            const SizedBox(height: 16),
            Obx(
              () => OutlinedButton.icon(
                onPressed: controller.isScanning.value
                    ? null
                    : controller.scanAndProcess,
                icon: controller.isScanning.value
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.document_scanner_outlined),
                label: Text(
                  controller.isScanning.value
                      ? 'Memproses ML Kit...'
                      : 'Pindai / Impor Foto (ML Kit OCR)',
                ),
              ),
            ),
            const SizedBox(height: 12),
            Obx(() {
              final result = controller.scanResult.value;
              if (result == null) return const SizedBox.shrink();
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    children: [
                      ScanPreview(
                        result: result,
                        showBoxes: controller.showBoxes.value,
                        maskSensitive: controller.maskSensitive.value,
                        sensitiveIndices: controller.sensitiveIndices.toSet(),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          FilterChip(
                            label: const Text('Kotak OCR'),
                            selected: controller.showBoxes.value,
                            onSelected: (v) => controller.showBoxes.value = v,
                          ),
                          FilterChip(
                            label: const Text('Sensor Privasi'),
                            selected: controller.maskSensitive.value,
                            onSelected: (v) =>
                                controller.maskSensitive.value = v,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 12),
            TextField(
              controller: controller.titleC,
              decoration: const InputDecoration(
                labelText: 'Judul Barang *',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Obx(
              () => DropdownButtonFormField<String>(
                initialValue: controller.category.value,
                decoration: const InputDecoration(
                  labelText: 'Kategori',
                  border: OutlineInputBorder(),
                ),
                items: _categories.entries
                    .map(
                      (e) => DropdownMenuItem(
                        value: e.key,
                        child: Text(e.value),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) controller.category.value = v;
                },
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller.locationC,
              decoration: const InputDecoration(
                labelText: 'Lokasi Kampus *',
                hintText: 'Contoh: Perpustakaan Pusat Lt. 2',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller.nimC,
              decoration: const InputDecoration(
                labelText: 'NIM Terdeteksi (Hasil Olahan OCR)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller.ownerNameC,
              decoration: const InputDecoration(
                labelText: 'Nama Pemilik Terdeteksi',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller.keywordsC,
              decoration: const InputDecoration(
                labelText: 'Kata Kunci Pencarian (dipisah koma)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller.descriptionC,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Deskripsi Tambahan',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            Obx(
              () => FilledButton.icon(
                onPressed:
                    controller.isSubmitting.value ? null : controller.submit,
                icon: controller.isSubmitting.value
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send),
                label: const Text('Kirim Laporan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
