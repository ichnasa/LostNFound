import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:lost_and_found_kampus/app/bindings/app_binding.dart';
import 'package:lost_and_found_kampus/app/routes/app_routes.dart';
import 'package:lost_and_found_kampus/main.dart';

void main() {
  tearDown(Get.reset);

  testWidgets('Kerangka awal menampilkan halaman login', (tester) async {
    AppBinding().dependencies();
    await tester.pumpWidget(
      const LostAndFoundApp(initialRoute: AppRoutes.login),
    );
    await tester.pumpAndSettle();
    expect(find.text('LostNFound — Login'), findsOneWidget);
  });
}
