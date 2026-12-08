import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/appearance/domain/appearance_rules.dart';
import 'package:studybuddy/features/subjects/domain/usecases/set_subject_cover.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockSubjectsRepository repository;
  late SetSubjectCover setCover;

  setUp(() {
    repository = MockSubjectsRepository();
    setCover = SetSubjectCover(repository);
  });

  test('saves a small cover', () async {
    final bytes = Uint8List(500);
    when(() => repository.setCover(subjectId: 's1', bytes: bytes))
        .thenAnswer((_) async {});

    await setCover(subjectId: 's1', bytes: bytes);

    verify(() => repository.setCover(subjectId: 's1', bytes: bytes));
  });

  test('removes the cover with null', () async {
    when(() => repository.setCover(subjectId: 's1')).thenAnswer((_) async {});

    await setCover(subjectId: 's1');

    verify(() => repository.setCover(subjectId: 's1'));
  });

  test('refuses a cover over the limit', () {
    expect(
      setCover(
        subjectId: 's1',
        bytes: Uint8List(AppearanceRules.maxPhotoBytes + 1),
      ),
      throwsA(isA<ValidationFailure>()),
    );
    verifyZeroInteractions(repository);
  });

  test('throws the repository failure', () {
    when(() => repository.setCover(subjectId: 's1'))
        .thenThrow(const NetworkFailure('No connection. Try again.'));

    expect(setCover(subjectId: 's1'), throwsA(isA<NetworkFailure>()));
  });
}
