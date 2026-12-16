import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../controllers/detail_controller.dart';
import '../models/report_model.dart';
import '../services/report_service.dart';

class DetailView extends GetView<DetailController> {
  const DetailView({super.key, this.controllerTag});

  final String? controllerTag;

  @override
  String? get tag => controllerTag;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Laporan'),
        actions: [
          Obx(() {
            if (!controller.canManage) return const SizedBox.shrink();
            return PopupMenuButton<String>(
              onSelected: _handleMenuAction,
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'open', child: Text('Tandai aktif')),
                PopupMenuItem(value: 'matched', child: Text('Tandai cocok')),
                PopupMenuItem(value: 'closed', child: Text('Tutup laporan')),
                PopupMenuDivider(),
                PopupMenuItem(
                  value: 'delete',
                  child: Text('Hapus laporan', style: TextStyle(color: Colors.red)),
                ),
              ],
            );
          }),
        ],
      ),
      body: Obx(() {
        final report = controller.report.value;
        return RefreshIndicator(
          onRefresh: controller.refreshDetail,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              _buildMainInformation(context, report),
              const SizedBox(height: 16),
              if (controller.canManage) _buildOcrInformation(context, report),
              const SizedBox(height: 16),
              _buildMatchesSection(context),
              const SizedBox(height: 16),
              _buildClaimSection(context, report),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildMainInformation(BuildContext context, ReportModel report) {
    final isLost = report.reportType == 'lost';
    final color = isLost ? Theme.of(context).colorScheme.error : Theme.of(context).colorScheme.primary;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (report.fullImageUrl != null)
            CachedNetworkImage(
              imageUrl: report.fullImageUrl!,
              width: double.infinity,
              height: 210,
              fit: BoxFit.cover,
              placeholder: (_, __) => const SizedBox(
                height: 160,
                child: Center(child: CircularProgressIndicator()),
              ),
              errorWidget: (_, __, ___) => const SizedBox(
                height: 120,
                child: Center(child: Icon(Icons.broken_image_outlined, size: 42)),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Chip(
                      label: Text(isLost ? 'BARANG HILANG' : 'BARANG DITEMUKAN'),
                      labelStyle: TextStyle(color: color, fontWeight: FontWeight.bold),
                      backgroundColor: color.withValues(alpha: 0.10),
                      side: BorderSide.none,
                    ),
                    Chip(label: Text(_statusLabel(report.status))),
                  ],
                ),
                const SizedBox(height: 8),
                Text(report.title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 14),
                _DetailLine(icon: Icons.category_outlined, label: 'Kategori', value: _categoryLabel(report.category)),
                _DetailLine(icon: Icons.location_on_outlined, label: 'Lokasi', value: report.location),
                _DetailLine(icon: Icons.calendar_month_outlined, label: 'Waktu kejadian', value: _formatDate(report.eventDate)),
                _DetailLine(icon: Icons.person_outline, label: 'Dilaporkan oleh', value: report.reporterName ?? 'Tidak diketahui'),
                if (report.description?.isNotEmpty == true) ...[
                  const Divider(height: 24),
                  Text('Deskripsi', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text(report.description!),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOcrInformation(BuildContext context, ReportModel report) {
    final hasOcrData = (report.extractedNim?.isNotEmpty ?? false) ||
        (report.extractedOwnerName?.isNotEmpty ?? false) ||
        (report.keywords?.isNotEmpty ?? false) ||
        (report.ocrRawText?.isNotEmpty ?? false);
    if (!hasOcrData) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Informasi hasil pemindaian', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            if (report.extractedNim?.isNotEmpty == true)
              _DetailLine(icon: Icons.badge_outlined, label: 'NIM terdeteksi', value: report.extractedNim!),
            if (report.extractedOwnerName?.isNotEmpty == true)
              _DetailLine(icon: Icons.person_search_outlined, label: 'Nama terdeteksi', value: report.extractedOwnerName!),
            if (report.keywords?.isNotEmpty == true)
              _DetailLine(icon: Icons.key_outlined, label: 'Kata kunci', value: report.keywords!),
            if (report.ocrRawText?.isNotEmpty == true)
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: const Text('Teks OCR mentah'),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: SelectableText(report.ocrRawText!),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMatchesSection(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.compare_arrows),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('Kandidat Auto-Match', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                ),
                IconButton(
                  tooltip: 'Muat ulang kecocokan',
                  onPressed: controller.loadMatches,
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
            Obx(() {
              if (controller.isLoadingMatches.value) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (controller.matches.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text('Belum ada laporan lain yang cocok.'),
                );
              }
              return Column(
                children: controller.matches.map((match) => _MatchTile(report: match)).toList(),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildClaimSection(BuildContext context, ReportModel report) {
    return Obx(() {
      if (controller.hasPendingClaim.value) {
        return const Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Text('Pengajuan klaim Anda sudah dikirim dan sedang menunggu verifikasi.'),
          ),
        );
      }

      if (controller.canSubmitClaim) {
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Merasa ini barang milik Anda?', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                const Text('Ajukan klaim dengan menjelaskan bukti kepemilikan. Pemilik laporan akan memeriksa pengajuan Anda.'),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: controller.isSubmittingClaim.value ? null : _showClaimDialog,
                    icon: controller.isSubmittingClaim.value
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.assignment_turned_in_outlined),
                    label: const Text('Ajukan Klaim'),
                  ),
                ),
              ],
            ),
          ),
        );
      }

      if (!controller.canManage) return const SizedBox.shrink();

      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Pengajuan Klaim', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              if (controller.isLoadingClaims.value)
                const Center(child: CircularProgressIndicator())
              else if (controller.claims.isEmpty)
                const Text('Belum ada pengajuan klaim untuk laporan ini.')
              else
                ...controller.claims.map((claim) => _ClaimTile(
                      claim: claim,
                      busy: controller.isUpdating.value,
                      onApprove: () => controller.verifyClaim(claim.id, 'approved'),
                      onReject: () => controller.verifyClaim(claim.id, 'rejected'),
                    )),
              const SizedBox(height: 8),
              Text('Pemilik laporan: ${report.reporterName ?? '-'}', style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      );
    });
  }

  Future<void> _showClaimDialog() async {
    final submitted = await Get.dialog<bool>(
          _ClaimDialog(onSubmit: controller.submitClaim),
        ) ??
        false;
    if (submitted) await controller.refreshAfterMutation();
  }

  Future<void> _handleMenuAction(String action) async {
    if (action == 'delete') {
      final confirmed = await Get.dialog<bool>(
            AlertDialog(
              title: const Text('Hapus laporan?'),
              content: const Text('Laporan yang dihapus tidak dapat dikembalikan.'),
              actions: [
                TextButton(onPressed: () => Get.back(result: false), child: const Text('Batal')),
                FilledButton.tonal(
                  onPressed: () => Get.back(result: true),
                  child: const Text('Hapus'),
                ),
              ],
            ),
          ) ??
          false;
      if (confirmed && await controller.deleteReport()) Get.back();
      return;
    }
    await controller.updateStatus(action);
  }

  String _categoryLabel(String category) {
    switch (category) {
      case 'identitas':
        return 'Identitas';
      case 'elektronik':
        return 'Elektronik';
      case 'buku_dokumen':
        return 'Buku & Dokumen';
      case 'aksesoris':
        return 'Aksesoris';
      default:
        return 'Lainnya';
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'matched':
        return 'Cocok';
      case 'claimed':
        return 'Sudah diklaim';
      case 'closed':
        return 'Ditutup';
      default:
        return 'Aktif';
    }
  }

  String _formatDate(String value) {
    if (value.isEmpty) return '-';
    try {
      final date = DateTime.parse(value).toLocal();
      return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return value;
    }
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 19, color: Theme.of(context).colorScheme.secondary),
          const SizedBox(width: 10),
          SizedBox(
            width: 112,
            child: Text(label, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ),
          const Text(': '),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

class _MatchTile extends StatelessWidget {
  const _MatchTile({required this.report});

  final ReportModel report;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        child: Icon(report.reportType == 'lost' ? Icons.search : Icons.inventory_2_outlined),
      ),
      title: Text(report.title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Text('${report.location}\nSkor kecocokan: ${report.matchScore ?? 0}%'),
      isThreeLine: true,
      trailing: const Icon(Icons.chevron_right),
      onTap: () {
        final uniqueTag =
            'match_${report.id}_${DateTime.now().microsecondsSinceEpoch}';
        Get.put<DetailController>(
          DetailController(
            initial: report,
            service: Get.find<ReportService>(),
            auth: Get.find<AuthController>(),
          ),
          tag: uniqueTag,
        );
        Get.to(
          () => DetailView(controllerTag: uniqueTag),
          preventDuplicates: false,
        )?.whenComplete(() {
          if (Get.isRegistered<DetailController>(tag: uniqueTag)) {
            Get.delete<DetailController>(tag: uniqueTag, force: true);
          }
        });
      },
    );
  }
}

