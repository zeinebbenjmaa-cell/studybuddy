import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/summary_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/summary_state.dart';

import '../../../../helpers/fixtures.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockSummarizeNote summarizeNote;

  setUp(() => summarizeNote = MockSummarizeNote());

  group('show', () {
    blocTest<SummaryCubit, SummaryState>(
      'emits [idle] for a note without a summary',
      build: () => SummaryCubit(summarizeNote),
      act: (cubit) => cubit.show(longNote),
      expect: () => const [SummaryState(status: SummaryStatus.idle)],
    );

    final saved = Note(
      id: 'n1',
      subjectId: 's1',
      title: 'TCP',
      content: 'a' * 200,
      summary: '• a',
      updatedAt: DateTime(2026, 3, 2),
      summaryUpdatedAt: DateTime(2026, 3, 1),
    );

    blocTest<SummaryCubit, SummaryState>(
      'shows a saved summary at once and flags an edited note',
      build: () => SummaryCubit(summarizeNote),
      act: (cubit) => cubit.show(saved),
      expect: () => [
        SummaryState(
          status: SummaryStatus.success,
          summary: '• a',
          generatedAt: DateTime(2026, 3, 1),
          noteChanged: true,
        ),
      ],
    );
  });

  group('generate', () {
    blocTest<SummaryCubit, SummaryState>(
      'emits [loading, success] with the new summary',
      setUp: () =>
          when(() => summarizeNote(longNote)).thenAnswer((_) async => '• a'),
      build: () => SummaryCubit(summarizeNote),
      act: (cubit) => cubit.generate(longNote),
      expect: () => [
        const SummaryState(status: SummaryStatus.loading),
        isA<SummaryState>()
            .having((s) => s.status, 'status', SummaryStatus.success)
            .having((s) => s.summary, 'summary', '• a')
            .having((s) => s.generatedAt, 'generatedAt', isNotNull)
            .having((s) => s.noteChanged, 'noteChanged', isFalse),
      ],
    );

    blocTest<SummaryCubit, SummaryState>(
      'emits [loading, failure] when generation fails',
      setUp: () => when(
        () => summarizeNote(longNote),
      ).thenThrow(const AiFailure("AI couldn't generate this. Try again.")),
      build: () => SummaryCubit(summarizeNote),
      act: (cubit) => cubit.generate(longNote),
      expect: () => const [
        SummaryState(status: SummaryStatus.loading),
        SummaryState(
          status: SummaryStatus.failure,
          errorMessage: "AI couldn't generate this. Try again.",
        ),
      ],
    );
  });
}
