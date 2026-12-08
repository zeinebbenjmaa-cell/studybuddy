import 'package:equatable/equatable.dart';

class Note extends Equatable {
  const Note({
    required this.id,
    required this.subjectId,
    required this.title,
    required this.content,
    this.summary,
    this.updatedAt,
    this.summaryUpdatedAt,
  });

  final String id;
  final String subjectId;
  final String title;
  final String content;

  /// AI summary, set by F3.
  final String? summary;
  final DateTime? updatedAt;

  /// When [summary] was generated.
  final DateTime? summaryUpdatedAt;

  @override
  List<Object?> get props =>
      [id, subjectId, title, content, summary, updatedAt, summaryUpdatedAt];
}
