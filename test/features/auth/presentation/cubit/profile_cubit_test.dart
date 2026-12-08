import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/presentation/cubit/profile_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/profile_state.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockGetCurrentUser getCurrentUser;
  late MockUpdateDisplayName updateDisplayName;
  late MockSignOut signOut;
  const user = AppUser(id: '1', email: 'a@b.co', displayName: 'Amira');
  const renamed = AppUser(id: '1', email: 'a@b.co', displayName: 'Nour');

  setUp(() {
    getCurrentUser = MockGetCurrentUser();
    updateDisplayName = MockUpdateDisplayName();
    signOut = MockSignOut();
  });

  ProfileCubit buildCubit() =>
      ProfileCubit(getCurrentUser, updateDisplayName, signOut);

  group('load', () {
    blocTest<ProfileCubit, ProfileState>(
      'emits [loading, loaded] with the signed-in user',
      setUp: () => when(() => getCurrentUser()).thenReturn(user),
      build: buildCubit,
      act: (cubit) => cubit.load(),
      expect: () => const [
        ProfileState(status: ProfileStatus.loading),
        ProfileState(status: ProfileStatus.loaded, user: user),
      ],
    );

    blocTest<ProfileCubit, ProfileState>(
      'emits [loading, failure] when nobody is signed in',
      setUp: () => when(() => getCurrentUser()).thenReturn(null),
      build: buildCubit,
      act: (cubit) => cubit.load(),
      expect: () => const [
        ProfileState(status: ProfileStatus.loading),
        ProfileState(
          status: ProfileStatus.failure,
          errorMessage: 'You are signed out.',
        ),
      ],
    );
  });

  group('save', () {
    blocTest<ProfileCubit, ProfileState>(
      'emits [saving, saved] with the new name',
      setUp: () =>
          when(() => updateDisplayName(any())).thenAnswer((_) async => renamed),
      build: buildCubit,
      seed: () => const ProfileState(status: ProfileStatus.loaded, user: user),
      act: (cubit) => cubit.save('Nour'),
      expect: () => const [
        ProfileState(status: ProfileStatus.saving, user: user),
        ProfileState(status: ProfileStatus.saved, user: renamed),
      ],
    );

    blocTest<ProfileCubit, ProfileState>(
      'emits [saving, failure] and keeps the user when saving fails',
      setUp: () => when(
        () => updateDisplayName(any()),
      ).thenThrow(const NetworkFailure('No connection. Try again.')),
      build: buildCubit,
      seed: () => const ProfileState(status: ProfileStatus.loaded, user: user),
      act: (cubit) => cubit.save('Nour'),
      expect: () => const [
        ProfileState(status: ProfileStatus.saving, user: user),
        ProfileState(
          status: ProfileStatus.failure,
          user: user,
          errorMessage: 'No connection. Try again.',
        ),
      ],
    );
  });

  group('signOut', () {
    blocTest<ProfileCubit, ProfileState>(
      'emits [signedOut] when signing out succeeds',
      setUp: () => when(() => signOut()).thenAnswer((_) async {}),
      build: buildCubit,
      seed: () => const ProfileState(status: ProfileStatus.loaded, user: user),
      act: (cubit) => cubit.signOut(),
      expect: () => const [
        ProfileState(status: ProfileStatus.signedOut, user: user),
      ],
    );

    blocTest<ProfileCubit, ProfileState>(
      'emits [failure] when signing out fails',
      setUp: () => when(
        () => signOut(),
      ).thenThrow(const NetworkFailure('No connection. Try again.')),
      build: buildCubit,
      seed: () => const ProfileState(status: ProfileStatus.loaded, user: user),
      act: (cubit) => cubit.signOut(),
      expect: () => const [
        ProfileState(
          status: ProfileStatus.failure,
          user: user,
          errorMessage: 'No connection. Try again.',
        ),
      ],
    );
  });
}
