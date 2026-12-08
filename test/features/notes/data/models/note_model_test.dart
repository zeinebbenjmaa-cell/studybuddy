import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/features/notes/data/models/note_model.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';

void main() {
  test('fromMap reads every field', () {
    final updatedAt = DateTime(2026, 3, 1, 10);
    final summaryUpdatedAt = DateTime(2026, 3, 1, 11);
    final model = NoteModel.fromMap(
      subjectId: 's1',
      id: 'n1',
      map: {
        'title': 'TCP',
        'content': 'Three-way handshake',
        'summary': '- SYN',
        'updatedAt': Timestamp.fromDate(updatedAt),
        'summaryUpdatedAt': Timestamp.fromDate(summaryUpdatedAt),
      },
    );

    expect(
      model.toEntity(),
      Note(
        id: 'n1',
        subjectId: 's1',
        title: 'TCP',
        content: 'Three-way handshake',
        summary: '- SYN',
        updatedAt: updatedAt,
        summaryUpdatedAt: summaryUpdatedAt,
      ),
    );
  });

  test('fromMap falls back for missing fields', () {
    final model = NoteModel.fromMap(subjectId: 's1', id: 'n1', map: {});

    expect(model.title, '');
    expect(model.content, '');
    expect(model.summary, isNull);
    expect(model.updatedAt, isNotNull);
    expect(model.summaryUpdatedAt, isNull);
  });

  test('toMap writes title and content', () {
    const model = NoteModel(
      id: 'n1',
      subjectId: 's1',
      title: 'TCP',
      content: 'Body',
    );

    expect(model.toMap(), {'title': 'TCP', 'content': 'Body'});
  });
}
