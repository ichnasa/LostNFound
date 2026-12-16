import '../models/ocr_models.dart';

class OcrParser {
  static final _nimWithLabelRegex = RegExp(
    r'(?:NIM|NPM|NRP)\s*[:\-]?\s*([A-Za-z0-9]{8,16})',
    caseSensitive: false,
  );
  static final _standaloneNimRegex = RegExp(r'\b\d{9,15}\b');
  static final _nikRegex = RegExp(r'\b\d{16}\b');
  static final _nameWithLabelRegex = RegExp(
    r'(?:NAMA|NAME)\s*[:\-]\s*([A-Za-z.\s]{3,50})',
    caseSensitive: false,
  );
  static final _sensitiveLabelRegex = RegExp(
    r'\b(NIK|ALAMAT|TEMPAT/?TGL\s*LAHIR|TTL|AGAMA|PEKERJAAN|STATUS\s*PERKAWINAN)\b',
    caseSensitive: false,
  );

  static const _stopWords = {
    'dan',
    'atau',
    'yang',
    'dari',
    'untuk',
    'pada',
    'dengan',
    'jalan',
    'kota',
    'kabupaten',
    'provinsi',
    'indonesia',
    'universitas',
    'fakultas',
    'program',
    'studi',
  };

  static ExtractedEntity parse(OcrScanResult result) {
    final text = result.rawText;
    final nim = _extractNim(text);
    final ownerName = _extractOwnerName(text);
    final category = _detectCategory(text, nim);
    final keywords = _extractKeywords(text, nim, ownerName);
    final title = _suggestTitle(text, category, nim, ownerName);
    final sensitiveIndices = _detectSensitiveBlocks(result.blocks);

    return ExtractedEntity(
      suggestedTitle: title,
      suggestedCategory: category,
      nim: nim,
      ownerName: ownerName,
      keywords: keywords,
      sensitiveBlockIndices: sensitiveIndices,
    );
  }

  static String? _extractNim(String text) {
    final labeled = _nimWithLabelRegex.firstMatch(text);
    if (labeled != null) return labeled.group(1)?.trim();

    for (final match in _standaloneNimRegex.allMatches(text)) {
      final candidate = match.group(0)!;
      if (candidate.length != 16) {
        return candidate;
      }
    }
    return null;
  }

  static String? _extractOwnerName(String text) {
    final labeled = _nameWithLabelRegex.firstMatch(text);
    if (labeled != null) {
      final cleaned = labeled.group(1)?.split('\n').first.trim() ?? '';
      if (cleaned.length >= 3) return cleaned;
    }

    final lines = text.split('\n').map((l) => l.trim()).toList();
    for (var i = 0; i < lines.length - 1; i++) {
      if (RegExp(r'^(NAMA|NAME)\s*:?$', caseSensitive: false).hasMatch(lines[i])) {
        final next = lines[i + 1];
        if (next.length >= 3 && !RegExp(r'\d').hasMatch(next)) {
          return next;
        }
      }
    }
    return null;
  }

  static String _detectCategory(String text, String? nim) {
    final lower = text.toLowerCase();
    if (nim != null ||
        RegExp(r'\b(ktm|kartu\s+mahasiswa|ktp|sim|nik|kartu\s+tanda)\b').hasMatch(lower)) {
      return 'identitas';
    }
    if (RegExp(r'\b(buku|modul|diktat|surat|ijazah|krs|skripsi|laporan)\b').hasMatch(lower)) {
      return 'buku_dokumen';
    }
    if (RegExp(r'\b(laptop|asus|lenovo|acer|iphone|samsung|xiaomi|hp|flashdisk|charger)\b')
        .hasMatch(lower)) {
      return 'elektronik';
    }
    return 'lainnya';
  }

  static String _suggestTitle(
    String text,
    String category,
    String? nim,
    String? ownerName,
  ) {
    if (category == 'identitas') {
      final isKtm = text.toLowerCase().contains('mahasiswa') || nim != null;
      final prefix = isKtm ? 'KTM' : 'Kartu Identitas';
      if (ownerName != null) return '$prefix - $ownerName';
      if (nim != null) return '$prefix ($nim)';
      return prefix;
    }

    for (final line in text.split('\n')) {
      final clean = line.trim();
      if (clean.length >= 4) {
        return clean.length > 50 ? '${clean.substring(0, 50)}...' : clean;
      }
    }
    return '';
  }

  static List<String> _extractKeywords(String text, String? nim, String? ownerName) {
    final set = <String>{};
    if (nim != null) set.add(nim.toLowerCase());
    if (ownerName != null) {
      for (final part in ownerName.toLowerCase().split(RegExp(r'\s+'))) {
        if (part.length >= 3) set.add(part);
      }
    }

    final tokens = text.toLowerCase().split(RegExp(r'[^a-z0-9]+'));
    for (final t in tokens) {
      if (t.length >= 3 && !_stopWords.contains(t) && !_nikRegex.hasMatch(t)) {
        set.add(t);
      }
      if (set.length >= 12) break;
    }
    return set.toList();
  }

  static Set<int> _detectSensitiveBlocks(List<OcrBlock> blocks) {
    final indices = <int>{};
    for (var i = 0; i < blocks.length; i++) {
      final txt = blocks[i].text;
      if (_nikRegex.hasMatch(txt) || _sensitiveLabelRegex.hasMatch(txt)) {
        indices.add(i);
      }
    }
    return indices;
  }
}
