import 'package:get/get.dart';

import '../models/report_model.dart';
import '../models/user_model.dart';
import '../services/report_service.dart';
import 'auth_controller.dart';

class DetailController extends GetxController {
  DetailController({
    required ReportModel initial,
    required this.service,
    required this.auth,
  }) : report = initial.obs;

  final ReportService service;
  final AuthController auth;
  final Rx<ReportModel> report;

  final matches = <ReportModel>[].obs;
  final claims = <ClaimModel>[].obs;
  final isLoadingMatches = false.obs;
  final isLoadingClaims = false.obs;
  final isSubmittingClaim = false.obs;
  final hasPendingClaim = false.obs;
  final isUpdating = false.obs;
  final isDeleting = false.obs;

  UserModel? get currentUser => auth.currentUser.value;

  bool get isAdmin => currentUser?.role == 'admin';

  bool get isOwner => currentUser?.id == report.value.userId;

  bool get canManage => isAdmin || isOwner;

  bool get canSubmitClaim =>
      currentUser != null &&
      report.value.reportType == 'found' &&
      !isOwner &&
      !isAdmin &&
      !hasPendingClaim.value &&
      ['open', 'matched'].contains(report.value.status);

  @override
  void onInit() {
    super.onInit();
    refreshDetail();
  }

  Future<void> refreshDetail() async {
    try {
      final updated = await service.fetchDetail(report.value.id);
      report.value = updated;
      await loadMatches();
      if (canManage) await loadClaims();
    } catch (error) {
      _showError(error, title: 'Gagal memuat detail');
    }
  }

  Future<void> loadMatches() async {
    isLoadingMatches.value = true;
    try {
      matches.assignAll(await service.fetchMatches(report.value.id));
    } catch (error) {
      matches.clear();
      _showError(error, title: 'Kandidat kecocokan gagal dimuat');
    } finally {
      isLoadingMatches.value = false;
    }
  }

  Future<void> loadClaims() async {
    if (!canManage) return;
    isLoadingClaims.value = true;
    try {
      claims.assignAll(await service.fetchClaims(report.value.id));
    } catch (error) {
      claims.clear();
      _showError(error, title: 'Daftar klaim gagal dimuat');
    } finally {
      isLoadingClaims.value = false;
    }
  }

  Future<bool> submitClaim(String proof) async {
    if (isSubmittingClaim.value) return false;
    final normalizedProof = proof.trim();
    if (normalizedProof.length < 10) {
      Get.snackbar('Bukti belum cukup', 'Jelaskan bukti kepemilikan minimal 10 karakter.');
      return false;
    }
    if (!canSubmitClaim) {
      Get.snackbar('Tidak dapat mengajukan klaim', 'Laporan ini tidak menerima pengajuan klaim.');
      return false;
    }

    isSubmittingClaim.value = true;
    try {
      await service.submitClaim(report.value.id, normalizedProof);
      hasPendingClaim.value = true;
      Get.snackbar('Berhasil', 'Pengajuan klaim berhasil dikirim.');
      return true;
    } catch (error) {
      _showError(error, title: 'Pengajuan klaim gagal');
      return false;
    } finally {
      isSubmittingClaim.value = false;
    }
  }

  Future<bool> verifyClaim(int claimId, String status) async {
    if (!canManage) {
      Get.snackbar('Akses ditolak', 'Hanya pemilik laporan atau admin yang dapat memverifikasi klaim.');
      return false;
    }
    if (!['approved', 'rejected'].contains(status)) return false;

    isUpdating.value = true;
    try {
      await service.verifyClaim(claimId, status);
      await refreshAfterMutation();
      Get.snackbar(
        'Berhasil',
        status == 'approved' ? 'Klaim disetujui.' : 'Klaim ditolak.',
      );
      return true;
    } catch (error) {
      _showError(error, title: 'Verifikasi klaim gagal');
      return false;
    } finally {
      isUpdating.value = false;
    }
  }

  Future<bool> updateStatus(String status) async {
    if (!canManage) {
      Get.snackbar('Akses ditolak', 'Anda tidak memiliki izin untuk mengubah status.');
      return false;
    }

    isUpdating.value = true;
    try {
      report.value = await service.updateStatus(report.value.id, status);
      Get.snackbar('Berhasil', 'Status laporan diperbarui.');
      return true;
    } catch (error) {
      _showError(error, title: 'Gagal memperbarui status');
      return false;
    } finally {
      isUpdating.value = false;
    }
  }

  Future<bool> deleteReport() async {
    if (!canManage) {
      Get.snackbar('Akses ditolak', 'Anda tidak memiliki izin untuk menghapus laporan.');
      return false;
    }

    isDeleting.value = true;
    try {
      await service.deleteReport(report.value.id);
      Get.snackbar('Berhasil', 'Laporan berhasil dihapus.');
      return true;
    } catch (error) {
      _showError(error, title: 'Gagal menghapus laporan');
      return false;
    } finally {
      isDeleting.value = false;
    }
  }

  Future<void> refreshAfterMutation() async {
    await refreshDetail();
  }

  void _showError(Object error, {String title = 'Terjadi kesalahan'}) {
    final message = error.toString().replaceFirst('Exception: ', '').trim();
    Get.snackbar(
      title,
      message.isEmpty ? 'Silakan coba lagi.' : message,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 4),
    );
  }
}
