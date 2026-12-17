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
    this.myClaimStatus,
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
  final String? myClaimStatus;

  String? get fullImageUrl {
    if (imageUrl == null || imageUrl!.trim().isEmpty) return null;
    if (imageUrl!.startsWith('http://') || imageUrl!.startsWith('https://')) {
      return imageUrl;
    }
    final origin = Env.serverOrigin;
    if (origin.isEmpty) return null;
    return '$origin/${imageUrl!.replaceFirst(RegExp(r'^/+'), '')}';
  }

  bool get isLost => reportType == 'lost';
  bool get isFound => reportType == 'found';

  ReportModel copyWith({
    int? id,
    int? userId,
    String? reportType,
    String? title,
    String? category,
    String? description,
    String? location,
    String? eventDate,
    String? imageUrl,
    String? ocrRawText,
    String? extractedNim,
    String? extractedOwnerName,
    String? keywords,
    String? status,
    String? reporterName,
    String? reporterPhone,
    int? matchScore,
    String? myClaimStatus,
  }) {
    return ReportModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      reportType: reportType ?? this.reportType,
      title: title ?? this.title,
      category: category ?? this.category,
      description: description ?? this.description,
      location: location ?? this.location,
      eventDate: eventDate ?? this.eventDate,
      imageUrl: imageUrl ?? this.imageUrl,
      ocrRawText: ocrRawText ?? this.ocrRawText,
      extractedNim: extractedNim ?? this.extractedNim,
      extractedOwnerName: extractedOwnerName ?? this.extractedOwnerName,
      keywords: keywords ?? this.keywords,
      status: status ?? this.status,
      reporterName: reporterName ?? this.reporterName,
      reporterPhone: reporterPhone ?? this.reporterPhone,
      matchScore: matchScore ?? this.matchScore,
      myClaimStatus: myClaimStatus ?? this.myClaimStatus,
    );
  }

  factory ReportModel.fromJson(Map<String, dynamic> json) => ReportModel(
        id: _asInt(json['id']),
        userId: _asInt(json['user_id']),
        reportType: json['report_type']?.toString() ?? 'found',
        title: json['title']?.toString() ?? '',
        category: json['category']?.toString() ?? 'lainnya',
        description: json['description']?.toString(),
        location: json['location']?.toString() ?? '',
        eventDate: json['event_date']?.toString() ?? '',
        imageUrl: json['image_url']?.toString(),
        ocrRawText: json['ocr_raw_text']?.toString(),
        extractedNim: json['extracted_nim']?.toString(),
        extractedOwnerName: json['extracted_owner_name']?.toString(),
        keywords: json['keywords']?.toString(),
        status: json['status']?.toString() ?? 'open',
        reporterName: json['reporter_name']?.toString(),
        reporterPhone: json['reporter_phone']?.toString(),
        matchScore: json['match_score'] == null
            ? null
            : int.tryParse(json['match_score'].toString()),
        myClaimStatus: json['my_claim_status']?.toString(),
      );

  static int _asInt(dynamic value) =>
      value is int ? value : int.tryParse(value?.toString() ?? '') ?? 0;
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
    this.createdAt,
  });

  final int id;
  final int reportId;
  final int claimerId;
  final String proofDescription;
  final String status;
  final String? claimerName;
  final String? claimerNim;
  final String? claimerPhone;
  final String? createdAt;

  factory ClaimModel.fromJson(Map<String, dynamic> json) => ClaimModel(
        id: _asInt(json['id']),
        reportId: _asInt(json['report_id']),
        claimerId: _asInt(json['claimer_id']),
        proofDescription: json['proof_description']?.toString() ?? '',
        status: json['status']?.toString() ?? 'pending',
        claimerName: json['claimer_name']?.toString(),
        claimerNim: json['claimer_nim']?.toString(),
        claimerPhone: json['claimer_phone']?.toString(),
        createdAt: json['created_at']?.toString(),
      );

  static int _asInt(dynamic value) =>
      value is int ? value : int.tryParse(value?.toString() ?? '') ?? 0;
}
