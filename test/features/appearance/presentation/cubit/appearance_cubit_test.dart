import 'dart:async';
import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/appearance/domain/entities/appearance.dart';
import 'package:studybuddy/features/appearance/presentation/cubit/appearance_cubit.dart';
import 'package:studybuddy/features/appearance/presentation/cubit/appearance_state.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockWatchAuthState watchAuthState;
  late MockWatchAppearance watchAppearance;
  late MockSaveTheme saveTheme;
  late MockSetProfilePhoto setProfilePhoto;
  late MockSetHomeBanner setHomeBanner;
  const user = AppUser(id: 'u1', email: 'a@b.co', displayName: 'Sam');
  const blue = Appearance(colorValue: 0xFF378ADD, mode: AppearanceMode.dark);
  final photo = Uint8List.fromList([7, 7]);

  setUpAll(() => registerFallbackValue(AppearanceMode.system));

  setUp(() {
    watchAuthState = MockWatchAuthState();
    watchAppearance = MockWatchAppearance();
    saveTheme = MockSaveTheme();
    setProfilePhoto = MockSetProfilePhoto();
    setHomeBanner = MockSetHomeBanner();
  });

  AppearanceCubit buildCubit() => AppearanceCubit(
        watchAuthState,
        watchAppearance,
        saveTheme,
        setProfilePhoto,
        setHomeBanner,
      );

  group('start', () {
    blocTest<AppearanceCubit, AppearanceState>(
      "emits the signed-in user's appearance",
      setUp: () {
        when(() => watchAuthState()).thenAnswer((_) => Stream.value(user));
        when(() => watchAppearance()).thenAnswer((_) => Stream.value(blue));
      },
      build: buildCubit,
      act: (cubit) => cubit.start(),
      expect: () => const [AppearanceState(appearance: blue)],
    );

    blocTest<AppearanceCubit, AppearanceState>(
      'goes back to the defaults after signing out',
      setUp: () {
        when(() => watchAuthState())
            .thenAnswer((_) => Stream.fromIterable([user, null]));
        when(() => watchAppearance()).thenAnswer((_) => Stream.value(blue));
      },
      build: buildCubit,
      act: (cubit) => cubit.start(),
      wait: const Duration(milliseconds: 10),
      expect: () => const [
        AppearanceState(appearance: blue),
        AppearanceState(),
      ],
    );
  });

  group('setColor', () {
    blocTest<AppearanceCubit, AppearanceState>(
      'shows the color at once and saves it with the current mode',
      setUp: () => when(
        () => saveTheme(
          colorValue: any(named: 'colorValue'),
          mode: any(named: 'mode'),
        ),
      ).thenAnswer((_) async {}),
      build: buildCubit,
      seed: () => const AppearanceState(appearance: blue),
      act: (cubit) => cubit.setColor(0xFFD85A30),
      expect: () => [
        AppearanceState(appearance: blue.copyWith(colorValue: 0xFFD85A30)),
      ],
      verify: (_) => verify(
        () => saveTheme(colorValue: 0xFFD85A30, mode: AppearanceMode.dark),
      ),
    );

    blocTest<AppearanceCubit, AppearanceState>(
      'goes back and emits the error when saving fails',
      setUp: () => when(
        () => saveTheme(
          colorValue: any(named: 'colorValue'),
          mode: any(named: 'mode'),
        ),
      ).thenThrow(const NetworkFailure('No connection. Try again.')),
      build: buildCubit,
      seed: () => const AppearanceState(appearance: blue),
      act: (cubit) => cubit.setColor(0xFFD85A30),
      expect: () => [
        AppearanceState(appearance: blue.copyWith(colorValue: 0xFFD85A30)),
        const AppearanceState(
          appearance: blue,
          actionError: 'No connection. Try again.',
        ),
        const AppearanceState(appearance: blue),
      ],
    );
  });

  blocTest<AppearanceCubit, AppearanceState>(
    'setMode shows and saves the mode',
    setUp: () => when(
      () => saveTheme(
        colorValue: any(named: 'colorValue'),
        mode: any(named: 'mode'),
      ),
    ).thenAnswer((_) async {}),
    build: buildCubit,
    act: (cubit) => cubit.setMode(AppearanceMode.light),
    expect: () => const [
      AppearanceState(appearance: Appearance(mode: AppearanceMode.light)),
    ],
  );

  group('pictures', () {
    blocTest<AppearanceCubit, AppearanceState>(
      'setPhoto shows and saves the photo',
      setUp: () => when(() => setProfilePhoto(photo)).thenAnswer((_) async {}),
      build: buildCubit,
      act: (cubit) => cubit.setPhoto(photo),
      expect: () => [AppearanceState(appearance: Appearance(photo: photo))],
      verify: (_) => verify(() => setProfilePhoto(photo)),
    );

    blocTest<AppearanceCubit, AppearanceState>(
      'setBanner(null) removes the banner',
      setUp: () => when(() => setHomeBanner(null)).thenAnswer((_) async {}),
      build: buildCubit,
      seed: () => AppearanceState(appearance: Appearance(banner: photo)),
      act: (cubit) => cubit.setBanner(null),
      expect: () => const [AppearanceState()],
    );

    blocTest<AppearanceCubit, AppearanceState>(
      'a refused picture goes back and emits the error',
      setUp: () => when(() => setProfilePhoto(photo)).thenThrow(
        const ValidationFailure('This picture is too big. Try another one.'),
      ),
      build: buildCubit,
      act: (cubit) => cubit.setPhoto(photo),
      expect: () => [
        AppearanceState(appearance: Appearance(photo: photo)),
        const AppearanceState(
          actionError: 'This picture is too big. Try another one.',
        ),
        const AppearanceState(),
      ],
    );
  });
}
