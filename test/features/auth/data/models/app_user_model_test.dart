import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/features/auth/data/models/app_user_model.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';

void main() {
  const model = AppUserModel(
    id: 'uid1',
    email: 'a@b.co',
    displayName: 'Amira',
  );

  test('fromMap reads the users/{uid} fields', () {
    final result = AppUserModel.fromMap('uid1', {
      'displayName': 'Amira',
      'email': 'a@b.co',
    });

    expect(result.toEntity(), model.toEntity());
  });

  test('fromMap falls back to empty strings for missing fields', () {
    final result = AppUserModel.fromMap('uid1', {});

    expect(
      result.toEntity(),
      const AppUser(id: 'uid1', email: '', displayName: ''),
    );
  });

  test('toMap writes displayName and email', () {
    expect(model.toMap(), {'displayName': 'Amira', 'email': 'a@b.co'});
  });
}
