import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/features/notes/domain/note_rules.dart';

void main() {
  test('accepts a 1 to 80 character title', () {
    expect(NoteRules.validateTitle('A'), isNull);
    expect(NoteRules.validateTitle('a' * 80), isNull);
  });

  test('rejects an empty or 81-character title', () {
    expect(NoteRules.validateTitle('  '), isNotNull);
    expect(NoteRules.validateTitle('a' * 81), isNotNull);
  });

  test('accepts content up to 20 000 characters and rejects more', () {
    expect(NoteRules.validateContent(''), isNull);
    expect(NoteRules.validateContent('a' * 20000), isNull);
    expect(NoteRules.validateContent('a' * 20001), isNotNull);
  });
}
