import 'dart:io';
import 'dart:ui' as ui;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/overlay_constants.dart';
import '../../core/utils/file_utils.dart';
import '../../domain/entities/overlay_config.dart';

class OverlayService {
  Future<Uint8List> createImageWithOverlay(String imagePath, OverlayConfig config) async {
    try {
      // Read original image
      final imageFile = File(imagePath);
      final imageBytes = await imageFile.readAsBytes();
      final codec = await ui.instantiateImageCodec(imageBytes);
      final frameInfo = await codec.getNextFrame();
      final originalImage = frameInfo.image;

      // Load logos
      final depedLogo = await _loadImage(OverlayConstants.depedLogoPath);
      final sbfpLogo = await _loadImage(OverlayConstants.sbfpLogoPath);

      // Create canvas and draw
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      final imageSize = Size(
        originalImage.width.toDouble(),
        originalImage.height.toDouble(),
      );

      // Draw original image
      canvas.drawImage(originalImage, Offset.zero, Paint());

      // Draw overlay
      _drawOverlay(canvas, imageSize, depedLogo, sbfpLogo, config);

      // Convert to bytes
      final picture = recorder.endRecording();
      final img = await picture.toImage(originalImage.width, originalImage.height);
      final pngBytes = await img.toByteData(format: ui.ImageByteFormat.png);

      // Clean up original file
      await FileUtils.deleteFile(imagePath);

      return pngBytes!.buffer.asUint8List();
    } catch (e) {
      throw Exception('Failed to create overlay: $e');
    }
  }

  Future<ui.Image> _loadImage(String assetPath) async {
    final bytes = await rootBundle.load(assetPath);
    final codec = await ui.instantiateImageCodec(bytes.buffer.asUint8List());
    final frame = await codec.getNextFrame();
    return frame.image;
  }

  void _drawOverlay(Canvas canvas, Size imageSize, ui.Image depedLogo, 
                   ui.Image sbfpLogo, OverlayConfig config) {
    // Draw bottom overlay background
    final overlayPaint = Paint()
      ..color = Colors.black.withOpacity(0.7)
      ..style = PaintingStyle.fill;

    final overlayHeight = imageSize.height * OverlayConstants.overlayHeightRatio;
    final overlayRect = Rect.fromLTWH(
      0,
      imageSize.height - overlayHeight,
      imageSize.width,
      overlayHeight,
    );
    canvas.drawRect(overlayRect, overlayPaint);

    // Draw logos at top
    final logoSize = imageSize.width * OverlayConstants.logoSizeRatio;
    final logoY = imageSize.height * OverlayConstants.logoPositionRatio;
    final spacing = imageSize.width * OverlayConstants.spacingRatio;
    
    // Draw SBFP logo
    final sbfpRect = Rect.fromLTWH(spacing, logoY, logoSize, logoSize);
    canvas.drawImageRect(
      sbfpLogo,
      Rect.fromLTWH(0, 0, sbfpLogo.width.toDouble(), sbfpLogo.height.toDouble()),
      sbfpRect,
      Paint(),
    );
    
    // Draw DepEd logo
    final depedRect = Rect.fromLTWH(spacing + logoSize + spacing, logoY, logoSize, logoSize);
    canvas.drawImageRect(
      depedLogo,
      Rect.fromLTWH(0, 0, depedLogo.width.toDouble(), depedLogo.height.toDouble()),
      depedRect,
      Paint(),
    );

    // Draw header text
    final headerFontSize = imageSize.width * OverlayConstants.headerFontSizeRatio;
    final headerTextStyle = TextStyle(
      color: Colors.white,
      fontSize: headerFontSize,
      fontWeight: FontWeight.bold,
    );

    final sbfpPainter = TextPainter(
      text: TextSpan(text: config.sbfpText, style: headerTextStyle),
      textDirection: ui.TextDirection.ltr,
    );
    sbfpPainter.layout();
    sbfpPainter.paint(canvas, Offset(spacing + logoSize * 2 + spacing * 2, logoY));

    final depedPainter = TextPainter(
      text: TextSpan(text: config.depedText, style: headerTextStyle),
      textDirection: ui.TextDirection.ltr,
    );
    depedPainter.layout();
    depedPainter.paint(canvas, Offset(
      spacing + logoSize * 2 + spacing * 2,
      logoY + sbfpPainter.height + spacing * 0.3,
    ));

    // Draw date/time
    final fontSize = imageSize.width * OverlayConstants.fontSizeRatio;
    final dateTimeTextStyle = TextStyle(
      color: Colors.white70,
      fontSize: fontSize * 0.8,
      fontWeight: FontWeight.w400,
    );

    final dateTimePainter = TextPainter(
      text: TextSpan(text: config.dateTime, style: dateTimeTextStyle),
      textDirection: ui.TextDirection.ltr,
    );
    dateTimePainter.layout();
    


    // Draw school name above date/time
final dateTimeY = imageSize.height - overlayHeight + fontSize * 0.5;

// Draw school name first (above date/time, but both inside the overlay)
if (config.schoolName != 'Select School') {
  final schoolPainter = TextPainter(
    text: TextSpan(text: config.schoolName, style: dateTimeTextStyle),
    textDirection: ui.TextDirection.ltr,
  );
  schoolPainter.layout();
  schoolPainter.paint(canvas, Offset(fontSize * 0.8, dateTimeY));
  
  // Then date/time below it
  dateTimePainter.paint(
    canvas,
    Offset(fontSize * 0.8, dateTimeY + schoolPainter.height + 4),
  );
} else {
  // Only draw date/time
  dateTimePainter.paint(canvas, Offset(fontSize * 0.8, dateTimeY));
}

  }
}