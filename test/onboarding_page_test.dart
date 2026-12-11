import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harbor/core/theme/app_theme.dart';
import 'package:harbor/features/ledger/domain/entities/ledger_entities.dart';
import 'package:harbor/features/ledger/presentation/cubit/ledger_cubit.dart';
import 'package:harbor/features/onboarding/presentation/pages/onboarding_page.dart';

import 'support/ledger_test_support.dart';

Widget _buildOnboardingApp({required LedgerCubit cubit}) {
  return MaterialApp(
    theme: AppTheme.dark(),
    home: BlocProvider<LedgerCubit>.value(
      value: cubit,
      child: const OnboardingPage(),
    ),
  );
}

void main() {
  group('OnboardingPage Tutorial', () {
    testWidgets('renders first benefit slide and Skip button', (tester) async {
      final cubit = createTestLedgerCubit(
        initial: const LedgerState(
          isLoading: false,
          snapshot: LedgerSnapshot(),
        ),
      );

      await tester.pumpWidget(_buildOnboardingApp(cubit: cubit));
      await tester.pumpAndSettle();

      expect(find.text('Know Your True Buffer'), findsOneWidget);
      expect(find.text('BENEFIT'), findsOneWidget);
      expect(find.text('Skip'), findsOneWidget);
      expect(find.text('Step 1 of 5'), findsOneWidget);
    });

    testWidgets('steps through benefits and tutorial to Get Started',
        (tester) async {
      final cubit = createTestLedgerCubit(
        initial: const LedgerState(
          isLoading: false,
          snapshot: LedgerSnapshot(),
        ),
      );

      await tester.pumpWidget(_buildOnboardingApp(cubit: cubit));
      await tester.pumpAndSettle();

      // Slide 1 -> Slide 2 (Privacy benefit)
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('100% Private & Offline'), findsOneWidget);
      expect(find.text('Step 2 of 5'), findsOneWidget);

      // Slide 2 -> Slide 3 (Tutorial Step 1: Starting funds)
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Set Your Starting Balance'), findsOneWidget);
      expect(find.text('STEP 1 · TUTORIAL'), findsOneWidget);

      // Slide 3 -> Slide 4 (Tutorial Step 2: Bills)
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Add Your Recurring Bills'), findsOneWidget);
      expect(find.text('STEP 2 · TUTORIAL'), findsOneWidget);

      // Slide 4 -> Slide 5 (Tutorial Step 3: Income drops)
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Map Paydays & Stay Ahead'), findsOneWidget);
      expect(find.text('STEP 3 · TUTORIAL'), findsOneWidget);
      expect(find.text('Get Started'), findsOneWidget);
      expect(find.text('Skip'), findsNothing);
    });
  });
}
