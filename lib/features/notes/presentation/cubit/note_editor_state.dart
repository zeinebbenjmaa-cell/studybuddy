import 'package:equatable/equatable.dart';

import '../../domain/entities/note.dart';

enum NoteEditorStatus {
  initial,
  loading,
  loadFailure,
  editing,
  saving,
  saved,
  deleted,
  notFound,
  failure,
}

class NoteEditorState extends Equatable {
  const NoteEditorState({
    this.status = NoteEditorStatus.initial,
    this.note,
    this.errorMessage,
  });

  final NoteEditorStatus status;

  /// The note being edited, or null for a new note.
  final Note? note;
  final String? errorMessage;

  NoteEditorState copyWith({NoteEditorStatus? status, String? errorMessage}) =>
      NoteEditorState(
        status: status ?? this.status,
        note: note,
        errorMessage: errorMessage,
      );

  @override
  List<Object?> get props => [status, note, errorMessage];
}
