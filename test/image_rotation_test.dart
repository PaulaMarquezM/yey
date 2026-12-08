import 'dart:ui' as ui;

import 'package:atelier_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('rotates the saved PNG by one quarter turn', (tester) async {
    await tester.runAsync(() async {
      final recorder = ui.PictureRecorder();
      Canvas(
        recorder,
      ).drawRect(const Rect.fromLTWH(0, 0, 2, 1), Paint()..color = Colors.red);
      final picture = recorder.endRecording();
      final source = await picture.toImage(2, 1);
      final data = await source.toByteData(format: ui.ImageByteFormat.png);
      final rotated = await rotatePngQuarterTurn(
        data!.buffer.asUint8List(),
        clockwise: true,
      );
      final codec = await ui.instantiateImageCodec(rotated);
      final frame = await codec.getNextFrame();

      expect(frame.image.width, 1);
      expect(frame.image.height, 2);

      frame.image.dispose();
      codec.dispose();
      source.dispose();
      picture.dispose();
    });
  });
}
