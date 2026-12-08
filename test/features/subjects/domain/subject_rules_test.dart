import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/features/subjects/domain/subject_rules.dart';

void main() {
  test('accepts a 1 to 40 character name after trimming', () {
    expect(SubjectRules.validateName(' A '), isNull);
    expect(SubjectRules.validateName('a' * 40), isNull);
  });

  test('rejects an empty or 41-character name', () {
    expect(SubjectRules.validateName('   '), isNotNull);
    expect(SubjectRules.validateName('a' * 41), isNotNull);
  });

  test('palette has 8 distinct colors', () {
    expect(SubjectRules.palette.toSet(), hasLength(8));
  });
}
