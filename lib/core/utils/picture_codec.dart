import 'dart:convert';
import 'dart:typed_data';

/// Pictures are stored in Firestore as base64 strings (F4).
abstract final class PictureCodec {
  /// Decodes a stored picture; null when missing or invalid.
  static Uint8List? decode(Object? value) {
    if (value is! String || value.isEmpty) return null;
    try {
      return base64Decode(value);
    } on FormatException {
      return null;
    }
  }

  static String encode(Uint8List bytes) => base64Encode(bytes);
}
