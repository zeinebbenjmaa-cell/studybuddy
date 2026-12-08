import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/study_hub_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/study_hub_state.dart';

import '../../../../helpers/fixtures.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockGetNote getNote;

  setUp(() => getNote = MockGetNote());

  blocTest<StudyHubCubit, StudyHubState>(
    'emits [loading, success] with the note',
    setUp: () => when(
      () => getNote(subjectId: 's1', noteId: 'n1'),
    ).thenAnswer((_) async => longNote),
    build: () => StudyHubCubit(getNote),
    act: (cubit) => cubit.load(subjectId: 's1', noteId: 'n1'),
    expect: () => [
      const StudyHubState(status: StudyHubStatus.loading),
      StudyHubState(status: StudyHubStatus.success, note: longNote),
    ],
  );

  blocTest<StudyHubCubit, StudyHubState>(
    'emits [loading, failure] when the note cannot be loaded',
    setUp: () => when(
      () => getNote(subjectId: 's1', noteId: 'n1'),
    ).thenThrow(const NotFoundFailure('This note was deleted')),
    build: () => StudyHubCubit(getNote),
    act: (cubit) => cubit.load(subjectId: 's1', noteId: 'n1'),
    expect: () => const [
      StudyHubState(status: StudyHubStatus.loading),
      StudyHubState(
        status: StudyHubStatus.failure,
        errorMessage: 'This note was deleted',
      ),
    ],
  );
}
