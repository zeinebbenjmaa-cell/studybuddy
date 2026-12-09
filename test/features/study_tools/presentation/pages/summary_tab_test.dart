import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/summary_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/summary_state.dart';
import 'package:studybuddy/features/study_tools/presentation/widgets/summary_tab.dart';

import '../../../../helpers/cubit_mocks.dart';
import '../../../../helpers/fixtures.dart';

void main() {
  late MockSummaryCubit cubit;

  setUp(() {
    cubit = MockSummaryCubit();
    when(() => cubit.generate(any())).thenAnswer((_) async {});
  });

  setUpAll(() => registerFallbackValue(longNote));

  Future<void> pumpTab(WidgetTester tester, SummaryState state, Note note) {
    when(() => cubit.state).thenReturn(state);
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BlocProvider<SummaryCubit>.value(
            value: cubit,
            child: SummaryTab(note: note),
          ),
        ),
      ),
    );
  }

  FilledButton generateButton(WidgetTester tester) => tester.widget(
        find.widgetWithText(FilledButton, 'Generate summary'),
      );

  testWidgets('disables Generate with a hint for a note under 200 characters', (
    tester,
  ) async {
    await pumpTab(
      tester,
      const SummaryState(status: SummaryStatus.idle),
      shortNote,
    );

    expect(generateButton(tester).onPressed, isNull);
    expect(
      find.text('Write at least 200 characters to use AI tools'),
      findsOneWidget,
    );
  });

  testWidgets('generates only when the button is tapped', (tester) async {
    await pumpTab(
      tester,
      const SummaryState(status: SummaryStatus.idle),
      longNote,
    );
    verifyNever(() => cubit.generate(any()));

    await tester.tap(find.text('Generate summary'));

    verify(() => cubit.generate(longNote)).called(1);
  });

  testWidgets('shows a progress indicator while generating', (tester) async {
    await pumpTab(
      tester,
      const SummaryState(status: SummaryStatus.loading),
      longNote,
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('shows the error with Retry', (tester) async {
    await pumpTab(
      tester,
      const SummaryState(
        status: SummaryStatus.failure,
        errorMessage: "AI couldn't generate this. Try again.",
      ),
      longNote,
    );

    await tester.tap(find.text('Retry'));

    expect(find.text("AI couldn't generate this. Try again."), findsOneWidget);
    verify(() => cubit.generate(longNote)).called(1);
  });

  testWidgets('shows the summary, its date, Regenerate and the changed banner',
      (
    tester,
  ) async {
    await pumpTab(
      tester,
      SummaryState(
        status: SummaryStatus.success,
        summary: '• First point',
        generatedAt: DateTime(2026, 3, 1),
        noteChanged: true,
      ),
      longNote,
    );

    // Each saved "• point" line is shown as its own bullet.
    expect(find.text('First point'), findsOneWidget);
    expect(find.text('1 key point'), findsOneWidget);
    expect(find.textContaining('01/03/2026'), findsOneWidget);
    expect(find.text('Regenerate'), findsOneWidget);
    expect(find.text('Your note changed since this summary'), findsOneWidget);
  });
}
