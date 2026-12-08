import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/study_tools/domain/usecases/summarize_note.dart';

import '../../../../helpers/fixtures.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockStudyAiRepository ai;
  late MockNotesRepository notes;
  late SummarizeNote summarizeNote;

  setUp(() {
    ai = MockStudyAiRepository();
    notes = MockNotesRepository();
    summarizeNote = SummarizeNote(ai, notes);
  });

  When<Future<void>> stubSave() => when(
        () => notes.updateSummary(
          subjectId: any(named: 'subjectId'),
          noteId: any(named: 'noteId'),
          summary: any(named: 'summary'),
        ),
      );

  test('generates the summary and saves it on the note', () async {
    when(() => ai.summarize(longNote)).thenAnswer((_) async => '• a\n• b\n• c');
    stubSave().thenAnswer((_) async {});

    final summary = await summarizeNote(longNote);

    expect(summary, '• a\n• b\n• c');
    verify(
      () => notes.updateSummary(
        subjectId: 's1',
        noteId: 'n1',
        summary: '• a\n• b\n• c',
      ),
    ).called(1);
  });

  test('throws AiFailure and saves nothing when generation fails', () async {
    when(
      () => ai.summarize(longNote),
    ).thenThrow(const AiFailure("AI couldn't generate this. Try again."));

    await expectLater(
      () => summarizeNote(longNote),
      throwsA(isA<AiFailure>()),
    );
    verifyNever(
      () => notes.updateSummary(
        subjectId: any(named: 'subjectId'),
        noteId: any(named: 'noteId'),
        summary: any(named: 'summary'),
      ),
    );
  });

  test('rejects a note shorter than 200 characters', () async {
    await expectLater(
      () => summarizeNote(shortNote),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(() => ai.summarize(shortNote));
  });
}
