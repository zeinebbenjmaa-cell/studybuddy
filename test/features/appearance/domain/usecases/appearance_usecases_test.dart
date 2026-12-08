import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/appearance/domain/appearance_rules.dart';
import 'package:studybuddy/features/appearance/domain/entities/appearance.dart';
import 'package:studybuddy/features/appearance/domain/usecases/save_theme.dart';
import 'package:studybuddy/features/appearance/domain/usecases/set_home_banner.dart';
import 'package:studybuddy/features/appearance/domain/usecases/set_profile_photo.dart';
import 'package:studybuddy/features/appearance/domain/usecases/watch_appearance.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockAppearanceRepository repository;
  final small = Uint8List(1000);

  setUp(() => repository = MockAppearanceRepository());

  group('WatchAppearance', () {
    test('returns the repository stream', () {
      const appearance = Appearance(colorValue: 0xFF378ADD);
      when(() => repository.watchAppearance())
          .thenAnswer((_) => Stream.value(appearance));

      expect(WatchAppearance(repository)(), emits(appearance));
    });
  });

  group('SaveTheme', () {
    test('saves an opaque color and the mode', () async {
      when(
        () => repository.saveTheme(
          colorValue: any(named: 'colorValue'),
          mode: AppearanceMode.dark,
        ),
      ).thenAnswer((_) async {});

      await SaveTheme(repository)(
        colorValue: 0xFF123456,
        mode: AppearanceMode.dark,
      );

      verify(
        () => repository.saveTheme(
          colorValue: 0xFF123456,
          mode: AppearanceMode.dark,
        ),
      );
    });

    test('refuses a see-through color', () {
      expect(
        SaveTheme(repository)(
          colorValue: 0x80123456,
          mode: AppearanceMode.light,
        ),
        throwsA(isA<ValidationFailure>()),
      );
      verifyZeroInteractions(repository);
    });

    test('throws the repository failure', () {
      when(
        () => repository.saveTheme(
          colorValue: any(named: 'colorValue'),
          mode: AppearanceMode.light,
        ),
      ).thenThrow(const NetworkFailure('No connection. Try again.'));

      expect(
        SaveTheme(repository)(
          colorValue: AppearanceRules.defaultColor,
          mode: AppearanceMode.light,
        ),
        throwsA(isA<NetworkFailure>()),
      );
    });
  });

  group('SetProfilePhoto', () {
    test('saves a small photo', () async {
      when(() => repository.setPhoto(small)).thenAnswer((_) async {});
      await SetProfilePhoto(repository)(small);
      verify(() => repository.setPhoto(small));
    });

    test('removes the photo with null', () async {
      when(() => repository.setPhoto(null)).thenAnswer((_) async {});
      await SetProfilePhoto(repository)(null);
      verify(() => repository.setPhoto(null));
    });

    test('refuses a photo over the limit', () {
      expect(
        SetProfilePhoto(repository)(
          Uint8List(AppearanceRules.maxPhotoBytes + 1),
        ),
        throwsA(
          isA<ValidationFailure>().having(
            (f) => f.message,
            'message',
            AppearanceRules.tooBigMessage,
          ),
        ),
      );
      verifyZeroInteractions(repository);
    });
  });

  group('SetHomeBanner', () {
    test('saves a banner up to its own larger limit', () async {
      final banner = Uint8List(AppearanceRules.maxPhotoBytes + 1);
      when(() => repository.setBanner(banner)).thenAnswer((_) async {});
      await SetHomeBanner(repository)(banner);
      verify(() => repository.setBanner(banner));
    });

    test('refuses a banner over the limit', () {
      expect(
        SetHomeBanner(repository)(
          Uint8List(AppearanceRules.maxBannerBytes + 1),
        ),
        throwsA(isA<ValidationFailure>()),
      );
      verifyZeroInteractions(repository);
    });
  });
}
