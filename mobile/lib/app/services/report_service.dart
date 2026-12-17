import '../models/report_model.dart';
import 'api_exception.dart';
import 'api_service.dart';

abstract class ReportService {
  Future<List<ReportModel>> fetchReports({
    String? type,
    String? category,
    String? status,
    String? query,
    int page = 1,
    int perPage = 20,
  });

  Future<ReportModel> fetchDetail(int id);
  Future<List<ReportModel>> fetchMatches(int id);
  Future<ReportModel> updateStatus(int id, String status);
  Future<ReportModel> updateReport(
    int id, {
    required String title,
    required String category,
    required String location,
    String? description,
  });
  Future<void> deleteReport(int id);
  Future<void> submitClaim(int reportId, String proof);
  Future<List<ClaimModel>> fetchClaims(int reportId);
  Future<void> verifyClaim(int claimId, String status);
}

/// Implementasi ReportService yang terhubung ke REST API CodeIgniter 4.
class HttpReportService implements ReportService {
  HttpReportService({required this.api});

  final ApiService api;

  Map<String, dynamic> _requireSuccess(Map<String, dynamic> body) {
    if (body['success'] == false) {
      throw ApiException(body['message']?.toString() ?? 'Permintaan gagal.');
    }
    return body;
  }

  dynamic _data(Map<String, dynamic> body) => _requireSuccess(body)['data'];

  List<Map<String, dynamic>> _asMapList(dynamic value) {
    if (value is! List) return const [];
    return value
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map) return Map<String, dynamic>.from(value);
    throw ApiException('Data laporan dari server tidak sesuai format.');
  }

  @override
  Future<List<ReportModel>> fetchReports({
    String? type,
    String? category,
    String? status,
    String? query,
    int page = 1,
    int perPage = 20,
  }) async {
    final params = <String, dynamic>{
      'page': page,
      'per_page': perPage,
    };
    if (type != null && type.isNotEmpty) params['type'] = type;
    if (category != null && category.isNotEmpty) params['category'] = category;
    if (status != null && status.isNotEmpty) params['status'] = status;
    if (query != null && query.trim().isNotEmpty) params['q'] = query.trim();

    final body = await api.get('/reports', queryParameters: params);
    return _asMapList(_data(body)).map(ReportModel.fromJson).toList();
  }

  @override
  Future<ReportModel> fetchDetail(int id) async {
    final body = await api.get('/reports/$id');
    return ReportModel.fromJson(_asMap(_data(body)));
  }

  @override
  Future<List<ReportModel>> fetchMatches(int id) async {
    final body = await api.get('/reports/$id/matches');
    return _asMapList(_data(body)).map(ReportModel.fromJson).toList();
  }

  @override
  Future<ReportModel> updateStatus(int id, String status) async {
    final body = await api.put('/reports/$id', data: {'status': status});
    return ReportModel.fromJson(_asMap(_data(body)));
  }

  @override
  Future<ReportModel> updateReport(
    int id, {
    required String title,
    required String category,
    required String location,
    String? description,
  }) async {
    final body = await api.put(
      '/reports/$id',
      data: {
        'title': title.trim(),
        'category': category,
        'location': location.trim(),
        'description': description?.trim() ?? '',
      },
    );
    return ReportModel.fromJson(_asMap(_data(body)));
  }

  @override
  Future<void> deleteReport(int id) async {
    final body = await api.delete('/reports/$id');
    _requireSuccess(body);
  }

  @override
  Future<void> submitClaim(int reportId, String proof) async {
    final body = await api.post(
      '/reports/$reportId/claims',
      data: {'proof_description': proof.trim()},
    );
    _requireSuccess(body);
  }

  @override
  Future<List<ClaimModel>> fetchClaims(int reportId) async {
    final body = await api.get('/reports/$reportId/claims');
    return _asMapList(_data(body)).map(ClaimModel.fromJson).toList();
  }

  @override
  Future<void> verifyClaim(int claimId, String status) async {
    final body = await api.put('/claims/$claimId', data: {'status': status});
    _requireSuccess(body);
  }
}

