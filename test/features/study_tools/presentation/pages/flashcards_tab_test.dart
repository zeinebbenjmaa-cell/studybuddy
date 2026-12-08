import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/flashcards_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/flashcards_state.dart';
import 'package:studybuddy/features/study_tools/presentation/widgets/flashcards_tab.dart';

import '../../../../helpers/cubit_mocks.dart';
import '../../../../helpers/fixtures.dart';

void main() {
  late MockFlashcardsCubit cubit;

  setUp(() {
    cubit = MockFlashcardsCubit();
    when(() => cubit.generate(any())).thenAnswer((_) async {});
  });

  setUpAll(() => registerFallbackValue(longNote));

  Future<void> pumpTab(WidgetTester tester, FlashcardsState state) {
    when(() => cubit.state).thenReturn(state);
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BlocProvider<FlashcardsCubit>.value(
            value: cubit,
            child: FlashcardsTab(note: longNote),
          ),
        ),
      ),
    );
  }

  final loaded = FlashcardsState(
    status: FlashcardsStatus.success,
    cards: eightCards,
  );

  testWidgets('shows the first card front and the counter', (tester) async {
    await pumpTab(tester, loaded);

    expect(find.text('Front 0'), findsOneWidget);
    expect(find.text('1 / 8'), findsOneWidget);
  });

  testWidgets('tapping a card flips it', (tester) async {
    await pumpTab(tester, loaded);

    await tester.tap(find.text('Front 0'));
    await tester.pumpAndSettle();

    expect(find.text('Back 0'), findsOneWidget);
  });

  testWidgets('swiping moves to the next card', (tester) async {
    await pumpTab(tester, loaded);

    await tester.fling(find.text('Front 0'), const Offset(-400, 0), 1000);
    await tester.pumpAndSettle();

    expect(find.text('2 / 8'), findsOneWidget);
    expect(find.text('Front 1'), findsOneWidget);
  });

  testWidgets('shows the error with Retry', (tester) async {
    await pumpTab(
      tester,
      const FlashcardsState(
        status: FlashcardsStatus.failure,
        errorMessage: 'AI is busy right now. Try again later.',
      ),
    );

    await tester.tap(find.text('Retry'));

    verify(() => cubit.generate(longNote)).called(1);
  });
}
