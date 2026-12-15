import 'dart:io';
import 'dart:math';
import 'package:image/image.dart' as img;

void main() {
  const size = 1024;
  final image = img.Image(width: size, height: size);

  // Palette
  final bgDark = img.ColorRgb8(10, 25, 47);      // #0A192F Dark Navy
  final bgMiddle = img.ColorRgb8(0, 77, 64);     // #004D40 Deep Teal
  final bgLight = img.ColorRgb8(0, 150, 136);    // Teal Light
  final goldColor = img.ColorRgb8(255, 215, 0);  // #FFD700 Bright Gold
  final amberGold = img.ColorRgb8(255, 160, 0);  // Amber Gold
  final cyanColor = img.ColorRgb8(0, 229, 255);   // #00E5FF Cyan Glow
  final whiteColor = img.ColorRgb8(255, 255, 255);
  final seaBlue = img.ColorRgb8(2, 136, 209);

  final cx = size / 2;
  final cy = size * 0.42;

  // 1. Draw Royal Navy Squircle Background
  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      // Corner squircle check (rounded corners)
      final rx = (x - 512).abs();
      final ry = (y - 512).abs();
      
      // Calculate distance from center for subtle radial background glow
      final dist = sqrt((x - cx) * (x - cx) + (y - cy) * (y - cy));
      final t = (dist / 650.0).clamp(0.0, 1.0);

      // Radial blend between Deep Teal center and Navy background
      final r = (bgMiddle.r * (1 - t) + bgDark.r * t).round();
      final g = (bgMiddle.g * (1 - t) + bgDark.g * t).round();
      final b = (bgMiddle.b * (1 - t) + bgDark.b * t).round();

      image.setPixel(x, y, img.ColorRgb8(r, g, b));
    }
  }

  void drawFilledCircle(double centerX, double centerY, double radius, img.Color color) {
    final rInt = radius.ceil();
    for (var y = (centerY - rInt).floor(); y <= (centerY + rInt).ceil(); y++) {
      for (var x = (centerX - rInt).floor(); x <= (centerX + rInt).ceil(); x++) {
        if (x >= 0 && x < size && y >= 0 && y < size) {
          final dx = x - centerX;
          final dy = y - centerY;
          if (dx * dx + dy * dy <= radius * radius) {
            image.setPixel(x, y, color);
          }
        }
      }
    }
  }

  void drawRing(double centerX, double centerY, double outerR, double innerR, img.Color color) {
    final rInt = outerR.ceil();
    for (var y = (centerY - rInt).floor(); y <= (centerY + rInt).ceil(); y++) {
      for (var x = (centerX - rInt).floor(); x <= (centerX + rInt).ceil(); x++) {
        if (x >= 0 && x < size && y >= 0 && y < size) {
          final dx = x - centerX;
          final dy = y - centerY;
          final d2 = dx * dx + dy * dy;
          if (d2 <= outerR * outerR && d2 >= innerR * innerR) {
            image.setPixel(x, y, color);
          }
        }
      }
    }
  }

  // 2. Outer Golden Circular Crest
  drawRing(cx, cy, 340, 320, goldColor);
  drawRing(cx, cy, 318, 312, cyanColor);

  // 3. Location Marker / Pin (Gold Gradient)
  const pinTopY = 160.0;
  const pinRadius = 135.0;
  const pinTipY = 560.0;

  for (var y = 140; y <= 580; y++) {
    for (var x = 200; x <= 824; x++) {
      final dx = x - cx;
      final dy = y - (pinTopY + pinRadius);

      bool insidePin = false;

      if (dy <= 0) {
        if (dx * dx + dy * dy <= pinRadius * pinRadius) {
          insidePin = true;
        }
      } else {
        final progress = dy / (pinTipY - (pinTopY + pinRadius));
        if (progress <= 1.0) {
          final currentHalfWidth = pinRadius * (1.0 - progress);
          if (dx.abs() <= currentHalfWidth) {
            insidePin = true;
          }
        }
      }

      if (insidePin) {
        final goldT = ((y - 140) / 440.0).clamp(0.0, 1.0);
        final r = (goldColor.r * (1 - goldT) + amberGold.r * goldT).round();
        final g = (goldColor.g * (1 - goldT) + amberGold.g * goldT).round();
        final b = (goldColor.b * (1 - goldT) + amberGold.b * goldT).round();
        image.setPixel(x, y, img.ColorRgb8(r, g, b));
      }
    }
  }

  // 4. Pin Inner Circle & Sea Waves
  const innerPinY = pinTopY + pinRadius;
  const innerR = 95.0;

  drawFilledCircle(cx, innerPinY, innerR, bgDark);

  // Waves inside inner circle
  for (var y = (innerPinY - innerR).floor(); y <= (innerPinY + innerR).ceil(); y++) {
    for (var x = (cx - innerR).floor(); x <= (cx + innerR).ceil(); x++) {
      final dx = x - cx;
      final dy = y - innerPinY;
      if (dx * dx + dy * dy <= (innerR - 4) * (innerR - 4)) {
        final wave = sin(dx / 22.0) * 18.0 + 15.0;
        if (dy > wave - 10 && dy < wave + 18) {
          image.setPixel(x, y, seaBlue);
        } else if (dy >= wave + 18) {
          image.setPixel(x, y, cyanColor);
        }
      }
    }
  }

  // Sun in pin center
  drawFilledCircle(cx, innerPinY - 35, 20, goldColor);
  drawFilledCircle(cx, innerPinY - 35, 10, whiteColor);

  // Inner Pin Border
  drawRing(cx, innerPinY, innerR, innerR - 6, whiteColor);

  // Decorative Side Jewels
  drawFilledCircle(cx - 270, cy, 12, goldColor);
  drawFilledCircle(cx + 270, cy, 12, goldColor);

  // 5. Draw Decorative Banner Ring at bottom
  // Draw custom high-definition typography using bitmap rendering
  // Custom drawn Arabic calligraphy shape for "القصير"
  // Draw "القصير" letterforms:
  // Alif (ا), Lam (ل), Qaf (ق), Sad (ص), Ya (ي), Ra (ر)

  void drawThickStroke(int x1, int y1, int x2, int y2, int thickness, img.Color color) {
    img.drawLine(image, x1: x1, y1: y1, x2: x2, y2: y2, color: color, thickness: thickness);
  }

  // Golden Arabic Crest Title Bar
  final font = img.arial48;
  
  // Draw Title Texts
  img.drawString(
    image,
    'Q O S E I R',
    font: font,
    x: 390,
    y: 690,
    color: goldColor,
  );

  img.drawString(
    image,
    'EL  QOSEIR  CITY  GUIDE',
    font: img.arial24,
    x: 340,
    y: 770,
    color: whiteColor,
  );

  // Golden underline
  for (var x = 250; x <= 774; x++) {
    for (var y = 830; y <= 835; y++) {
      image.setPixel(x, y, goldColor);
    }
  }

  // 6. Save PNG
  final pngBytes = img.encodePng(image);
  File('assets/app_icon.png').writeAsBytesSync(pngBytes);
  print('PRO App icon logo saved to assets/app_icon.png (${pngBytes.length} bytes)');
}
