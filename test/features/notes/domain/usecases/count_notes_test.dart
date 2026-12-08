import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/usecases/count_notes.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockNotesRepository repository;
  late CountNotes countNotes;

  setUp(() {
    repository = MockNotesRepository();
    countNotes = CountNotes(repository);
  });

  test('returns the number of notes in the subject', () async {
    when(() => repository.countNotes('s1')).thenAnswer((_) async => 3);

    expect(await countNotes('s1'), 3);
  });

  test('throws the repository failure', () async {
    when(
      () => repository.countNotes('s1'),
    ).thenThrow(const NetworkFailure('No connection. Try again.'));

    expect(() => countNotes('s1'), throwsA(isA<NetworkFailure>()));
  });
}
