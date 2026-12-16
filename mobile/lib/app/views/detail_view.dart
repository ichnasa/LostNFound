import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/detail_controller.dart';

/// TODO(Anggota 3): Bangun UI Detail, hasil olahan OCR, kandidat Auto-Match, dan Klaim.
class DetailView extends GetView<DetailController> {
  const DetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Laporan')),
      body: Obx(
        () => Padding(
          padding: const EdgeInsets.all(16),
          child: Text('TODO(Anggota 3): Detail ${controller.report.value.title}'),
        ),
      ),
    );
  }
}
