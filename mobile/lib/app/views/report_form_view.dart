import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Buat Laporan (ML Kit)')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: controller.formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Obx(
                () => SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(
                      value: 'found',
                      label: Text('Barang Temuan'),
                      icon: Icon(LucideIcons.circleCheck),
                    ),
                    ButtonSegment(
                      value: 'lost',
                      label: Text('Barang Hilang'),
                      icon: Icon(LucideIcons.search),
                    ),
                  ],
                  selected: {controller.reportType.value},
                  onSelectionChanged: (s) =>
                      controller.reportType.value = s.first,
                ),
              ),
              const SizedBox(height: 12),
              Card(
                color: scheme.primaryContainer.withValues(alpha: 0.45),
                elevation: 0,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(LucideIcons.sparkles, size: 18, color: scheme.primary),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Pindai KTM, buku, atau label barang dengan ML Kit OCR untuk mengisi NIM, nama, kategori, dan kata kunci secara otomatis.',
                          style: TextStyle(fontSize: 12.5),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Obx(
                () => OutlinedButton.icon(
                  onPressed: controller.isScanning.value
                      ? null
                      : controller.scanAndProcess,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  icon: controller.isScanning.value
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(LucideIcons.scanLine),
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
                        ),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: FilterChip(
                            label: const Text('Kotak OCR'),
                            selected: controller.showBoxes.value,
                            onSelected: (v) => controller.showBoxes.value = v,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 8),
              TextFormField(
                controller: controller.titleC,
                maxLength: 150,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Judul Barang *',
                  hintText: 'Contoh: KTM - Budi Santoso',
                  prefixIcon: Icon(LucideIcons.type),
                  counterText: '',
                ),
                validator: (v) {
                  final trimmed = v?.trim() ?? '';
                  if (trimmed.isEmpty) return 'Judul barang wajib diisi.';
                  if (trimmed.length < 3) return 'Judul minimal 3 karakter.';
                  if (trimmed.length > 150) return 'Judul maksimal 150 karakter.';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Obx(
                () => DropdownButtonFormField<String>(
                  key: ValueKey(controller.category.value),
                  initialValue: controller.category.value,
                  decoration: const InputDecoration(
                    labelText: 'Kategori',
                    prefixIcon: Icon(LucideIcons.tag),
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
              TextFormField(
                controller: controller.locationC,
                maxLength: 150,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Lokasi Kampus *',
                  hintText: 'Contoh: Perpustakaan Pusat Lt. 2',
                  prefixIcon: Icon(LucideIcons.mapPin),
                  counterText: '',
                ),
                validator: (v) {
                  final trimmed = v?.trim() ?? '';
                  if (trimmed.isEmpty) return 'Lokasi kampus wajib diisi.';
                  if (trimmed.length < 2) return 'Lokasi minimal 2 karakter.';
                  if (trimmed.length > 150) return 'Lokasi maksimal 150 karakter.';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: controller.nimC,
                maxLength: 30,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'NIM Terdeteksi (Hasil Olahan OCR)',
                  prefixIcon: Icon(LucideIcons.idCard),
                  counterText: '',
                ),
                validator: (v) {
                  final trimmed = v?.trim() ?? '';
                  if (trimmed.length > 30) return 'NIM maksimal 30 karakter.';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: controller.ownerNameC,
                maxLength: 100,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Nama Pemilik Terdeteksi',
                  prefixIcon: Icon(LucideIcons.userCheck),
                  counterText: '',
                ),
                validator: (v) {
                  final trimmed = v?.trim() ?? '';
                  if (trimmed.length > 100) return 'Nama maksimal 100 karakter.';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: controller.keywordsC,
                maxLength: 255,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Kata Kunci Pencarian (dipisah koma)',
                  prefixIcon: Icon(LucideIcons.keyRound),
                  counterText: '',
                ),
                validator: (v) {
                  final trimmed = v?.trim() ?? '';
                  if (trimmed.length > 255) return 'Kata kunci maksimal 255 karakter.';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: controller.descriptionC,
                maxLines: 3,
                maxLength: 2000,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi Tambahan',
                  hintText: 'Ciri khusus, warna, stiker, atau kondisi barang',
                  alignLabelWithHint: true,
                ),
                validator: (v) {
                  final trimmed = v?.trim() ?? '';
                  if (trimmed.length > 2000) return 'Deskripsi maksimal 2000 karakter.';
                  return null;
                },
              ),
              const SizedBox(height: 18),
              Obx(
                () => FilledButton.icon(
                  onPressed:
                      controller.isSubmitting.value ? null : controller.submit,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  icon: controller.isSubmitting.value
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(LucideIcons.send),
                  label: Text(
                    controller.isSubmitting.value
                        ? 'Mengirim Laporan...'
                        : 'Kirim Laporan',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
