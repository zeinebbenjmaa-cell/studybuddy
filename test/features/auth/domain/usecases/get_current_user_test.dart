import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/usecases/get_current_user.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockAuthRepository repository;
  late GetCurrentUser getCurrentUser;
  const user = AppUser(id: '1', email: 'a@b.co', displayName: 'Amira');

  setUp(() {
    repository = MockAuthRepository();
    getCurrentUser = GetCurrentUser(repository);
  });

  test('returns the signed-in user', () {
    when(() => repository.currentUser()).thenReturn(user);

    expect(getCurrentUser(), user);
  });

  test('returns null when signed out', () {
    when(() => repository.currentUser()).thenReturn(null);

    expect(getCurrentUser(), isNull);
  });
}
