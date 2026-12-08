import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/features/study_tools/data/study_prompts.dart';

void main() {
  const title = 'TCP handshake';
  const content = 'SYN, SYN-ACK, ACK';

  final prompts = {
    'summary': StudyPrompts.summary(title: title, content: content),
    'quiz': StudyPrompts.quiz(title: title, content: content),
    'flashcards': StudyPrompts.flashcards(title: title, content: content),
  };

  prompts.forEach((name, prompt) {
    test('$name prompt contains the title and content', () {
      expect(prompt, contains(title));
      expect(prompt, contains(content));
    });

    test("$name prompt asks for the note's language", () {
      expect(prompt, contains('same language as the note'));
    });
  });

  test('flashcards prompt asks for backs of at most 30 words', () {
    expect(prompts['flashcards'], contains('30 words'));
  });
}
