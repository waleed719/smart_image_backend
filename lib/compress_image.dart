import 'dart:io';
import 'package:image/image.dart' as img;

void compressImage(String imgPath) {
  final bytes = File(imgPath).readAsBytesSync();

  final image = img.decodeImage(bytes);

  if (image == null) {
    print("Invalid Image");
    return;
  }

  final compressed = img.encodeJpg(image, quality: 50);

  File(imgPath).writeAsBytesSync(compressed);
}
