import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Generate professional logo', (WidgetTester tester) async {
    const double size = 1024.0;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, size, size));

    // 1. Background Squircle with Gradient
    final bgRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(0, 0, size, size),
      const Radius.circular(220),
    );

    final bgPaint = Paint()
      ..shader = ui.Gradient.linear(
        const Offset(0, 0),
        const Offset(size, size),
        [
          const Color(0xFF0A192F), // Dark Navy
          const Color(0xFF00332C), // Deep Teal
          const Color(0xFF004D40), // Royal Teal
        ],
        [0.0, 0.5, 1.0],
      );
    canvas.drawRRect(bgRect, bgPaint);

    // Glowing radial light in center
    final glowPaint = Paint()
      ..shader = ui.Gradient.radial(
        const Offset(size / 2, size * 0.42),
        450,
        [
          const Color(0xFF00E5FF).withOpacity(0.22),
          const Color(0xFF004D40).withOpacity(0.05),
          Colors.transparent,
        ],
        [0.0, 0.6, 1.0],
      );
    canvas.drawCircle(const Offset(size / 2, size * 0.42), 450, glowPaint);

    // 2. Outer Golden Circular Ring Emblem
    const center = Offset(size / 2, size * 0.40);

    final outerRingPaint = Paint()
      ..shader = ui.Gradient.linear(
        const Offset(size * 0.2, size * 0.1),
        const Offset(size * 0.8, size * 0.7),
        [
          const Color(0xFFFFD700), // Bright Gold
          const Color(0xFFFFA000), // Deep Gold
          const Color(0xFFFFE082), // Light Gold
          const Color(0xFFFF8F00), // Amber Gold
        ],
        [0.0, 0.33, 0.66, 1.0],
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18.0;

    canvas.drawCircle(center, 330, outerRingPaint);

    final innerBorderPaint = Paint()
      ..color = const Color(0xFF00E5FF).withOpacity(0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0;
    canvas.drawCircle(center, 310, innerBorderPaint);

    // 3. Location Pin Path
    final pinPath = Path();
    const pinTopY = 160.0;
    const pinRadius = 140.0;
    const pinTipY = 560.0;

    pinPath.addArc(
      Rect.fromCircle(center: const Offset(size / 2, pinTopY + pinRadius), radius: pinRadius),
      3.14159,
      3.14159,
    );
    pinPath.lineTo(size / 2, pinTipY);
    pinPath.lineTo(size / 2 - pinRadius, pinTopY + pinRadius);
    pinPath.close();

    // Pin Shadow
    final pinShadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 25);
    canvas.drawPath(pinPath.shift(const Offset(0, 15)), pinShadowPaint);

    // Pin Fill Gradient
    final pinPaint = Paint()
      ..shader = ui.Gradient.linear(
        const Offset(size / 2, pinTopY),
        const Offset(size / 2, pinTipY),
        [
          const Color(0xFFFFD700), // Gold top
          const Color(0xFFFF8F00), // Amber bottom
        ],
        [0.0, 1.0],
      );
    canvas.drawPath(pinPath, pinPaint);

    // 4. Pin Inner Circle (Sea & Sun Icon)
    const innerCircleCenter = Offset(size / 2, pinTopY + pinRadius);
    const innerCircleRadius = 95.0;

    final innerCircleBg = Paint()..color = const Color(0xFF0A192F);
    canvas.drawCircle(innerCircleCenter, innerCircleRadius, innerCircleBg);

    // Sea Waves inside Inner Circle
    final seaClipPath = Path()
      ..addOval(Rect.fromCircle(center: innerCircleCenter, radius: innerCircleRadius));
    canvas.save();
    canvas.clipPath(seaClipPath);

    final wavePaint1 = Paint()..color = const Color(0xFF0288D1);
    final wavePaint2 = Paint()..color = const Color(0xFF00E5FF);

    final wavePath1 = Path();
    wavePath1.moveTo(innerCircleCenter.dx - 100, innerCircleCenter.dy + 10);
    wavePath1.cubicTo(
      innerCircleCenter.dx - 50, innerCircleCenter.dy - 15,
      innerCircleCenter.dx, innerCircleCenter.dy + 30,
      innerCircleCenter.dx + 100, innerCircleCenter.dy + 5,
    );
    wavePath1.lineTo(innerCircleCenter.dx + 100, innerCircleCenter.dy + 100);
    wavePath1.lineTo(innerCircleCenter.dx - 100, innerCircleCenter.dy + 100);
    wavePath1.close();
    canvas.drawPath(wavePath1, wavePaint1);

    final wavePath2 = Path();
    wavePath2.moveTo(innerCircleCenter.dx - 100, innerCircleCenter.dy + 35);
    wavePath2.cubicTo(
      innerCircleCenter.dx - 40, innerCircleCenter.dy + 15,
      innerCircleCenter.dx + 20, innerCircleCenter.dy + 45,
      innerCircleCenter.dx + 100, innerCircleCenter.dy + 25,
    );
    wavePath2.lineTo(innerCircleCenter.dx + 100, innerCircleCenter.dy + 100);
    wavePath2.lineTo(innerCircleCenter.dx - 100, innerCircleCenter.dy + 100);
    wavePath2.close();
    canvas.drawPath(wavePath2, wavePaint2);

    // Glowing Sun/Compass in Pin Header
    final sunPaint = Paint()
      ..shader = ui.Gradient.radial(
        Offset(innerCircleCenter.dx, innerCircleCenter.dy - 35),
        30,
        [const Color(0xFFFFD700), const Color(0xFFFF8F00)],
        [0.0, 1.0],
      );
    canvas.drawCircle(Offset(innerCircleCenter.dx, innerCircleCenter.dy - 35), 22, sunPaint);

    canvas.restore(); // Restore clip

    // Pin Inner Border Ring
    final innerPinRing = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0;
    canvas.drawCircle(innerCircleCenter, innerCircleRadius, innerPinRing);

    // 5. Decorative Stars / Accents on Sides
    final starPaint = Paint()..color = const Color(0xFFFFD700);
    canvas.drawCircle(const Offset(size / 2 - 270, size * 0.40), 10, starPaint);
    canvas.drawCircle(const Offset(size / 2 + 270, size * 0.40), 10, starPaint);

    // 6. Typography Banner Box at Bottom ("دليل القصير")
    final textPainterArabic = TextPainter(
      text: const TextSpan(
        text: 'دليل القصير',
        style: TextStyle(
          fontSize: 88,
          fontWeight: FontWeight.w900,
          color: Color(0xFFFFD700),
          fontFamily: 'Tajawal',
          shadows: [
            Shadow(color: Colors.black87, blurRadius: 25, offset: Offset(0, 6)),
            Shadow(color: Color(0xFF00E5FF), blurRadius: 15),
          ],
        ),
      ),
      textDirection: TextDirection.rtl,
    );
    textPainterArabic.layout();
    textPainterArabic.paint(
      canvas,
      Offset((size - textPainterArabic.width) / 2, size * 0.68),
    );

    // Subtitle ("EL QOSEIR GUIDE")
    final textPainterSub = TextPainter(
      text: const TextSpan(
        text: 'EL QOSEIR CITY GUIDE',
        style: TextStyle(
          fontSize: 34,
          fontWeight: FontWeight.bold,
          letterSpacing: 4.0,
          color: Colors.white,
          shadows: [
            Shadow(color: Colors.black, blurRadius: 12, offset: Offset(0, 3)),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainterSub.layout();
    textPainterSub.paint(
      canvas,
      Offset((size - textPainterSub.width) / 2, size * 0.81),
    );

    // Decorative Line underneath text
    final linePaint = Paint()
      ..shader = ui.Gradient.linear(
        const Offset(size * 0.25, 0),
        const Offset(size * 0.75, 0),
        [Colors.transparent, const Color(0xFFFFD700), Colors.transparent],
        [0.0, 0.5, 1.0],
      )
      ..strokeWidth = 4.0;
    canvas.drawLine(
      const Offset(size * 0.2, size * 0.88),
      const Offset(size * 0.8, size * 0.88),
      linePaint,
    );

    // Convert Picture to PNG image
    final picture = recorder.endRecording();
    final image = await picture.toImage(size.toInt(), size.toInt());
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    final buffer = byteData!.buffer.asUint8List();

    // Save PNG file to assets/app_icon.png
    final file = File('assets/app_icon.png');
    await file.writeAsBytes(buffer);
    print('PRO Logo created successfully! Size: ${buffer.length} bytes');
  });
}
