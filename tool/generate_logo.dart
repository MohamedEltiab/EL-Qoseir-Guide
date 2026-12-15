import 'dart:io';
import 'dart:math';
import 'package:image/image.dart' as img;

void main() {
  const size = 1024;
  final image = img.Image(width: size, height: size);

  // Colors
  final bgDark = img.ColorRgb8(0, 77, 64);      // #004D40 Deep Teal
  final bgLight = img.ColorRgb8(0, 121, 107);   // #00796B Teal
  final goldColor = img.ColorRgb8(255, 179, 0); // #FFB300 Gold
  final whiteColor = img.ColorRgb8(255, 255, 255);
  final redSeaBlue = img.ColorRgb8(2, 136, 209);

  // 1. Fill Background Gradient (Radial from center)
  final cx = size / 2;
  final cy = size / 2;
  final maxRadius = size * 0.7;

  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      final dx = x - cx;
      final dy = y - cy;
      final dist = sqrt(dx * dx + dy * dy);
      final t = (dist / maxRadius).clamp(0.0, 1.0);

      // Interpolate between bgLight (center) and bgDark (edges)
      final r = (bgLight.r * (1 - t) + bgDark.r * t).round();
      final g = (bgLight.g * (1 - t) + bgDark.g * t).round();
      final b = (bgLight.b * (1 - t) + bgDark.b * t).round();

      image.setPixel(x, y, img.ColorRgb8(r, g, b));
    }
  }

  // Helper draw circle
  void drawFilledCircle(int centerX, int centerY, int radius, img.Color color) {
    for (var y = centerY - radius; y <= centerY + radius; y++) {
      for (var x = centerX - radius; x <= centerX + radius; x++) {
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

  // Helper draw ring
  void drawRing(int centerX, int centerY, int outerR, int innerR, img.Color color) {
    for (var y = centerY - outerR; y <= centerY + outerR; y++) {
      for (var x = centerX - outerR; x <= centerX + outerR; x++) {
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

  // 2. Draw Outer Golden Ring
  drawRing(512, 512, 420, 400, goldColor);
  drawRing(512, 512, 395, 390, whiteColor);

  // 3. Draw Location Pin (Gold & White)
  // Pin head center: (512, 440), radius: 180
  final pinCenterX = 512;
  final pinCenterY = 440;
  final pinRadius = 180;

  for (var y = 150; y < 850; y++) {
    for (var x = 150; x < 874; x++) {
      final dx = x - pinCenterX;
      final dy = y - pinCenterY;

      bool insidePin = false;

      // Top circle of pin
      if (dy <= 0) {
        if (dx * dx + dy * dy <= pinRadius * pinRadius) {
          insidePin = true;
        }
      } else {
        // Triangle tip pointing down to (512, 760)
        final tipY = 760;
        final progress = (y - pinCenterY) / (tipY - pinCenterY);
        if (progress <= 1.0) {
          final currentHalfWidth = pinRadius * (1.0 - progress);
          if (dx.abs() <= currentHalfWidth) {
            insidePin = true;
          }
        }
      }

      if (insidePin) {
        image.setPixel(x, y, goldColor);
      }
    }
  }

  // Inner Pin Border (White)
  drawRing(pinCenterX, pinCenterY, 130, 120, whiteColor);

  // Center Circle inside Pin (Teal Background with Compass / Red Sea Wave)
  drawFilledCircle(pinCenterX, pinCenterY, 120, bgDark);

  // Sea wave arc inside inner circle (Blue / White)
  for (var y = pinCenterY - 120; y <= pinCenterY + 120; y++) {
    for (var x = pinCenterX - 120; x <= pinCenterX + 120; x++) {
      final dx = x - pinCenterX;
      final dy = y - pinCenterY;
      if (dx * dx + dy * dy <= 110 * 110) {
        // Wave pattern formula
        final waveY = sin((dx / 30)) * 25 + 20;
        if (dy > waveY - 15 && dy < waveY + 25) {
          image.setPixel(x, y, redSeaBlue);
        } else if (dy >= waveY + 25) {
          image.setPixel(x, y, img.ColorRgb8(0, 150, 136));
        }
      }
    }
  }

  // Compass Star / Sun (Gold) in upper part of inner circle
  drawFilledCircle(pinCenterX, pinCenterY - 40, 25, goldColor);
  drawFilledCircle(pinCenterX, pinCenterY - 40, 12, whiteColor);

  // Save to assets/app_icon.png
  final assetsDir = Directory('assets');
  if (!assetsDir.existsSync()) {
    assetsDir.createSync();
  }

  final pngBytes = img.encodePng(image);
  File('assets/app_icon.png').writeAsBytesSync(pngBytes);
  print('App icon logo created successfully at assets/app_icon.png (${pngBytes.length} bytes)');
}
