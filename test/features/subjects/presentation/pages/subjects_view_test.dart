import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/features/subjects/domain/entities/subject.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/subjects_cubit.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/subjects_state.dart';
import 'package:studybuddy/features/subjects/presentation/pages/subjects_view.dart';

import '../../../../helpers/cubit_mocks.dart';

void main() {
  late MockSubjectsCubit cubit;

  setUp(() {
    cubit = MockSubjectsCubit();
    when(() => cubit.start()).thenAnswer((_) async {});
  });

  Future<void> pumpView(WidgetTester tester, SubjectsState state) {
    when(() => cubit.state).thenReturn(state);
    return tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<SubjectsCubit>.value(
          value: cubit,
          child: const SubjectsView(),
        ),
      ),
    );
  }

  testWidgets('shows a progress indicator while loading', (tester) async {
    await pumpView(tester, const SubjectsState(status: SubjectsStatus.loading));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('shows the create button when there are no subjects', (
    tester,
  ) async {
    await pumpView(tester, const SubjectsState(status: SubjectsStatus.success));

    expect(
      find.widgetWithText(FilledButton, 'Create your first subject'),
      findsOneWidget,
    );
  });

  testWidgets('shows the error and retries', (tester) async {
    await pumpView(
      tester,
      const SubjectsState(
        status: SubjectsStatus.failure,
        errorMessage: 'No connection. Try again.',
      ),
    );

    await tester.tap(find.text('Retry'));

    expect(find.text('No connection. Try again.'), findsOneWidget);
    verify(() => cubit.start()).called(1);
  });

  testWidgets('lists the subjects', (tester) async {
    await pumpView(
      tester,
      SubjectsState(
        status: SubjectsStatus.success,
        subjects: [
          Subject(
            id: 's1',
            name: 'Networks',
            colorValue: 0xFF3F51B5,
            createdAt: DateTime(2026),
          ),
        ],
      ),
    );

    expect(find.text('Networks'), findsOneWidget);
  });

  testWidgets('greets the user by first name', (tester) async {
    when(() => cubit.state).thenReturn(
      const SubjectsState(status: SubjectsStatus.success),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<SubjectsCubit>.value(
          value: cubit,
          child: const SubjectsView(userName: 'Amira Ben Ali'),
        ),
      ),
    );

    expect(find.text('Hi Amira'), findsOneWidget);
    expect(find.text('What are we studying today?'), findsOneWidget);
    expect(find.byTooltip('Profile'), findsOneWidget);
  });

  testWidgets('opens the profile through the page callback', (tester) async {
    var opened = 0;
    when(() => cubit.state).thenReturn(
      const SubjectsState(status: SubjectsStatus.success),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<SubjectsCubit>.value(
          value: cubit,
          child: SubjectsView(userName: 'Amira', onOpenProfile: () => opened++),
        ),
      ),
    );

    await tester.tap(find.byTooltip('Profile'));

    expect(opened, 1);
  });

  testWidgets('offers to add a picture from the subject menu', (
    tester,
  ) async {
    await pumpView(
      tester,
      SubjectsState(
        status: SubjectsStatus.success,
        subjects: [
          Subject(
            id: 's1',
            name: 'Networks',
            colorValue: 0xFF3F51B5,
            createdAt: DateTime(2026),
          ),
        ],
      ),
    );

    await tester.tap(find.byTooltip('Subject options'));
    await tester.pumpAndSettle();

    expect(find.text('Add picture'), findsOneWidget);
    expect(find.text('Remove picture'), findsNothing);
  });
}
