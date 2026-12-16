import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../models/report_model.dart';
import '../routes/app_routes.dart';
import '../services/report_service.dart';

/// TODO(Anggota 3): Lengkapi pencarian, filter, ErrorView + Coba Lagi, dan RefreshIndicator.
class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final _service = Get.find<ReportService>();
  final _auth = Get.find<AuthController>();
  late Future<List<ReportModel>> _futureReports;

  @override
  void initState() {
    super.initState();
    _futureReports = _service.fetchReports();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('LostNFound'),
        actions: [
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout),
            onPressed: _auth.logout,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.toNamed(AppRoutes.reportForm),
        icon: const Icon(Icons.add_a_photo_outlined),
        label: const Text('Buat Laporan'),
      ),
      body: FutureBuilder<List<ReportModel>>(
        future: _futureReports,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text(snapshot.error.toString()));
          }
          final items = snapshot.data ?? [];
          if (items.isEmpty) {
            return const Center(child: Text('Belum ada laporan.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            itemBuilder: (_, i) {
              final r = items[i];
              return Card(
                child: ListTile(
                  title: Text(r.title),
                  subtitle: Text('${r.reportType.toUpperCase()} • ${r.location}'),
                  onTap: () => Get.toNamed(AppRoutes.detail, arguments: r),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
