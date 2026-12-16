import '../config/env.dart';

class ReportModel {
  const ReportModel({
    required this.id,
    required this.userId,
    required this.reportType,
    required this.title,
    required this.category,
    this.description,
    required this.location,
    required this.eventDate,
    this.imageUrl,
    this.ocrRawText,
    this.extractedNim,
    this.extractedOwnerName,
    this.keywords,
    required this.status,
    this.reporterName,
    this.reporterPhone,
    this.matchScore,
  });

  final int id;
  final int userId;
  final String reportType;
  final String title;
  final String category;
  final String? description;
  final String location;
  final String eventDate;
  final String? imageUrl;
  final String? ocrRawText;
  final String? extractedNim;
  final String? extractedOwnerName;
  final String? keywords;
  final String status;
  final String? reporterName;
  final String? reporterPhone;
  final int? matchScore;

  String? get fullImageUrl {
    if (imageUrl == null || imageUrl!.isEmpty) return null;
    if (imageUrl!.startsWith('http')) return imageUrl;
    return '${Env.serverOrigin}/${imageUrl!.replaceFirst(RegExp(r'^/'), '')}';
  }

  factory ReportModel.fromJson(Map<String, dynamic> json) => ReportModel(
        id: int.parse(json['id'].toString()),
        userId: int.parse(json['user_id'].toString()),
        reportType: json['report_type'] as String? ?? 'found',
        title: json['title'] as String? ?? '',
        category: json['category'] as String? ?? 'lainnya',
        description: json['description'] as String?,
        location: json['location'] as String? ?? '',
        eventDate: json['event_date'] as String? ?? '',
        imageUrl: json['image_url'] as String?,
        ocrRawText: json['ocr_raw_text'] as String?,
        extractedNim: json['extracted_nim'] as String?,
        extractedOwnerName: json['extracted_owner_name'] as String?,
        keywords: json['keywords'] as String?,
        status: json['status'] as String? ?? 'open',
        reporterName: json['reporter_name'] as String?,
        reporterPhone: json['reporter_phone'] as String?,
        matchScore: json['match_score'] != null
            ? int.tryParse(json['match_score'].toString())
            : null,
      );
}

class ClaimModel {
  const ClaimModel({
    required this.id,
    required this.reportId,
    required this.claimerId,
    required this.proofDescription,
    required this.status,
    this.claimerName,
    this.claimerNim,
    this.claimerPhone,
  });

  final int id;
  final int reportId;
  final int claimerId;
  final String proofDescription;
  final String status;
  final String? claimerName;
  final String? claimerNim;
  final String? claimerPhone;

  factory ClaimModel.fromJson(Map<String, dynamic> json) => ClaimModel(
        id: int.parse(json['id'].toString()),
        reportId: int.parse(json['report_id'].toString()),
        claimerId: int.parse(json['claimer_id'].toString()),
        proofDescription: json['proof_description'] as String? ?? '',
        status: json['status'] as String? ?? 'pending',
        claimerName: json['claimer_name'] as String?,
        claimerNim: json['claimer_nim'] as String?,
        claimerPhone: json['claimer_phone'] as String?,
      );
}
