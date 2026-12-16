import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:lost_and_found_kampus/app/controllers/auth_controller.dart';
import 'package:lost_and_found_kampus/app/controllers/detail_controller.dart';
import 'package:lost_and_found_kampus/app/models/report_model.dart';
import 'package:lost_and_found_kampus/app/models/user_model.dart';
import 'package:lost_and_found_kampus/app/routes/app_pages.dart';
import 'package:lost_and_found_kampus/app/routes/app_routes.dart';
import 'package:lost_and_found_kampus/app/services/api_service.dart';
import 'package:lost_and_found_kampus/app/services/report_service.dart';
import 'package:lost_and_found_kampus/app/views/detail_view.dart';

void main() {
  tearDown(Get.reset);

  testWidgets('Membuka dialog Ajukan Klaim lalu menekan Batal tidak menimbulkan error',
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

    Get.put(
      DetailController(
        initial: foundReport,
        service: service,
        auth: auth,
      ),
    );

    await tester.pumpWidget(const GetMaterialApp(home: DetailView()));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Ajukan Klaim'), 200);
    await tester.ensureVisible(find.text('Ajukan Klaim'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ajukan Klaim'));
    await tester.pumpAndSettle();

    expect(find.text('Ajukan Klaim Barang'), findsOneWidget);

    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();

    expect(find.text('Ajukan Klaim Barang'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Mengetuk item kandidat Auto-Match membuka halaman detail kandidat',
      (tester) async {
    final api = Get.put(ApiService());
    final auth = Get.put(AuthController(api: api));
    auth.currentUser.value = const UserModel(
      id: 1,
      nim: '2311016210001',
      name: 'Budi Dev',
      email: 'dev@ulm.ac.id',
    );
    Get.put<ReportService>(FakeReportService());

    await tester.pumpWidget(
      GetMaterialApp(
        initialRoute: AppRoutes.home,
        getPages: AppPages.routes,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('KTM Hilang - Budi Dev'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Ditemukan KTM NIM 2311016210001'),
      200,
    );
    await tester.ensureVisible(find.text('Ditemukan KTM NIM 2311016210001'));
    await tester.pumpAndSettle();
    expect(find.text('Kandidat Auto-Match'), findsOneWidget);

    await tester.tap(find.text('Ditemukan KTM NIM 2311016210001'));
    await tester.pumpAndSettle();

    expect(find.text('Perpustakaan Pusat Lt. 1'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Ajukan Klaim'), 200);
    expect(find.text('Ajukan Klaim'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
