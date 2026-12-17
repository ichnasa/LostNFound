import 'package:dio/dio.dart' as dio;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:lost_and_found_kampus/app/controllers/auth_controller.dart';
import 'package:lost_and_found_kampus/app/controllers/detail_controller.dart';
import 'package:lost_and_found_kampus/app/controllers/report_form_controller.dart';
import 'package:lost_and_found_kampus/app/models/report_model.dart';
import 'package:lost_and_found_kampus/app/models/user_model.dart';
import 'package:lost_and_found_kampus/app/routes/app_pages.dart';
import 'package:lost_and_found_kampus/app/routes/app_routes.dart';
import 'package:lost_and_found_kampus/app/services/api_exception.dart';
import 'package:lost_and_found_kampus/app/services/api_service.dart';
import 'package:lost_and_found_kampus/app/services/ocr_service.dart';
import 'package:lost_and_found_kampus/app/services/report_service.dart';
import 'package:lost_and_found_kampus/app/services/scanner_service.dart';
import 'package:lost_and_found_kampus/app/theme/app_theme.dart';
import 'package:lost_and_found_kampus/app/views/detail_view.dart';
import 'package:lost_and_found_kampus/app/views/login_view.dart';
import 'package:lost_and_found_kampus/app/views/register_view.dart';
import 'package:lost_and_found_kampus/app/views/report_form_view.dart';

