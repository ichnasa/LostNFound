import 'dart:io';
import 'dart:ui' as ui;

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../models/ocr_models.dart';

abstract class OcrService {
  Future<OcrScanResult> recognize(String imagePath);
  Future<void> dispose();
}

/// Implementasi nyata memakai Google ML Kit Text Recognition v2 (on-device).
class MlKitOcrService implements OcrService {
  final TextRecognizer _recognizer = TextRecognizer(
    script: TextRecognitionScript.latin,
  );

  @override
  Future<OcrScanResult> recognize(String imagePath) async {
    final recognized = await _recognizer.processImage(
      InputImage.fromFilePath(imagePath),
    );
    final size = await _imageSize(imagePath);

    final blocks = recognized.blocks
        .map(
          (b) => OcrBlock(
            text: b.text,
            left: b.boundingBox.left,
            top: b.boundingBox.top,
            width: b.boundingBox.width,
            height: b.boundingBox.height,
            lineCount: b.lines.length,
          ),
        )
        .toList();

    return OcrScanResult(
      imagePath: imagePath,
      rawText: recognized.text,
      blocks: blocks,
      imageWidth: size.width,
      imageHeight: size.height,
    );
  }

  Future<ui.Size> _imageSize(String path) async {
    final buffer = await ui.ImmutableBuffer.fromUint8List(
      await File(path).readAsBytes(),
    );
    final descriptor = await ui.ImageDescriptor.encoded(buffer);
    final size = ui.Size(
      descriptor.width.toDouble(),
      descriptor.height.toDouble(),
    );
    descriptor.dispose();
    buffer.dispose();
    return size;
  }

  @override
  Future<void> dispose() => _recognizer.close();
}

/// Fake untuk pengujian unit/widget tanpa memanggil ML Kit native.
class FakeOcrService implements OcrService {
  FakeOcrService({this.customResult});
  final OcrScanResult? customResult;

  @override
  Future<OcrScanResult> recognize(String imagePath) async {
    if (customResult != null) return customResult!;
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
