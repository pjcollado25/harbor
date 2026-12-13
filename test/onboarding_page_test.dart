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
    testWidgets('renders first setup slide and Skip button', (tester) async {
      final cubit = createTestLedgerCubit(
        initial: const LedgerState(
          isLoading: false,
          snapshot: LedgerSnapshot(),
        ),
      );

      await tester.pumpWidget(_buildOnboardingApp(cubit: cubit));
      await tester.pumpAndSettle();

      expect(find.text('See what is still due'), findsOneWidget);
      expect(find.text('START'), findsOneWidget);
      expect(find.text('Skip'), findsOneWidget);
      expect(find.text('Step 1 of 5'), findsOneWidget);
    });

    testWidgets('steps through setup slides to Get Started', (tester) async {
      final cubit = createTestLedgerCubit(
        initial: const LedgerState(
          isLoading: false,
          snapshot: LedgerSnapshot(),
        ),
      );

      await tester.pumpWidget(_buildOnboardingApp(cubit: cubit));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Stays on this phone'), findsOneWidget);
      expect(find.text('Step 2 of 5'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Enter starting money'), findsOneWidget);
      expect(find.text('STEP 1'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Add your bills'), findsOneWidget);
      expect(find.text('STEP 2'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Add expected income'), findsOneWidget);
      expect(find.text('STEP 3'), findsOneWidget);
      expect(find.text('Get Started'), findsOneWidget);
      expect(find.text('Skip'), findsNothing);
    });
  });
}
