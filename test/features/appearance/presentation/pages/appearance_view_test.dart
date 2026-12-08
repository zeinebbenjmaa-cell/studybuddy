import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/features/appearance/domain/appearance_rules.dart';
import 'package:studybuddy/features/appearance/domain/entities/appearance.dart';
import 'package:studybuddy/features/appearance/presentation/cubit/appearance_cubit.dart';
import 'package:studybuddy/features/appearance/presentation/cubit/appearance_state.dart';
import 'package:studybuddy/features/appearance/presentation/pages/appearance_view.dart';

import '../../../../helpers/cubit_mocks.dart';

void main() {
  late MockAppearanceCubit cubit;

  setUpAll(() => registerFallbackValue(AppearanceMode.system));

  setUp(() {
    cubit = MockAppearanceCubit();
    when(() => cubit.setColor(any())).thenAnswer((_) async {});
    when(() => cubit.setMode(any())).thenAnswer((_) async {});
  });

  Future<void> pumpView(WidgetTester tester, AppearanceState state) {
    when(() => cubit.state).thenReturn(state);
    tester.view.physicalSize = const Size(1080, 2400);
    addTearDown(tester.view.resetPhysicalSize);
    return tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<AppearanceCubit>.value(
          value: cubit,
          child: const AppearanceView(userName: 'Sam'),
        ),
      ),
    );
  }

  testWidgets('shows the 16 palette colors and a custom color', (
    tester,
  ) async {
    await pumpView(tester, const AppearanceState());

    for (final color in AppearanceRules.palette) {
      expect(find.byTooltip(color.name), findsOneWidget);
    }
    expect(find.byTooltip('Custom color'), findsOneWidget);
    expect(find.text('Add a photo'), findsOneWidget);
    expect(find.text('S'), findsOneWidget);
  });

  testWidgets('tapping a color applies it', (tester) async {
    await pumpView(tester, const AppearanceState());

    await tester.tap(find.byTooltip('Ocean blue'));

    verify(() => cubit.setColor(0xFF378ADD));
  });

  testWidgets('choosing Dark sets the mode', (tester) async {
    await pumpView(tester, const AppearanceState());

    await tester.tap(find.text('Dark'));

    verify(() => cubit.setMode(AppearanceMode.dark));
  });
}
