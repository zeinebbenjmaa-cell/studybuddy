import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/note.dart';

/// Firestore shape of `users/{uid}/subjects/{subjectId}/notes/{noteId}`.
class NoteModel {
  const NoteModel({
    required this.id,
    required this.subjectId,
    required this.title,
    required this.content,
    this.summary,
    this.updatedAt,
    this.summaryUpdatedAt,
  });

  factory NoteModel.fromMap({
    required String subjectId,
    required String id,
    required Map<String, Object?> map,
  }) {
    final updatedAt = map['updatedAt'];
    final summaryUpdatedAt = map['summaryUpdatedAt'];
    return NoteModel(
      id: id,
      subjectId: subjectId,
      title: map['title'] as String? ?? '',
      content: map['content'] as String? ?? '',
      summary: map['summary'] as String?,
      // A server timestamp is null locally until the write is confirmed.
      updatedAt: updatedAt is Timestamp ? updatedAt.toDate() : DateTime.now(),
      summaryUpdatedAt:
          summaryUpdatedAt is Timestamp ? summaryUpdatedAt.toDate() : null,
    );
  }

  final String id;
  final String subjectId;
  final String title;
  final String content;
  final String? summary;
  final DateTime? updatedAt;
  final DateTime? summaryUpdatedAt;

  /// Fields written on create and update. Timestamps are added by the
  /// repository as server timestamps.
  Map<String, Object?> toMap() => {'title': title, 'content': content};

  Note toEntity() => Note(
        id: id,
        subjectId: subjectId,
        title: title,
        content: content,
        summary: summary,
        updatedAt: updatedAt,
        summaryUpdatedAt: summaryUpdatedAt,
      );
}
