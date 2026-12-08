import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../notes/domain/entities/note.dart';
import '../../domain/study_rules.dart';
import '../../domain/usecases/summarize_note.dart';
import 'summary_state.dart';

class SummaryCubit extends Cubit<SummaryState> {
  SummaryCubit(this._summarizeNote) : super(const SummaryState());

  final SummarizeNote _summarizeNote;

  /// Shows the note's saved summary, if any (AC4, AC5). Never calls the AI.
  void show(Note note) {
    final summary = note.summary;
    if (summary == null) {
      emit(const SummaryState(status: SummaryStatus.idle));
      return;
    }
    emit(
      SummaryState(
        status: SummaryStatus.success,
        summary: summary,
        generatedAt: note.summaryUpdatedAt,
        noteChanged: StudyRules.isSummaryOutdated(note),
      ),
    );
  }

  Future<void> generate(Note note) async {
    emit(const SummaryState(status: SummaryStatus.loading));
    try {
      final summary = await _summarizeNote(note);
      if (isClosed) return;
      emit(
        SummaryState(
          status: SummaryStatus.success,
          summary: summary,
          generatedAt: DateTime.now(),
        ),
      );
    } on Failure catch (f) {
      if (isClosed) return;
      emit(
          SummaryState(status: SummaryStatus.failure, errorMessage: f.message));
    }
  }
}
