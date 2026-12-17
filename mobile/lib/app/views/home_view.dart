import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shimmer/shimmer.dart';

import '../controllers/auth_controller.dart';
import '../models/report_model.dart';
import '../routes/app_routes.dart';
import '../services/api_service.dart';
import '../services/background_service.dart';
import '../services/notification_service.dart';
import '../services/report_service.dart';
import 'widgets/error_view.dart';
import 'widgets/report_card.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final ReportService _service = Get.find<ReportService>();
  final AuthController _auth = Get.find<AuthController>();
  final TextEditingController _searchController = TextEditingController();

  late Future<List<ReportModel>> _futureReports;
  Timer? _searchDebounce;
  String? _selectedType;
  String? _selectedCategory;
  String? _selectedStatus;

  @override
  void initState() {
    super.initState();
    _futureReports = _loadReports();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initializeNotifications());
  }

  Future<void> _initializeNotifications() async {
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS)) {
      return;
    }
    try {
      await NotificationService.instance.initialize();
    } catch (error) {
      debugPrint('Inisialisasi notifikasi dilewati: $error');
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      try {
        await BackgroundService.instance.initializeAndSchedule(
          token: Get.find<ApiService>().token,
        );
      } catch (error) {
        debugPrint('Penjadwalan pemeriksaan kecocokan dilewati: $error');
      }
    }
  }

  Future<void> _confirmAndLogout() async {
    final confirmed = await Get.dialog<bool>(
          AlertDialog(
            title: const Text('Keluar dari akun?'),
            content: const Text('Anda perlu login kembali untuk membuat laporan atau mengajukan klaim.'),
            actions: [
              TextButton(
                onPressed: () => Get.back(result: false),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: () => Get.back(result: true),
                child: const Text('Keluar'),
              ),
            ],
          ),
        ) ??
        false;
    if (!confirmed) return;

    try {
      await BackgroundService.instance.cancelAndClearSession();
    } catch (error) {
      debugPrint('Pembersihan sesi background dilewati: $error');
    }
    await _auth.logout();
  }

  Future<List<ReportModel>> _loadReports() {
    return _service.fetchReports(
      type: _selectedType,
      category: _selectedCategory,
      status: _selectedStatus,
      query: _searchController.text,
    );
  }

  void _applyFilters() {
    setState(() {
      _futureReports = _loadReports();
    });
  }

  void _onSearchChanged(String _) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), _applyFilters);
  }

  Future<void> _refresh() async {
    final future = _loadReports();
    setState(() {
      _futureReports = future;
    });
    try {
      await future;
    } catch (_) {
      // FutureBuilder menampilkan state error. RefreshIndicator tetap ditutup normal.
    }
  }

  void _clearFilters() {
    _searchDebounce?.cancel();
    _searchController.clear();
    setState(() {
      _selectedType = null;
      _selectedCategory = null;
      _selectedStatus = null;
      _futureReports = _loadReports();
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('LostNFound'),
        actions: [
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(LucideIcons.logOut),
            onPressed: _confirmAndLogout,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final created = await Get.toNamed(AppRoutes.reportForm);
          if (created == true && mounted) _applyFilters();
        },
        icon: const Icon(LucideIcons.scanLine),
        label: const Text('Buat Laporan'),
      ),
      body: Column(
        children: [
          _buildUserBanner(context),
          _buildSearchAndFilters(context),
          Expanded(
            child: FutureBuilder<List<ReportModel>>(
              future: _futureReports,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const _ReportsSkeletonList();
                }
                if (snapshot.hasError) {
                  return RefreshIndicator(
                    onRefresh: _refresh,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        const SizedBox(height: 60),
                        SizedBox(
                          height: 280,
                          child: ErrorView(
                            message: snapshot.error.toString(),
                            onRetry: _applyFilters,
                          ),
                        ),
                      ],
                    ),
                  );
                }
                final items = snapshot.data ?? const <ReportModel>[];
                if (items.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: _refresh,
                    child: _EmptyReportsView(
                      hasFilter: _hasActiveFilter,
                      onReset: _clearFilters,
                    ),
                  );
                }
                return RefreshIndicator(
                  onRefresh: _refresh,
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 100),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final report = items[index];
                      return ReportCard(
                        report: report,
                        onTap: () async {
                          await Get.toNamed(
                            AppRoutes.detail,
                            arguments: report,
                          );
                          if (mounted) _applyFilters();
                        },
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserBanner(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Obx(() {
      final user = _auth.currentUser.value;
      if (user == null) return const SizedBox.shrink();
      final isAdmin = user.role == 'admin';
      return Container(
        width: double.infinity,
        color: scheme.primaryContainer.withValues(alpha: 0.45),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Icon(
              isAdmin ? LucideIcons.shieldCheck : LucideIcons.circleUserRound,
              size: 18,
              color: scheme.primary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                user.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: isAdmin ? scheme.tertiaryContainer : scheme.secondaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                isAdmin ? 'Admin' : 'Mahasiswa',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isAdmin
                          ? scheme.onTertiaryContainer
                          : scheme.onSecondaryContainer,
                    ),
              ),
            ),
          ],
        ),
      );
    });
  }

  bool get _hasActiveFilter =>
      _searchController.text.trim().isNotEmpty ||
      _selectedType != null ||
      _selectedCategory != null ||
      _selectedStatus != null;

  Widget _buildSearchAndFilters(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _searchController,
            builder: (context, value, _) => TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) {
                _searchDebounce?.cancel();
                _applyFilters();
              },
              decoration: InputDecoration(
                hintText: 'Cari judul, lokasi, NIM, atau kata kunci...',
                prefixIcon: const Icon(LucideIcons.search),
                suffixIcon: value.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Hapus pencarian',
                        onPressed: () {
                          _searchDebounce?.cancel();
                          _searchController.clear();
                          _applyFilters();
                        },
                        icon: const Icon(LucideIcons.x),
                      ),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _typeChip('Semua', null),
                const SizedBox(width: 8),
                _typeChip('Hilang', 'lost'),
                const SizedBox(width: 8),
                _typeChip('Ditemukan', 'found'),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String?>(
                  key: ValueKey('cat_$_selectedCategory'),
                  initialValue: _selectedCategory,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Kategori',
                    prefixIcon: Icon(LucideIcons.tag, size: 18),
                    isDense: true,
                  ),
                  items: const [
                    DropdownMenuItem<String?>(value: null, child: Text('Semua kategori')),
                    DropdownMenuItem<String?>(value: 'identitas', child: Text('Identitas')),
                    DropdownMenuItem<String?>(value: 'elektronik', child: Text('Elektronik')),
                    DropdownMenuItem<String?>(value: 'buku_dokumen', child: Text('Buku & Dokumen')),
                    DropdownMenuItem<String?>(value: 'aksesoris', child: Text('Aksesoris')),
                    DropdownMenuItem<String?>(value: 'lainnya', child: Text('Lainnya')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedCategory = value;
                      _futureReports = _loadReports();
                    });
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButtonFormField<String?>(
                  key: ValueKey('status_$_selectedStatus'),
                  initialValue: _selectedStatus,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Status',
                    prefixIcon: Icon(LucideIcons.flag, size: 18),
                    isDense: true,
                  ),
                  items: const [
                    DropdownMenuItem<String?>(value: null, child: Text('Semua status')),
                    DropdownMenuItem<String?>(value: 'open', child: Text('Aktif')),
                    DropdownMenuItem<String?>(value: 'matched', child: Text('Cocok')),
                    DropdownMenuItem<String?>(value: 'claimed', child: Text('Diklaim')),
                    DropdownMenuItem<String?>(value: 'closed', child: Text('Ditutup')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedStatus = value;
                      _futureReports = _loadReports();
                    });
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _typeChip(String label, String? value) {
    final selected = _selectedType == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) {
        setState(() {
          _selectedType = value;
          _futureReports = _loadReports();
        });
      },
    );
  }
}

