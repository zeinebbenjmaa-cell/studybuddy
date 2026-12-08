import 'dart:async';
import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/subjects/domain/entities/subject.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/subjects_cubit.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/subjects_state.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockWatchSubjects watchSubjects;
  late MockCreateSubject createSubject;
  late MockRenameSubject renameSubject;
  late MockDeleteSubject deleteSubject;
  late MockCountNotes countNotes;
  late MockSetSubjectCover setSubjectCover;
  final subject = Subject(
    id: 's1',
    name: 'Networks',
    colorValue: 0xFF3F51B5,
    createdAt: DateTime(2026),
  );

  setUp(() {
    watchSubjects = MockWatchSubjects();
    createSubject = MockCreateSubject();
    renameSubject = MockRenameSubject();
    deleteSubject = MockDeleteSubject();
    countNotes = MockCountNotes();
    setSubjectCover = MockSetSubjectCover();
  });

  SubjectsCubit buildCubit() => SubjectsCubit(
        watchSubjects,
        createSubject,
        renameSubject,
        deleteSubject,
        countNotes,
        setSubjectCover,
      );

  group('start', () {
    blocTest<SubjectsCubit, SubjectsState>(
      'emits [loading, success] with the streamed subjects',
      setUp: () => when(
        () => watchSubjects(),
      ).thenAnswer((_) => Stream.value([subject])),
      build: buildCubit,
      act: (cubit) => cubit.start(),
      expect: () => [
        const SubjectsState(status: SubjectsStatus.loading),
        SubjectsState(status: SubjectsStatus.success, subjects: [subject]),
      ],
    );

    blocTest<SubjectsCubit, SubjectsState>(
      'emits [loading, failure] when the stream fails',
      setUp: () => when(() => watchSubjects()).thenAnswer(
        (_) => Stream.error(const NetworkFailure('No connection. Try again.')),
      ),
      build: buildCubit,
      act: (cubit) => cubit.start(),
      expect: () => const [
        SubjectsState(status: SubjectsStatus.loading),
        SubjectsState(
          status: SubjectsStatus.failure,
          errorMessage: 'No connection. Try again.',
        ),
      ],
    );
  });

  group('createSubject', () {
    blocTest<SubjectsCubit, SubjectsState>(
      'emits nothing when creation succeeds (the stream updates the list)',
      setUp: () => when(
        () => createSubject(
          name: any(named: 'name'),
          colorValue: any(named: 'colorValue'),
        ),
      ).thenAnswer((_) async {}),
      build: buildCubit,
      act: (cubit) => cubit.createSubject(name: 'Networks', colorValue: 1),
      expect: () => const <SubjectsState>[],
      verify: (_) => verify(
        () => createSubject(name: 'Networks', colorValue: 1),
      ).called(1),
    );

    blocTest<SubjectsCubit, SubjectsState>(
      'emits the action error, then clears it, when creation fails',
      setUp: () => when(
        () => createSubject(
          name: any(named: 'name'),
          colorValue: any(named: 'colorValue'),
        ),
      ).thenThrow(const NetworkFailure('No connection. Try again.')),
      build: buildCubit,
      act: (cubit) => cubit.createSubject(name: 'Networks', colorValue: 1),
      expect: () => const [
        SubjectsState(actionError: 'No connection. Try again.'),
        SubjectsState(),
      ],
    );
  });

  group('renameSubject', () {
    blocTest<SubjectsCubit, SubjectsState>(
      'emits nothing when renaming succeeds',
      setUp: () => when(
        () => renameSubject(
          subjectId: any(named: 'subjectId'),
          name: any(named: 'name'),
        ),
      ).thenAnswer((_) async {}),
      build: buildCubit,
      act: (cubit) => cubit.renameSubject(subjectId: 's1', name: 'Algebra'),
      expect: () => const <SubjectsState>[],
    );

    blocTest<SubjectsCubit, SubjectsState>(
      'emits the action error when renaming fails',
      setUp: () => when(
        () => renameSubject(
          subjectId: any(named: 'subjectId'),
          name: any(named: 'name'),
        ),
      ).thenThrow(const ValidationFailure('Name must be 1 to 40 characters')),
      build: buildCubit,
      act: (cubit) => cubit.renameSubject(subjectId: 's1', name: ''),
      expect: () => const [
        SubjectsState(actionError: 'Name must be 1 to 40 characters'),
        SubjectsState(),
      ],
    );
  });

  group('deleteSubject', () {
    blocTest<SubjectsCubit, SubjectsState>(
      'deletes through the use case',
      setUp: () => when(() => deleteSubject(any())).thenAnswer((_) async {}),
      build: buildCubit,
      act: (cubit) => cubit.deleteSubject('s1'),
      expect: () => const <SubjectsState>[],
      verify: (_) => verify(() => deleteSubject('s1')).called(1),
    );

    blocTest<SubjectsCubit, SubjectsState>(
      'emits the action error when deleting fails',
      setUp: () => when(
        () => deleteSubject(any()),
      ).thenThrow(const NetworkFailure('No connection. Try again.')),
      build: buildCubit,
      act: (cubit) => cubit.deleteSubject('s1'),
      expect: () => const [
        SubjectsState(actionError: 'No connection. Try again.'),
        SubjectsState(),
      ],
    );
  });

  group('setCover', () {
    final bytes = Uint8List.fromList([1, 2, 3]);

    blocTest<SubjectsCubit, SubjectsState>(
      'saves the cover and emits nothing (the stream shows it)',
      setUp: () => when(
        () => setSubjectCover(
          subjectId: any(named: 'subjectId'),
          bytes: any(named: 'bytes'),
        ),
      ).thenAnswer((_) async {}),
      build: buildCubit,
      act: (cubit) => cubit.setCover('s1', bytes),
      expect: () => const <SubjectsState>[],
      verify: (_) =>
          verify(() => setSubjectCover(subjectId: 's1', bytes: bytes)),
    );

    blocTest<SubjectsCubit, SubjectsState>(
      'emits the action error when the picture is refused',
      setUp: () => when(
        () => setSubjectCover(
          subjectId: any(named: 'subjectId'),
          bytes: any(named: 'bytes'),
        ),
      ).thenThrow(
        const ValidationFailure('This picture is too big. Try another one.'),
      ),
      build: buildCubit,
      act: (cubit) => cubit.setCover('s1', bytes),
      expect: () => const [
        SubjectsState(
          actionError: 'This picture is too big. Try another one.',
        ),
        SubjectsState(),
      ],
    );
  });

  group('countNotes', () {
    test('returns the count', () async {
      when(() => countNotes('s1')).thenAnswer((_) async => 4);

      expect(await buildCubit().countNotes('s1'), 4);
    });

    test('returns null when counting fails', () async {
      when(
        () => countNotes('s1'),
      ).thenThrow(const NetworkFailure('No connection. Try again.'));

      expect(await buildCubit().countNotes('s1'), isNull);
    });
  });

  test('stops listening when closed', () async {
    final controller = StreamController<List<Subject>>();
    when(() => watchSubjects()).thenAnswer((_) => controller.stream);
    final cubit = buildCubit();
    await cubit.start();

    await cubit.close();

    expect(controller.hasListener, isFalse);
    await controller.close();
  });
}
