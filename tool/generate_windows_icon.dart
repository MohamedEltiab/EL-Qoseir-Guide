import 'dart:io';
import 'package:image/image.dart' as img;

void main() {
  final file = File('assets/app_icon.png');
  if (!file.existsSync()) {
    print('assets/app_icon.png not found');
    return;
  }

  final baseImage = img.decodeImage(file.readAsBytesSync());
  if (baseImage == null) {
    print('Failed to decode assets/app_icon.png');
    return;
  }

  final resized = img.copyResize(baseImage, width: 256, height: 256);
  final icoBytes = img.encodeIco(resized);

  final icoFile = File('windows/runner/resources/app_icon.ico');
  icoFile.parent.createSync(recursive: true);
  icoFile.writeAsBytesSync(icoBytes);

  print('Windows app icon generated successfully at windows/runner/resources/app_icon.ico (${icoBytes.length} bytes)');
}
