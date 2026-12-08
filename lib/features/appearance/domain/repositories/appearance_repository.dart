import 'dart:typed_data';

import '../entities/appearance.dart';

/// Appearance of the signed-in user. Implementations throw a `Failure`.
abstract interface class AppearanceRepository {
  /// The user's appearance, updated live. Missing values use the defaults.
  Stream<Appearance> watchAppearance();

  Future<void> saveTheme({
    required int colorValue,
    required AppearanceMode mode,
  });

  /// Saves the profile photo, or removes it when [bytes] is null.
  Future<void> setPhoto(Uint8List? bytes);

  /// Saves the home banner, or removes it when [bytes] is null.
  Future<void> setBanner(Uint8List? bytes);
}
