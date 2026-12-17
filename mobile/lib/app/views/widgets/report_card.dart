import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shimmer/shimmer.dart';

import '../../models/report_model.dart';

class ReportCard extends StatelessWidget {
  const ReportCard({super.key, required this.report, required this.onTap});

  final ReportModel report;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isLost = report.reportType == 'lost';
    final colorScheme = Theme.of(context).colorScheme;
    final typeColor = isLost ? colorScheme.error : colorScheme.primary;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ReportThumbnail(imageUrl: report.fullImageUrl),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _SmallLabel(
                          text: isLost ? 'BARANG HILANG' : 'BARANG DITEMUKAN',
                          color: typeColor,
                        ),
                        _SmallLabel(
                          text: _statusLabel(report.status),
                          color: _statusColor(report.status, colorScheme),
                        ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Text(
                      report.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 6),
                    _InfoLine(icon: Icons.category_outlined, text: _categoryLabel(report.category)),
                    const SizedBox(height: 4),
                    _InfoLine(icon: Icons.location_on_outlined, text: report.location),
                    if (report.eventDate.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      _InfoLine(icon: Icons.calendar_today_outlined, text: _formatDate(report.eventDate)),
                    ],
                    if (report.reporterName?.isNotEmpty == true) ...[
                      const SizedBox(height: 4),
                      _InfoLine(icon: Icons.person_outline, text: report.reporterName!),
                    ],
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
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
        return 'Diklaim';
      case 'closed':
        return 'Ditutup';
      default:
        return 'Aktif';
    }
  }

  Color _statusColor(String status, ColorScheme scheme) {
    switch (status) {
      case 'claimed':
        return Colors.teal;
      case 'closed':
        return scheme.outline;
      case 'matched':
        return Colors.indigo;
      default:
        return Colors.green;
    }
  }

  String _formatDate(String value) {
    try {
      final date = DateTime.parse(value).toLocal();
      return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    } catch (_) {
      return value;
    }
  }
}

class _ReportThumbnail extends StatelessWidget {
  const _ReportThumbnail({this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final shimmerPlaceholder = Shimmer.fromColors(
      baseColor: colorScheme.surfaceContainerHighest,
      highlightColor: colorScheme.surfaceContainerLow,
      child: Container(
        width: 88,
        height: 96,
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
    final placeholder = Container(
      width: 88,
      height: 96,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Icon(LucideIcons.package, size: 30),
    );
    if (imageUrl == null || imageUrl!.isEmpty) return placeholder;
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: CachedNetworkImage(
        imageUrl: imageUrl!,
        width: 88,
        height: 96,
        fit: BoxFit.cover,
        placeholder: (_, _) => shimmerPlaceholder,
        errorWidget: (_, _, _) => placeholder,
      ),
    );
  }
}

class _SmallLabel extends StatelessWidget {
  const _SmallLabel({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
        child: Text(
          text,
          style: TextStyle(
            color: color,
            fontSize: 9,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.3,
          ),
        ),
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Theme.of(context).colorScheme.secondary),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}
