import 'dart:io';

import 'package:flutter/material.dart';

import '../../models/ocr_models.dart';

class ScanPreview extends StatelessWidget {
  const ScanPreview({
    super.key,
    required this.result,
    this.showBoxes = true,
  });

  final OcrScanResult result;
  final bool showBoxes;

  @override
  Widget build(BuildContext context) {
    final image = Image.file(
      File(result.imagePath),
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) =>
          const Center(child: Icon(Icons.broken_image_outlined, size: 48)),
    );

    if (result.imageWidth <= 0 || result.imageHeight <= 0) {
      return SizedBox(height: 220, child: image);
    }

    return SizedBox(
      height: 240,
      child: InteractiveViewer(
        maxScale: 4,
        child: Center(
          child: AspectRatio(
            aspectRatio: result.imageWidth / result.imageHeight,
            child: CustomPaint(
              foregroundPainter: showBoxes
                  ? _OcrOverlayPainter(
                      blocks: result.blocks,
                      imageWidth: result.imageWidth,
                    )
                  : null,
              child: image,
            ),
          ),
        ),
      ),
    );
  }
}

class _OcrOverlayPainter extends CustomPainter {
  _OcrOverlayPainter({
    required this.blocks,
    required this.imageWidth,
  });

  final List<OcrBlock> blocks;
  final double imageWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / imageWidth;
    final boxFill = Paint()..color = const Color(0x28FF6D00);
    final boxStroke = Paint()
      ..color = const Color(0xFFFF6D00)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    for (final b in blocks) {
      final rect = Rect.fromLTWH(
        b.left * scale,
        b.top * scale,
        b.width * scale,
        b.height * scale,
      );
      canvas
        ..drawRect(rect, boxFill)
        ..drawRect(rect, boxStroke);
    }
  }

  @override
  bool shouldRepaint(_OcrOverlayPainter old) =>
      old.blocks != blocks || old.imageWidth != imageWidth;
}
