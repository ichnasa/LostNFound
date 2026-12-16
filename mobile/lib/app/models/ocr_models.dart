class OcrBlock {
  const OcrBlock({
    required this.text,
    required this.left,
    required this.top,
    required this.width,
    required this.height,
    this.lineCount = 1,
    this.isSensitive = false,
  });

  final String text;
  final double left;
  final double top;
  final double width;
  final double height;
  final int lineCount;
  final bool isSensitive;
}

class OcrScanResult {
  const OcrScanResult({
    required this.imagePath,
    required this.rawText,
    required this.blocks,
    required this.imageWidth,
    required this.imageHeight,
  });

  final String imagePath;
  final String rawText;
  final List<OcrBlock> blocks;
  final double imageWidth;
  final double imageHeight;
}

class ExtractedEntity {
  const ExtractedEntity({
    this.suggestedTitle = '',
    this.suggestedCategory = 'lainnya',
    this.nim,
    this.ownerName,
    this.keywords = const [],
    this.sensitiveBlockIndices = const {},
  });

  final String suggestedTitle;
  final String suggestedCategory;
  final String? nim;
  final String? ownerName;
  final List<String> keywords;
  final Set<int> sensitiveBlockIndices;

  String get keywordsJoined => keywords.join(',');
}
