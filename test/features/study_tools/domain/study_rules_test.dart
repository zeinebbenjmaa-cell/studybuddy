import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/study_tools/domain/study_rules.dart';

void main() {
  test('AI tools need at least 200 characters', () {
    expect(StudyRules.canUseAi('a' * 199), isFalse);
    expect(StudyRules.canUseAi('a' * 200), isTrue);
  });

  group('isSummaryOutdated', () {
    Note note({DateTime? updatedAt, DateTime? summaryUpdatedAt}) => Note(
          id: 'n1',
          subjectId: 's1',
          title: 'TCP',
          content: '',
          summary: '• point',
          updatedAt: updatedAt,
          summaryUpdatedAt: summaryUpdatedAt,
        );

    test('is true when the note was edited after the summary', () {
      expect(
        StudyRules.isSummaryOutdated(
          note(
            updatedAt: DateTime(2026, 3, 2),
            summaryUpdatedAt: DateTime(2026, 3, 1),
          ),
        ),
        isTrue,
      );
    });

    test('is false when the summary is newer than the note', () {
      expect(
        StudyRules.isSummaryOutdated(
          note(
            updatedAt: DateTime(2026, 3, 1),
            summaryUpdatedAt: DateTime(2026, 3, 2),
          ),
        ),
        isFalse,
      );
    });

    test('is false when a date is missing', () {
      expect(StudyRules.isSummaryOutdated(note()), isFalse);
    });
  });
}
