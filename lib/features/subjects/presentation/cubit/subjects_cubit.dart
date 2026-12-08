import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../notes/domain/usecases/count_notes.dart';
import '../../domain/entities/subject.dart';
import '../../domain/usecases/create_subject.dart';
import '../../domain/usecases/delete_subject.dart';
import '../../domain/usecases/rename_subject.dart';
import '../../domain/usecases/watch_subjects.dart';
import 'subjects_state.dart';

class SubjectsCubit extends Cubit<SubjectsState> {
  SubjectsCubit(
    this._watchSubjects,
    this._createSubject,
    this._renameSubject,
    this._deleteSubject,
    this._countNotes,
  ) : super(const SubjectsState());

  final WatchSubjects _watchSubjects;
  final CreateSubject _createSubject;
  final RenameSubject _renameSubject;
  final DeleteSubject _deleteSubject;
  final CountNotes _countNotes;
  StreamSubscription<List<Subject>>? _subscription;

  /// Starts (or restarts, for Retry) listening to the subjects.
  Future<void> start() async {
    await _subscription?.cancel();
    if (isClosed) return;
    emit(const SubjectsState(status: SubjectsStatus.loading));
    _subscription = _watchSubjects().listen(
      (subjects) => emit(
        SubjectsState(status: SubjectsStatus.success, subjects: subjects),
      ),
      onError: (Object error) => emit(
        SubjectsState(
          status: SubjectsStatus.failure,
          errorMessage: error is Failure
              ? error.message
              : 'Something went wrong. Try again.',
        ),
      ),
    );
  }

  Future<void> createSubject({required String name, required int colorValue}) =>
      _run(() => _createSubject(name: name, colorValue: colorValue));

  Future<void> renameSubject(
          {required String subjectId, required String name}) =>
      _run(() => _renameSubject(subjectId: subjectId, name: name));

  Future<void> deleteSubject(String subjectId) =>
      _run(() => _deleteSubject(subjectId));

  /// Number of notes in the subject, or null if it can't be counted.
  Future<int?> countNotes(String subjectId) async {
    try {
      return await _countNotes(subjectId);
    } on Failure {
      return null;
    }
  }

  /// Runs an action. The live stream shows its result; a failure is emitted
  /// once as [SubjectsState.actionError], then cleared.
  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } on Failure catch (f) {
      if (isClosed) return;
      emit(state.copyWith(actionError: f.message));
      emit(state.copyWith());
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
