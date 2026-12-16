import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:lost_and_found_kampus/app/controllers/report_form_controller.dart';
import 'package:lost_and_found_kampus/app/models/ocr_models.dart';
import 'package:lost_and_found_kampus/app/services/api_service.dart';
import 'package:lost_and_found_kampus/app/services/ocr_parser.dart';
import 'package:lost_and_found_kampus/app/services/ocr_service.dart';
import 'package:lost_and_found_kampus/app/services/scanner_service.dart';
import 'package:lost_and_found_kampus/app/views/report_form_view.dart';

void main() {
  tearDown(Get.reset);

  group('OcrParser (Pengolahan Hasil ML Kit)', () {
    test('mengekstrak NIM, nama, kategori identitas, dan blok sensitif', () {
      const scan = OcrScanResult(
        imagePath: '/tmp/ktm.jpg',
        rawText:
            'KARTU TANDA MAHASISWA\nNIM: 2311016210001\nNama: Budi Santoso\nNIK: 6371012345670001\nAlamat: Jl. Ahmad Yani',
        blocks: [
          OcrBlock(text: 'KARTU TANDA MAHASISWA', left: 10, top: 10, width: 200, height: 20),
          OcrBlock(text: 'NIM: 2311016210001', left: 10, top: 40, width: 180, height: 20),
          OcrBlock(text: 'Nama: Budi Santoso', left: 10, top: 70, width: 180, height: 20),
          OcrBlock(text: 'NIK: 6371012345670001', left: 10, top: 100, width: 200, height: 20),
          OcrBlock(text: 'Alamat: Jl. Ahmad Yani', left: 10, top: 130, width: 200, height: 20),
        ],
        imageWidth: 400,
        imageHeight: 250,
      );

      final entity = OcrParser.parse(scan);
      expect(entity.nim, '2311016210001');
      expect(entity.ownerName, 'Budi Santoso');
      expect(entity.suggestedCategory, 'identitas');
      expect(entity.suggestedTitle, 'KTM - Budi Santoso');
      expect(entity.keywords, containsAll(['2311016210001', 'budi', 'santoso']));
      expect(entity.sensitiveBlockIndices, containsAll([3, 4]));
    });

    test('mendeteksi kategori buku_dokumen dan elektronik', () {
      const bookScan = OcrScanResult(
        imagePath: '/tmp/buku.jpg',
        rawText: 'Buku Pemrograman Mobile Flutter\nMilik Siti Aminah',
        blocks: [],
        imageWidth: 300,
        imageHeight: 400,
      );
      final book = OcrParser.parse(bookScan);
      expect(book.nim, isNull);
      expect(book.suggestedCategory, 'buku_dokumen');

      const laptopScan = OcrScanResult(
        imagePath: '/tmp/laptop.jpg',
        rawText: 'Laptop Asus Vivobook\nLab Komputasi',
        blocks: [],
        imageWidth: 300,
        imageHeight: 400,
      );
      final laptop = OcrParser.parse(laptopScan);
      expect(laptop.suggestedCategory, 'elektronik');
    });
  });

  group('ReportFormController (FakeScannerService & FakeOcrService)', () {
    test('mengisi form otomatis saat scanAndProcess berhasil', () async {
      final notes = <String>[];
      final controller = ReportFormController(
        api: ApiService(),
        scanner: FakeScannerService(mockPath: '/tmp/scan.jpg'),
        ocr: FakeOcrService(),
        onNotify: (title, _) => notes.add(title),
      );

      await controller.scanAndProcess();
      expect(controller.nimC.text, '2311016210001');
      expect(controller.ownerNameC.text, 'Budi Dev');
      expect(controller.category.value, 'identitas');
      expect(controller.titleC.text, 'KTM - Budi Dev');
      expect(controller.sensitiveIndices, contains(3));
      expect(controller.isScanning.value, isFalse);
      expect(notes, ['OCR Selesai']);
      controller.onClose();
    });

    test('tidak mengubah form jika pemindaian dibatalkan', () async {
      final controller = ReportFormController(
        api: ApiService(),
        scanner: FakeScannerService(mockPath: null),
        ocr: FakeOcrService(),
      );

      await controller.scanAndProcess();
      expect(controller.scanResult.value, isNull);
      expect(controller.titleC.text, isEmpty);
      expect(controller.isScanning.value, isFalse);
      controller.onClose();
    });

    test('menolak submit saat judul dan lokasi kosong', () async {
      final notes = <String>[];
      final controller = ReportFormController(
        api: ApiService(),
        scanner: FakeScannerService(),
        ocr: FakeOcrService(),
        onNotify: (title, _) => notes.add(title),
      );

      await controller.submit();
      expect(notes, ['Validasi']);
      expect(controller.isSubmitting.value, isFalse);
      controller.onClose();
    });
  });

  group('ReportFormView Widget Test', () {
    testWidgets('menekan tombol scan mengisi form dan menampilkan opsi overlay',
        (tester) async {
      final notes = <String>[];
      Get.put(
        ReportFormController(
          api: ApiService(),
          scanner: FakeScannerService(mockPath: '/tmp/nonexistent.jpg'),
          ocr: FakeOcrService(),
          onNotify: (title, _) => notes.add(title),
        ),
      );

      await tester.pumpWidget(const GetMaterialApp(home: ReportFormView()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Pindai / Impor Foto (ML Kit OCR)'));
      await tester.pumpAndSettle();

      expect(find.text('2311016210001'), findsOneWidget);
      expect(find.text('Budi Dev'), findsOneWidget);
      expect(find.text('Kotak OCR'), findsOneWidget);
      expect(find.text('Sensor Privasi'), findsOneWidget);
      expect(notes, ['OCR Selesai']);
    });
  });
}
