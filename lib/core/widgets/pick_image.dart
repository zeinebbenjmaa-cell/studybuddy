import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

/// Lets the user pick a picture from their gallery or files, shrunk to fit
/// [maxWidth] × [maxHeight]. Returns its bytes, or null if cancelled.
Future<Uint8List?> pickImage({
  required double maxWidth,
  required double maxHeight,
  required int quality,
}) async {
  final file = await ImagePicker().pickImage(
    source: ImageSource.gallery,
    maxWidth: maxWidth,
    maxHeight: maxHeight,
    imageQuality: quality,
  );
  return file?.readAsBytes();
}
