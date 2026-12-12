import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:geosave/app/common/strings/images_app.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class SavedLocationMarkerFactory {
  static const double _imageWidth = 195;
  static const double _imageHeight = 73;
  static const double _pixelRatio = 2;
  static const Rect _pinDestination = Rect.fromLTWH(6, 3, 43, 55);

  final Map<String, Future<BitmapDescriptor>> _cache = {};

  Future<BitmapDescriptor> create(String locationName) {
    return _cache.putIfAbsent(locationName, () => _render(locationName));
  }

  Future<BitmapDescriptor> _render(String locationName) async {
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    canvas.scale(_pixelRatio);

    final pinImage = await _loadPinImage();
    _drawCard(canvas);
    _drawPinAsset(canvas, pinImage);
    _drawLocationName(canvas, locationName);

    final picture = recorder.endRecording();
    final image = await picture.toImage(
      (_imageWidth * _pixelRatio).round(),
      (_imageHeight * _pixelRatio).round(),
    );
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    picture.dispose();
    pinImage.dispose();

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

  Future<ui.Image> _loadPinImage() async {
    final assetData = await rootBundle.load(ImagesApp.iconeMarke);
    final codec = await ui.instantiateImageCodec(
      assetData.buffer.asUint8List(
        assetData.offsetInBytes,
        assetData.lengthInBytes,
      ),
    );
    final frame = await codec.getNextFrame();
    codec.dispose();
    return frame.image;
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

  void _drawPinAsset(ui.Canvas canvas, ui.Image pinImage) {
    final source = Rect.fromLTWH(
      0,
      0,
      pinImage.width.toDouble(),
      pinImage.height.toDouble(),
    );
    canvas.drawImageRect(
      pinImage,
      source,
      _pinDestination,
      Paint()..filterQuality = ui.FilterQuality.high,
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
