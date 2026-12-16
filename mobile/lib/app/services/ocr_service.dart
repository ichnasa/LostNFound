import '../models/ocr_models.dart';

abstract class OcrService {
  Future<OcrScanResult> recognize(String imagePath);
  Future<void> dispose();
}

/// Fake sementara agar Anggota 2 bisa mengembangkan OcrParser & UI secara paralel.
class FakeOcrService implements OcrService {
  @override
  Future<OcrScanResult> recognize(String imagePath) async {
    return OcrScanResult(
      imagePath: imagePath,
      rawText:
          'KARTU TANDA MAHASISWA\nNIM: 2311016210001\nNama: Budi Dev\nAlamat: Jl. A. Yani',
      blocks: const [
        OcrBlock(text: 'KARTU TANDA MAHASISWA', left: 10, top: 10, width: 200, height: 20),
        OcrBlock(text: 'NIM: 2311016210001', left: 10, top: 40, width: 180, height: 20),
        OcrBlock(text: 'Nama: Budi Dev', left: 10, top: 70, width: 160, height: 20),
        OcrBlock(text: 'Alamat: Jl. A. Yani', left: 10, top: 100, width: 180, height: 20),
      ],
      imageWidth: 400,
      imageHeight: 250,
    );
  }

  @override
  Future<void> dispose() async {}
}

// TODO(Anggota 2): Implementasikan MlKitOcrService memakai google_mlkit_text_recognition.
