import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class SavedLocationMarkerFactory {
  static const double _imageWidth = 195;
  static const double _imageHeight = 73;
  static const double _pixelRatio = 2;
  static const double _pinCenterX = 32;
  static const double _pinTipY = 70;
  static const double _pinTopY = 3;
  static const double _pinRadius = 20;

  final Map<String, Future<BitmapDescriptor>> _cache = {};

  Future<BitmapDescriptor> create(String locationName) {
    return _cache.putIfAbsent(locationName, () => _render(locationName));
  }

  Future<BitmapDescriptor> _render(String locationName) async {
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    canvas.scale(_pixelRatio);

    _drawCard(canvas);
    _drawPin(canvas);
    _drawLocationName(canvas, locationName);

    final picture = recorder.endRecording();
    final image = await picture.toImage(
      (_imageWidth * _pixelRatio).round(),
      (_imageHeight * _pixelRatio).round(),
    );
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    picture.dispose();

    if (byteData == null) {
      throw StateError('Não foi possível gerar a imagem do marcador.');
    }

    return BitmapDescriptor.bytes(
      Uint8List.view(
        byteData.buffer,
        byteData.offsetInBytes,
        byteData.lengthInBytes,
      ),
      width: _imageWidth,
      height: _imageHeight,
    );
  }

  void _drawCard(ui.Canvas canvas) {
    final card = RRect.fromLTRBAndCorners(
      29,
      11,
      191,
      61,
      topLeft: Radius.zero,
      bottomLeft: Radius.zero,
      topRight: const Radius.circular(15),
      bottomRight: const Radius.circular(15),
    );
    canvas.drawRRect(
      card.shift(const Offset(0, 4)),
      Paint()
        ..color = const Color(0x260D1738)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawRRect(card, Paint()..color = Colors.white);
  }

  void _drawPin(ui.Canvas canvas) {
    const centerX = _pinCenterX;
    const radius = _pinRadius;
    const topY = _pinTopY;
    const circleBottomY = topY + radius * 2;

    final pinPath = Path()
      ..moveTo(centerX, _pinTipY)
      ..cubicTo(
        centerX - 6,
        _pinTipY - 13,
        centerX - radius,
        circleBottomY + 3,
        centerX - radius,
        topY + radius,
      )
      ..cubicTo(
        centerX - radius,
        topY + radius * 0.45,
        centerX - radius * 0.58,
        topY,
        centerX,
        topY,
      )
      ..cubicTo(
        centerX + radius * 0.58,
        topY,
        centerX + radius,
        topY + radius * 0.45,
        centerX + radius,
        topY + radius,
      )
      ..cubicTo(
        centerX + radius,
        circleBottomY + 3,
        centerX + 6,
        _pinTipY - 13,
        centerX,
        _pinTipY,
      )
      ..close();

    canvas.drawPath(
      pinPath.shift(const Offset(0, 2)),
      Paint()
        ..color = const Color(0x260D1738)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawPath(pinPath, Paint()..color = const Color(0xFFF51F1F));
    canvas.drawCircle(
      const Offset(centerX, topY + radius),
      10,
      Paint()..color = const Color(0xFF9C0808),
    );
  }

  void _drawLocationName(ui.Canvas canvas, String locationName) {
    final namePainter = TextPainter(
      text: TextSpan(
        text: locationName,
        style: const TextStyle(
          color: Color(0xFF111111),
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
      )..layout(maxWidth: 121);

    namePainter.paint(
      canvas,
      Offset(62, 15 + (46 - namePainter.height) / 2),
    );
  }
}