class _ReportsSkeletonList extends StatelessWidget {
  const _ReportsSkeletonList();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Shimmer.fromColors(
      baseColor: scheme.surfaceContainerHighest,
      highlightColor: scheme.surfaceContainerLow,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 100),
        itemCount: 4,
        itemBuilder: (context, index) => Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 88,
                  height: 96,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(height: 16, width: 130, color: Colors.white),
                      const SizedBox(height: 10),
                      Container(height: 18, width: double.infinity, color: Colors.white),
                      const SizedBox(height: 8),
                      Container(height: 12, width: 160, color: Colors.white),
                      const SizedBox(height: 6),
                      Container(height: 12, width: 120, color: Colors.white),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyReportsView extends StatelessWidget {
  const _EmptyReportsView({required this.hasFilter, required this.onReset});

  final bool hasFilter;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 90),
        Icon(
          LucideIcons.searchX,
          size: 64,
          color: Theme.of(context).colorScheme.outline,
        ),
        const SizedBox(height: 12),
        Text(
          hasFilter ? 'Laporan tidak ditemukan' : 'Belum ada laporan',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 6),
        Text(
          hasFilter
              ? 'Coba ubah kata kunci atau filter pencarian.'
              : 'Laporan kehilangan dan barang temuan akan tampil di sini.',
          textAlign: TextAlign.center,
        ),
        if (hasFilter) ...[
          const SizedBox(height: 14),
          Center(child: TextButton(onPressed: onReset, child: const Text('Hapus filter'))),
        ],
      ],
    );
  }
}
