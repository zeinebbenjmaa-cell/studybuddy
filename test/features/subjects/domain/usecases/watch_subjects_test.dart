import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/subjects/domain/entities/subject.dart';
import 'package:studybuddy/features/subjects/domain/usecases/watch_subjects.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockSubjectsRepository repository;
  late WatchSubjects watchSubjects;
  final subject = Subject(
    id: 's1',
    name: 'Networks',
    colorValue: 0xFF3F51B5,
    createdAt: DateTime(2026),
  );

  setUp(() {
    repository = MockSubjectsRepository();
    watchSubjects = WatchSubjects(repository);
  });

  test('emits the repository subject lists', () {
    when(() => repository.watchSubjects()).thenAnswer(
      (_) => Stream.value([subject]),
    );

    expect(watchSubjects(), emits([subject]));
  });

  test('forwards stream failures', () {
    when(() => repository.watchSubjects()).thenAnswer(
      (_) => Stream.error(const NetworkFailure('No connection. Try again.')),
    );

    expect(watchSubjects(), emitsError(isA<NetworkFailure>()));
  });
}
