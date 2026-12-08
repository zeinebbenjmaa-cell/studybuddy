import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/note.dart';
import '../../domain/usecases/watch_notes.dart';
import 'notes_state.dart';

class NotesCubit extends Cubit<NotesState> {
  NotesCubit(this._watchNotes) : super(const NotesState());

  final WatchNotes _watchNotes;
  StreamSubscription<List<Note>>? _subscription;

  /// Starts (or restarts, for Retry) listening to the subject's notes.
  Future<void> watch(String subjectId) async {
    await _subscription?.cancel();
    if (isClosed) return;
    emit(const NotesState(status: NotesStatus.loading));
    _subscription = _watchNotes(subjectId).listen(
      (notes) => emit(NotesState(status: NotesStatus.success, notes: notes)),
      onError: (Object error) => emit(
        NotesState(
          status: NotesStatus.failure,
          errorMessage: error is Failure
              ? error.message
              : 'Something went wrong. Try again.',
        ),
      ),
    );
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
