import 'dart:io';

import 'package:flutter/material.dart';

import '../../models/ocr_models.dart';

class ScanPreview extends StatelessWidget {
  const ScanPreview({
    super.key,
    required this.result,
    this.showBoxes = true,
    this.maskSensitive = true,
    this.sensitiveIndices = const {},
  });

  final OcrScanResult result;
  final bool showBoxes;
  final bool maskSensitive;
  final Set<int> sensitiveIndices;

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
              foregroundPainter: (showBoxes || maskSensitive)
                  ? _OcrOverlayPainter(
                      blocks: result.blocks,
                      imageWidth: result.imageWidth,
                      showBoxes: showBoxes,
                      maskSensitive: maskSensitive,
                      sensitiveIndices: sensitiveIndices,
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
    required this.showBoxes,
    required this.maskSensitive,
    required this.sensitiveIndices,
  });

  final List<OcrBlock> blocks;
  final double imageWidth;
  final bool showBoxes;
  final bool maskSensitive;
  final Set<int> sensitiveIndices;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / imageWidth;
    final boxFill = Paint()..color = const Color(0x28FF6D00);
    final boxStroke = Paint()
      ..color = const Color(0xFFFF6D00)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final sensitiveMask = Paint()..color = Colors.black87;

    for (var i = 0; i < blocks.length; i++) {
      final b = blocks[i];
      final rect = Rect.fromLTWH(
        b.left * scale,
        b.top * scale,
        b.width * scale,
        b.height * scale,
      );

      if (maskSensitive && sensitiveIndices.contains(i)) {
        canvas.drawRect(rect, sensitiveMask);
      } else if (showBoxes) {
        canvas
          ..drawRect(rect, boxFill)
          ..drawRect(rect, boxStroke);
      }
    }
  }

  @override
  bool shouldRepaint(_OcrOverlayPainter old) =>
      old.blocks != blocks ||
      old.showBoxes != showBoxes ||
      old.maskSensitive != maskSensitive ||
      old.sensitiveIndices != sensitiveIndices;
}
