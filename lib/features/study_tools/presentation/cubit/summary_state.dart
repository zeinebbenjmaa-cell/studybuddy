import 'package:equatable/equatable.dart';

enum SummaryStatus { initial, idle, loading, success, failure }

class SummaryState extends Equatable {
  const SummaryState({
    this.status = SummaryStatus.initial,
    this.summary,
    this.generatedAt,
    this.noteChanged = false,
    this.errorMessage,
  });

  final SummaryStatus status;

  /// One `• point` per line.
  final String? summary;
  final DateTime? generatedAt;

  /// The note was edited after this summary (AC5).
  final bool noteChanged;
  final String? errorMessage;

  @override
  List<Object?> get props => [
        status,
        summary,
        generatedAt,
        noteChanged,
        errorMessage,
      ];
}
