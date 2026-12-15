import 'dart:io';
import 'package:image/image.dart' as img;

void main() {
  final file = File('assets/app_icon.png');
  if (!file.existsSync()) {
    print('assets/app_icon.png not found');
    return;
  }

  final baseImage = img.decodeImage(file.readAsBytesSync());
  if (baseImage == null) return;

  final sizes = {
    'mipmap-mdpi': 48,
    'mipmap-hdpi': 72,
    'mipmap-xhdpi': 96,
    'mipmap-xxhdpi': 144,
    'mipmap-xxxhdpi': 192,
  };

  for (final entry in sizes.entries) {
    final folder = entry.key;
    final size = entry.value;

    final resized = img.copyResize(baseImage, width: size, height: size);
    
    // 1. Regular launcher icon
    final path = 'android/app/src/main/res/$folder/ic_launcher.png';
    final outFile = File(path);
    outFile.parent.createSync(recursive: true);
    outFile.writeAsBytesSync(img.encodePng(resized));

    // 2. Round launcher icon
    final roundPath = 'android/app/src/main/res/$folder/ic_launcher_round.png';
    final outRoundFile = File(roundPath);
    outRoundFile.writeAsBytesSync(img.encodePng(resized));

    print('Generated $folder ($size x $size) ic_launcher.png & ic_launcher_round.png');
  }

  print('All Android mipmap launcher icons (regular + round) generated successfully!');
}