void main() {
  tearDown(Get.reset);

  group('Validasi Input Autentikasi & Form', () {
    testWidgets('LoginView memvalidasi email kosong, format salah, dan password kosong',
        (tester) async {
      final api = Get.put(ApiService());
      Get.put(AuthController(api: api));

      await tester.pumpWidget(
        GetMaterialApp(theme: AppTheme.light, home: const LoginView()),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle();
      expect(find.text('Email wajib diisi.'), findsOneWidget);
      expect(find.text('Password wajib diisi.'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).first, 'bukan-email');
      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle();
      expect(find.text('Format email tidak valid.'), findsOneWidget);
    });

    testWidgets('RegisterView memvalidasi nama, NIM, email, telepon, dan password',
        (tester) async {
      final api = Get.put(ApiService());
      Get.put(AuthController(api: api));

      await tester.pumpWidget(
        GetMaterialApp(theme: AppTheme.light, home: const RegisterView()),
      );
      await tester.pumpAndSettle();

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(1), '12'); // NIM terlalu pendek
      await tester.enterText(fields.at(2), 'salah'); // Email tidak valid
      await tester.enterText(fields.at(3), '123'); // Nomor HP terlalu pendek
      await tester.enterText(fields.at(4), '1234567'); // Password < 8 karakter

      await tester.ensureVisible(find.text('Daftar'));
      await tester.tap(find.text('Daftar'));
      await tester.pumpAndSettle();

      expect(find.text('Nama lengkap wajib diisi.'), findsOneWidget);
      expect(find.text('NIM harus 5-30 karakter huruf/angka.'), findsOneWidget);
      expect(find.text('Format email tidak valid.'), findsOneWidget);
      expect(find.text('Nomor telepon harus 8-20 digit.'), findsOneWidget);
      expect(find.text('Password minimal 8 karakter.'), findsOneWidget);
    });

    testWidgets('ReportFormView menampilkan error inline saat judul dan lokasi tidak valid',
        (tester) async {
      final notes = <String>[];
      Get.put(
        ReportFormController(
          api: ApiService(),
          scanner: FakeScannerService(),
          ocr: FakeOcrService(),
          onNotify: (title, _) => notes.add(title),
        ),
      );

      await tester.pumpWidget(
        GetMaterialApp(theme: AppTheme.light, home: const ReportFormView()),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).first, 'AB');
      await tester.ensureVisible(find.text('Kirim Laporan'));
      await tester.tap(find.text('Kirim Laporan'));
      await tester.pumpAndSettle();

      expect(find.text('Judul minimal 3 karakter.'), findsOneWidget);
      expect(find.text('Lokasi kampus wajib diisi.'), findsOneWidget);
      expect(notes, ['Validasi']);
    });
  });

  group('Validasi Klaim, Edit Laporan & UX Detail/Home', () {
    testWidgets('Dialog Ajukan Klaim memvalidasi minimal 10 karakter lalu berhasil mengirim',
        (tester) async {
      final api = ApiService();
      final auth = Get.put(AuthController(api: api));
      auth.currentUser.value = const UserModel(
        id: 1,
        nim: '2311016210001',
        name: 'Budi Santoso',
        email: 'budi@ulm.ac.id',
      );
      final service = FakeReportService();
      const foundReport = ReportModel(
        id: 2,
        userId: 2,
        reportType: 'found',
        title: 'Ditemukan KTM NIM 2311016210001',
        category: 'identitas',
        location: 'Perpustakaan Pusat',
        eventDate: '2026-12-16 11:30:00',
        status: 'open',
      );

      Get.put(DetailController(initial: foundReport, service: service, auth: auth));
      await tester.pumpWidget(GetMaterialApp(theme: AppTheme.light, home: const DetailView()));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Ajukan Klaim'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Ajukan Klaim'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ajukan Klaim'));
      await tester.pumpAndSettle();

      // Uji input < 10 karakter
      await tester.enterText(find.byType(TextFormField), 'pendek');
      await tester.tap(find.text('Kirim Klaim'));
      await tester.pumpAndSettle();
      expect(find.text('Jelaskan minimal 10 karakter.'), findsOneWidget);
      expect(find.text('Ajukan Klaim Barang'), findsOneWidget);

      // Uji input valid >= 10 karakter
      await tester.enterText(
        find.byType(TextFormField),
        'KTM atas nama Budi Santoso NIM 2311016210001 ada stiker biru.',
      );
      await tester.tap(find.text('Kirim Klaim'));
      await tester.pumpAndSettle();

      expect(find.text('Ajukan Klaim Barang'), findsNothing);
      expect(
        find.text('Pengajuan klaim Anda sudah dikirim dan sedang menunggu verifikasi.'),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    });

    testWidgets('DetailView menampilkan banner klaim ditolak dan tetap izinkan klaim ulang',
        (tester) async {
      final api = ApiService();
      final auth = Get.put(AuthController(api: api));
      auth.currentUser.value = const UserModel(
        id: 1,
        nim: '2311016210001',
        name: 'Budi Santoso',
        email: 'budi@ulm.ac.id',
      );
      final service = _RejectedClaimReportService();
      final rejectedReport = await service.fetchDetail(2);

      Get.put(DetailController(initial: rejectedReport, service: service, auth: auth));
      await tester.pumpWidget(GetMaterialApp(theme: AppTheme.light, home: const DetailView()));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Ajukan Klaim'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Ajukan Klaim'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Klaim Anda sebelumnya ditolak.'),
        findsOneWidget,
      );
      expect(find.text('Ajukan Klaim'), findsOneWidget);
    });

    testWidgets('Pemilik laporan dapat mengedit detail laporan dengan validasi',
        (tester) async {
      final api = ApiService();
      final auth = Get.put(AuthController(api: api));
      auth.currentUser.value = const UserModel(
        id: 1,
        nim: '2311016210001',
        name: 'Budi Dev',
        email: 'budi@ulm.ac.id',
      );
      final service = FakeReportService();
      final ownedReport = await service.fetchDetail(1);

      Get.put(DetailController(initial: ownedReport, service: service, auth: auth));
      await tester.pumpWidget(GetMaterialApp(theme: AppTheme.light, home: const DetailView()));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit detail laporan'));
      await tester.pumpAndSettle();

      expect(find.text('Edit Detail Laporan'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).first, 'AB');
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();
      expect(find.text('Minimal 3 karakter.'), findsOneWidget);

      await tester.enterText(
        find.byType(TextFormField).first,
        'KTM Hilang - Budi Dev (Updated)',
      );
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();

      expect(find.text('Edit Detail Laporan'), findsNothing);
      expect(find.text('KTM Hilang - Budi Dev (Updated)'), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    });

    testWidgets('HomeView menampilkan info user aktif, filter, dan state kosong',
        (tester) async {
      final api = Get.put(ApiService());
      final auth = Get.put(AuthController(api: api));
      auth.currentUser.value = const UserModel(
        id: 1,
        nim: '2311016210001',
        name: 'Budi Dev',
        email: 'budi@ulm.ac.id',
        role: 'mahasiswa',
      );
      Get.put<ReportService>(FakeReportService());

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.light,
          initialRoute: AppRoutes.home,
          getPages: AppPages.routes,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Budi Dev'), findsWidgets);
      expect(find.text('Mahasiswa'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'tidak-ada-barang-xyz');
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(find.text('Laporan tidak ditemukan'), findsOneWidget);
      await tester.tap(find.text('Hapus filter'));
      await tester.pumpAndSettle();

      expect(find.text('KTM Hilang - Budi Dev'), findsOneWidget);
    });

    testWidgets('User lain maupun admin tidak dapat melihat menu hapus laporan orang lain',
        (tester) async {
      final api = ApiService();
      final auth = Get.put(AuthController(api: api));
      auth.currentUser.value = const UserModel(
        id: 3,
        name: 'Petugas Pos Kampus',
        email: 'admin@ulm.ac.id',
        role: 'admin',
      );
      final service = FakeReportService();
      final otherUserReport = await service.fetchDetail(1); // milik userId 1

      final controller = Get.put(
        DetailController(initial: otherUserReport, service: service, auth: auth),
      );
      await tester.pumpWidget(GetMaterialApp(theme: AppTheme.light, home: const DetailView()));
      await tester.pumpAndSettle();

      expect(find.byType(PopupMenuButton<String>), findsNothing);
      expect(await controller.deleteReport(), isFalse);
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    });

    testWidgets('Menghapus laporan menutup DetailView dan langsung memperbarui daftar di HomeView',
        (tester) async {
      final api = Get.put(ApiService());
      final auth = Get.put(AuthController(api: api));
      auth.currentUser.value = const UserModel(
        id: 1,
        nim: '2311016210001',
        name: 'Budi Dev',
        email: 'budi@ulm.ac.id',
        role: 'mahasiswa',
      );
      Get.put<ReportService>(FakeReportService());

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.light,
          initialRoute: AppRoutes.home,
          getPages: AppPages.routes,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('KTM Hilang - Budi Dev'), findsOneWidget);
      await tester.tap(find.text('KTM Hilang - Budi Dev'));
      await tester.pumpAndSettle();

      expect(find.text('Detail Laporan'), findsOneWidget);
      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hapus laporan'));
      await tester.pumpAndSettle();

      expect(find.text('Hapus laporan?'), findsOneWidget);
      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();

      expect(find.text('Detail Laporan'), findsNothing);
      expect(find.text('LostNFound'), findsOneWidget);
      expect(find.text('KTM Hilang - Budi Dev'), findsNothing);
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    });
  });

  group('ApiException Field Error Parsing', () {
    test('menggabungkan message server dan detail field dari errors map', () {
      final dioErr = dio.DioException(
        requestOptions: dio.RequestOptions(path: '/reports'),
        type: dio.DioExceptionType.badResponse,
        response: dio.Response(
          requestOptions: dio.RequestOptions(path: '/reports'),
          statusCode: 422,
          data: {
            'success': false,
            'message': 'Validasi laporan gagal.',
            'errors': {'title': 'Judul barang minimal 3 karakter.'},
          },
        ),
      );

      final parsed = ApiException.fromDio(dioErr);
      expect(parsed.statusCode, 422);
      expect(
        parsed.message,
        'Validasi laporan gagal. Judul barang minimal 3 karakter.',
      );
    });
  });
}

class _RejectedClaimReportService extends FakeReportService {
  @override
  Future<ReportModel> fetchDetail(int id) async {
    final item = await super.fetchDetail(id);
    return item.copyWith(myClaimStatus: 'rejected');
  }
}
