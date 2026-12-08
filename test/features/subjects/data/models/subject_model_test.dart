import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/features/subjects/data/models/subject_model.dart';
import 'package:studybuddy/features/subjects/domain/entities/subject.dart';

void main() {
  test('fromMap reads name, color and createdAt', () {
    final createdAt = DateTime(2026, 3, 1);
    final model = SubjectModel.fromMap('s1', {
      'name': 'Networks',
      'colorValue': 0xFF3F51B5,
      'createdAt': Timestamp.fromDate(createdAt),
    });

    expect(
      model.toEntity(),
      Subject(
        id: 's1',
        name: 'Networks',
        colorValue: 0xFF3F51B5,
        createdAt: createdAt,
      ),
    );
  });

  test('fromMap uses now for a createdAt not yet set by the server', () {
    final before = DateTime.now();
    final model = SubjectModel.fromMap('s1', {
      'name': 'Networks',
      'colorValue': 0xFF3F51B5,
    });

    expect(model.createdAt.isBefore(before), isFalse);
  });

  test('toMap writes name and colorValue', () {
    final model = SubjectModel(
      id: 's1',
      name: 'Networks',
      colorValue: 0xFF3F51B5,
      createdAt: DateTime(2026),
    );

    expect(model.toMap(), {'name': 'Networks', 'colorValue': 0xFF3F51B5});
  });
}
