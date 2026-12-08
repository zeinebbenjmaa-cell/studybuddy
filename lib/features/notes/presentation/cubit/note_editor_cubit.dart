import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/usecases/create_note.dart';
import '../../domain/usecases/delete_note.dart';
import '../../domain/usecases/get_note.dart';
import '../../domain/usecases/update_note.dart';
import 'note_editor_state.dart';

class NoteEditorCubit extends Cubit<NoteEditorState> {
  NoteEditorCubit(
    this._getNote,
    this._createNote,
    this._updateNote,
    this._deleteNote,
  ) : super(const NoteEditorState());

  final GetNote _getNote;
  final CreateNote _createNote;
  final UpdateNote _updateNote;
  final DeleteNote _deleteNote;
  String _subjectId = '';

  /// Opens a new note when [noteId] is null, otherwise loads the note.
  Future<void> load({required String subjectId, String? noteId}) async {
    _subjectId = subjectId;
    if (noteId == null) {
      emit(const NoteEditorState(status: NoteEditorStatus.editing));
      return;
    }
    emit(const NoteEditorState(status: NoteEditorStatus.loading));
    try {
      final note = await _getNote(subjectId: subjectId, noteId: noteId);
      if (isClosed) return;
      emit(NoteEditorState(status: NoteEditorStatus.editing, note: note));
    } on NotFoundFailure catch (f) {
      if (isClosed) return;
      emit(
        NoteEditorState(
          status: NoteEditorStatus.notFound,
          errorMessage: f.message,
        ),
      );
    } on Failure catch (f) {
      if (isClosed) return;
      emit(
        NoteEditorState(
          status: NoteEditorStatus.loadFailure,
          errorMessage: f.message,
        ),
      );
    }
  }

  Future<void> save({required String title, required String content}) {
    final note = state.note;
    return _run(
      NoteEditorStatus.saved,
      () => note == null
          ? _createNote(subjectId: _subjectId, title: title, content: content)
          : _updateNote(
              subjectId: note.subjectId,
              noteId: note.id,
              title: title,
              content: content,
            ),
    );
  }

  Future<void> delete() async {
    final note = state.note;
    if (note == null) return;
    return _run(
      NoteEditorStatus.deleted,
      () => _deleteNote(subjectId: note.subjectId, noteId: note.id),
    );
  }

  Future<void> _run(
    NoteEditorStatus done,
    Future<void> Function() action,
  ) async {
    emit(state.copyWith(status: NoteEditorStatus.saving));
    try {
      await action();
      if (isClosed) return;
      emit(state.copyWith(status: done));
    } on NotFoundFailure catch (f) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: NoteEditorStatus.notFound,
          errorMessage: f.message,
        ),
      );
    } on Failure catch (f) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: NoteEditorStatus.failure,
          errorMessage: f.message,
        ),
      );
    } catch (_) {
      // Safety net: an unexpected error must never leave Save spinning.
      if (isClosed) return;
      emit(
        state.copyWith(
          status: NoteEditorStatus.failure,
          errorMessage: 'Something went wrong. Try again.',
        ),
      );
    }
  }
}
