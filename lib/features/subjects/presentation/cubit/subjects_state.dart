import 'package:equatable/equatable.dart';

import '../../domain/entities/subject.dart';

enum SubjectsStatus { initial, loading, success, failure }

class SubjectsState extends Equatable {
  const SubjectsState({
    this.status = SubjectsStatus.initial,
    this.subjects = const [],
    this.errorMessage,
    this.actionError,
  });

  final SubjectsStatus status;
  final List<Subject> subjects;

  /// Why the list couldn't load (shown with a Retry button).
  final String? errorMessage;

  /// Why a create, rename or delete failed (shown once in a snackbar).
  final String? actionError;

  SubjectsState copyWith({
    SubjectsStatus? status,
    List<Subject>? subjects,
    String? errorMessage,
    String? actionError,
  }) =>
      SubjectsState(
        status: status ?? this.status,
        subjects: subjects ?? this.subjects,
        errorMessage: errorMessage ?? this.errorMessage,
        actionError: actionError,
      );

  @override
  List<Object?> get props => [status, subjects, errorMessage, actionError];
}
