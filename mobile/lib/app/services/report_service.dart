import '../models/report_model.dart';

abstract class ReportService {
  Future<List<ReportModel>> fetchReports({
    String? type,
    String? category,
    String? query,
  });
  Future<ReportModel> fetchDetail(int id);
  Future<List<ReportModel>> fetchMatches(int id);
  Future<ReportModel> updateStatus(int id, String status);
  Future<void> deleteReport(int id);
  Future<void> submitClaim(int reportId, String proof);
  Future<List<ClaimModel>> fetchClaims(int reportId);
  Future<void> verifyClaim(int claimId, String status);
}

/// Fake sementara agar Anggota 3 bisa membangun HomeView, DetailView, dan Claim UI
/// secara paralel tanpa menunggu Backend CI4 selesai.
class FakeReportService implements ReportService {
  final List<ReportModel> _items = [
    const ReportModel(
      id: 1,
      userId: 1,
      reportType: 'lost',
      title: 'KTM Hilang - Budi Dev',
      category: 'identitas',
      description: 'Tercecer di sekitar Gedung Fasilkom Lt. 2.',
      location: 'Gedung Fasilkom Lt. 2',
      eventDate: '2026-12-16 10:00:00',
      extractedNim: '2311016210001',
      extractedOwnerName: 'Budi Dev',
      keywords: 'ktm,2311016210001,budi,fasilkom',
      status: 'open',
      reporterName: 'Budi Dev',
    ),
    const ReportModel(
      id: 2,
      userId: 2,
      reportType: 'found',
      title: 'Ditemukan KTM NIM 2311016210001',
      category: 'identitas',
      description: 'Ditemukan di meja baca Perpustakaan Pusat.',
      location: 'Perpustakaan Pusat Lt. 1',
      eventDate: '2026-12-16 11:30:00',
      extractedNim: '2311016210001',
      extractedOwnerName: 'Budi Dev',
      keywords: 'ktm,2311016210001,budi,perpustakaan',
      status: 'open',
      reporterName: 'Petugas Kampus',
    ),
  ];

  @override
  Future<List<ReportModel>> fetchReports({
    String? type,
    String? category,
    String? query,
  }) async {
    return _items.where((r) {
      if (type != null && type.isNotEmpty && r.reportType != type) return false;
      if (category != null && category.isNotEmpty && r.category != category) {
        return false;
      }
      if (query != null && query.trim().isNotEmpty) {
        final q = query.toLowerCase();
        return r.title.toLowerCase().contains(q) ||
            (r.extractedNim?.toLowerCase().contains(q) ?? false);
      }
      return true;
    }).toList();
  }

  @override
  Future<ReportModel> fetchDetail(int id) async =>
      _items.firstWhere((r) => r.id == id);

  @override
  Future<List<ReportModel>> fetchMatches(int id) async {
    final current = await fetchDetail(id);
    return _items
        .where((r) => r.id != id && r.reportType != current.reportType)
        .toList();
  }

  @override
  Future<ReportModel> updateStatus(int id, String status) async =>
      fetchDetail(id);

  @override
  Future<void> deleteReport(int id) async =>
      _items.removeWhere((r) => r.id == id);

  @override
  Future<void> submitClaim(int reportId, String proof) async {}

  @override
  Future<List<ClaimModel>> fetchClaims(int reportId) async => const [];

  @override
  Future<void> verifyClaim(int claimId, String status) async {}
}

// TODO(Anggota 3): Buat HttpReportService implements ReportService memakai ApiService.