/// Fake service untuk pengembangan UI tanpa backend.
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

  final List<ClaimModel> _claims = [];
  int _nextClaimId = 1;

  @override
  Future<List<ReportModel>> fetchReports({
    String? type,
    String? category,
    String? status,
    String? query,
    int page = 1,
    int perPage = 20,
  }) async {
    final q = query?.trim().toLowerCase() ?? '';
    return _items.where((report) {
      if (type != null && type.isNotEmpty && report.reportType != type) {
        return false;
      }
      if (category != null && category.isNotEmpty && report.category != category) {
        return false;
      }
      if (status != null && status.isNotEmpty && report.status != status) {
        return false;
      }
      if (q.isNotEmpty) {
        final searchable = [
          report.title,
          report.description ?? '',
          report.location,
          report.extractedNim ?? '',
          report.extractedOwnerName ?? '',
          report.keywords ?? '',
        ].join(' ').toLowerCase();
        return searchable.contains(q);
      }
      return true;
    }).toList();
  }

  @override
  Future<ReportModel> fetchDetail(int id) async {
    return _items.firstWhere((report) => report.id == id);
  }

  @override
  Future<List<ReportModel>> fetchMatches(int id) async {
    final current = await fetchDetail(id);
    final opposite = _items.where((report) {
      if (report.id == id || report.reportType == current.reportType) return false;
      if (!['open', 'matched'].contains(report.status)) return false;
      final nimMatches = current.extractedNim != null &&
          current.extractedNim!.isNotEmpty &&
          current.extractedNim == report.extractedNim;
      final categoryMatches = current.category == report.category;
      return nimMatches || categoryMatches;
    }).map((report) => report.copyWith(matchScore: 90)).toList();
    return opposite;
  }

  @override
  Future<ReportModel> updateStatus(int id, String status) async {
    final index = _items.indexWhere((report) => report.id == id);
    if (index < 0) throw Exception('Laporan tidak ditemukan.');
    _items[index] = _items[index].copyWith(status: status);
    return _items[index];
  }

  @override
  Future<ReportModel> updateReport(
    int id, {
    required String title,
    required String category,
    required String location,
    String? description,
  }) async {
    final index = _items.indexWhere((report) => report.id == id);
    if (index < 0) throw Exception('Laporan tidak ditemukan.');
    _items[index] = _items[index].copyWith(
      title: title.trim(),
      category: category,
      location: location.trim(),
      description: description?.trim(),
    );
    return _items[index];
  }

  @override
  Future<void> deleteReport(int id) async {
    _items.removeWhere((report) => report.id == id);
  }

  @override
  Future<void> submitClaim(int reportId, String proof) async {
    final currentUserClaims = _claims.where(
      (claim) => claim.reportId == reportId && claim.claimerId == 1 && claim.status == 'pending',
    );
    if (currentUserClaims.isNotEmpty) {
      throw Exception('Anda sudah mengajukan klaim untuk laporan ini.');
    }
    _claims.add(ClaimModel(
      id: _nextClaimId++,
      reportId: reportId,
      claimerId: 1,
      proofDescription: proof,
      status: 'pending',
      claimerName: 'Budi Dev',
      claimerNim: '2311016210001',
    ));
    final idx = _items.indexWhere((r) => r.id == reportId);
    if (idx >= 0) {
      _items[idx] = _items[idx].copyWith(myClaimStatus: 'pending');
    }
  }

  @override
  Future<List<ClaimModel>> fetchClaims(int reportId) async =>
      _claims.where((claim) => claim.reportId == reportId).toList();

  @override
  Future<void> verifyClaim(int claimId, String status) async {
    final index = _claims.indexWhere((claim) => claim.id == claimId);
    if (index < 0) throw Exception('Pengajuan klaim tidak ditemukan.');
    final old = _claims[index];
    _claims[index] = ClaimModel(
      id: old.id,
      reportId: old.reportId,
      claimerId: old.claimerId,
      proofDescription: old.proofDescription,
      status: status,
      claimerName: old.claimerName,
      claimerNim: old.claimerNim,
      claimerPhone: old.claimerPhone,
      createdAt: old.createdAt,
    );
    if (status == 'approved') {
      await updateStatus(old.reportId, 'claimed');
    }
  }
}
