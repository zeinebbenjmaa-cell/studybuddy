import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/study_tools/domain/entities/flashcard.dart';
import 'package:studybuddy/features/study_tools/domain/entities/quiz_question.dart';

/// A note long enough (200 characters) for the AI tools.
final longNote = Note(
  id: 'n1',
  subjectId: 's1',
  title: 'TCP',
  content: 'a' * 200,
  updatedAt: DateTime(2026, 3, 1),
);

/// A note too short (199 characters) for the AI tools.
final shortNote = Note(
  id: 'n2',
  subjectId: 's1',
  title: 'UDP',
  content: 'a' * 199,
);

/// 5 questions; the correct answer of question i is option i % 4.
final fiveQuestions = [
  for (var i = 0; i < 5; i++)
    QuizQuestion(
      question: 'Question $i',
      options: const ['A', 'B', 'C', 'D'],
      correctIndex: i % 4,
      explanation: 'Because $i',
    ),
];

final eightCards = [
  for (var i = 0; i < 8; i++) Flashcard(front: 'Front $i', back: 'Back $i'),
];