class _ClaimTile extends StatelessWidget {
  const _ClaimTile({
    required this.claim,
    required this.busy,
    required this.onApprove,
    required this.onReject,
  });

  final ClaimModel claim;
  final bool busy;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final isPending = claim.status == 'pending';
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(claim.claimerName ?? 'Pengklaim', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
          if (claim.claimerNim?.isNotEmpty == true) Text('NIM: ${claim.claimerNim}'),
          const SizedBox(height: 7),
          Text(claim.proofDescription),
          const SizedBox(height: 8),
          Text('Status: ${_claimStatusLabel(claim.status)}', style: Theme.of(context).textTheme.bodySmall),
          if (isPending) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: busy ? null : onReject,
                  icon: const Icon(Icons.close, size: 16),
                  label: const Text('Tolak'),
                ),
                FilledButton.icon(
                  onPressed: busy ? null : onApprove,
                  icon: const Icon(Icons.check, size: 16),
                  label: const Text('Setujui'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  String _claimStatusLabel(String status) {
    switch (status) {
      case 'approved':
        return 'Disetujui';
      case 'rejected':
        return 'Ditolak';
      default:
        return 'Menunggu verifikasi';
    }
  }
}

class _ClaimDialog extends StatefulWidget {
  const _ClaimDialog({required this.onSubmit});

  final Future<bool> Function(String proof) onSubmit;

  @override
  State<_ClaimDialog> createState() => _ClaimDialogState();
}

class _ClaimDialogState extends State<_ClaimDialog> {
  final _textController = TextEditingController();

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Ajukan Klaim Barang'),
      content: TextField(
        controller: _textController,
        minLines: 3,
        maxLines: 5,
        maxLength: 1000,
        decoration: const InputDecoration(
          labelText: 'Bukti kepemilikan',
          hintText: 'Contoh: Sebutkan ciri khusus barang atau informasi yang hanya diketahui pemilik.',
          border: OutlineInputBorder(),
          alignLabelWithHint: true,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(result: false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () async {
            final success = await widget.onSubmit(_textController.text);
            if (success && mounted) Get.back(result: true);
          },
          child: const Text('Kirim Klaim'),
        ),
      ],
    );
  }
}
