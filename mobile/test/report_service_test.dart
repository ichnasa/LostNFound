import 'package:flutter_test/flutter_test.dart';
import 'package:lost_and_found_kampus/app/services/report_service.dart';

void main() {
  group('FakeReportService', () {
    late FakeReportService service;

    setUp(() {
      service = FakeReportService();
    });

    test('filter tipe laporan hanya mengembalikan data yang sesuai', () async {
      final results = await service.fetchReports(type: 'found');

      expect(results, isNotEmpty);
      expect(results.every((report) => report.reportType == 'found'), isTrue);
    });

    test('pencarian menemukan laporan berdasarkan NIM', () async {
      final results = await service.fetchReports(query: '2311016210001');

      expect(results, hasLength(2));
    });

    test('auto-match hanya menampilkan laporan dengan tipe berlawanan', () async {
      final matches = await service.fetchMatches(1);

      expect(matches, hasLength(1));
      expect(matches.single.id, 2);
      expect(matches.single.reportType, 'found');
    });

    test('klaim yang disetujui mengubah status laporan menjadi claimed', () async {
      await service.submitClaim(2, 'Ada goresan kecil pada bagian belakang KTM.');
      final claims = await service.fetchClaims(2);

      expect(claims, hasLength(1));
      expect(claims.single.status, 'pending');

      await service.verifyClaim(claims.single.id, 'approved');
      final report = await service.fetchDetail(2);

      expect(report.status, 'claimed');
      expect((await service.fetchClaims(2)).single.status, 'approved');
    });
  });
}
