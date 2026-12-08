import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/features/study_tools/data/repositories/study_ai_repository_impl.dart';
import 'package:studybuddy/features/study_tools/data/study_ai_parser.dart';

void main() {
  const busy = 'AI is busy right now. Try again later.';

  test('maps a quota error to the busy message', () {
    expect(
      StudyAiRepositoryImpl.failureFor(QuotaExceeded('quota')).message,
      busy,
    );
  });

  test('maps a server error to the busy message', () {
    expect(
      StudyAiRepositoryImpl.failureFor(ServerException('down')).message,
      busy,
    );
  });

  test('maps any other exception to the generic AI message', () {
    expect(
      StudyAiRepositoryImpl.failureFor(Exception('network')).message,
      StudyAiParser.invalidAnswer,
    );
  });

  test('maps an unexpected Error (not an Exception) too, so nothing hangs', () {
    expect(
      StudyAiRepositoryImpl.failureFor(StateError('boom')).message,
      StudyAiParser.invalidAnswer,
    );
  });
}
