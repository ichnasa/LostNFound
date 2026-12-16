import '../models/ocr_models.dart';

class ScanOutput {
  const ScanOutput({required this.imagePaths});
  final List<String> imagePaths;
}

abstract class ScannerService {
  /// Mengembalikan null bila pengguna membatalkan pemindaian.
  Future<ScanOutput?> scan();
}

/// Fake sementara agar Anggota 2 bisa menguji form & parser tanpa kamera fisik.
class FakeScannerService implements ScannerService {
  FakeScannerService({this.mockPath = 'mock_ktm.jpg'});
  final String? mockPath;

  @override
  Future<ScanOutput?> scan() async {
    if (mockPath == null) return null;
    return ScanOutput(imagePaths: [mockPath!]);
  }
}

// TODO(Anggota 2): Implementasikan MlKitScannerService memakai google_mlkit_document_scanner
// dan daftarkan di AppBinding saat fitur siap.
abstract class OcrModelsAnchor {
  OcrBlock? get unused => null;
}
