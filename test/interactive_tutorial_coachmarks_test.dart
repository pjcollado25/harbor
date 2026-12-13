import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harbor/core/theme/app_theme.dart';
import 'package:harbor/features/bills/presentation/pages/bill_detail_page.dart';
import 'package:harbor/features/dashboard/presentation/pages/today_page.dart';
import 'package:harbor/features/ledger/domain/entities/ledger_entities.dart';
import 'package:harbor/features/ledger/presentation/cubit/ledger_cubit.dart';
import 'package:harbor/shared/widgets/tutorial_coachmark_bubble.dart';

import 'support/ledger_test_support.dart';

void main() {
  group('Interactive Tutorial Coachmark Bubbles', () {
    testWidgets('Step 1: shows add bill coachmark when bills are empty', (
      tester,
    ) async {
      final cubit = createTestLedgerCubit(
        initial: const LedgerState(
          isLoading: false,
          snapshot: LedgerSnapshot(
            preferences: UserPreferences(interactiveTutorialCompleted: false),
            bills: [],
          ),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          home: BlocProvider<LedgerCubit>.value(
            value: cubit,
            child: const TodayPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(TutorialCoachmarkBubble), findsOneWidget);
      expect(find.text('Add your first bill'), findsOneWidget);
      expect(find.text('TUTORIAL · STEP 1 OF 3'), findsOneWidget);
    });

    testWidgets(
      'Step 2: shows tap bill coachmark when bill exists but unpaid',
      (tester) async {
        final cubit = createTestLedgerCubit(
          initial: LedgerState(
            isLoading: false,
            snapshot: LedgerSnapshot(
              preferences: const UserPreferences(
                interactiveTutorialCompleted: false,
              ),
              bills: [
                Bill(
                  id: 'b1',
                  name: 'Electricity',
                  amount: 1500,
                  dueDate: DateTime.now().add(const Duration(days: 3)),
                ),
              ],
              payments: const [],
            ),
          ),
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark(),
            home: BlocProvider<LedgerCubit>.value(
              value: cubit,
              child: const TodayPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(TutorialCoachmarkBubble), findsOneWidget);
        expect(find.text('Open your bill'), findsOneWidget);
        expect(find.text('TUTORIAL · STEP 2 OF 3'), findsOneWidget);
      },
    );

    testWidgets('Step 3: shows record payment coachmark on BillDetailPage', (
      tester,
    ) async {
      final cubit = createTestLedgerCubit(
        initial: LedgerState(
          isLoading: false,
          snapshot: LedgerSnapshot(
            preferences: const UserPreferences(
              interactiveTutorialCompleted: false,
            ),
            bills: [
              Bill(
                id: 'b1',
                name: 'Electricity',
                amount: 1500,
                dueDate: DateTime.now().add(const Duration(days: 3)),
              ),
            ],
          ),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          home: BlocProvider<LedgerCubit>.value(
            value: cubit,
            child: const BillDetailPage(billId: 'b1'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(TutorialCoachmarkBubble), findsOneWidget);
      expect(find.text('Record a payment'), findsOneWidget);
      expect(find.text('TUTORIAL · STEP 3 OF 3'), findsOneWidget);
    });
  });
}
