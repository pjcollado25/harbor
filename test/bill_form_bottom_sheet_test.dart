import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harbor/core/theme/app_theme.dart';
import 'package:harbor/features/bills/presentation/pages/bill_form_page.dart';
import 'package:harbor/features/ledger/domain/entities/ledger_entities.dart';
import 'package:harbor/features/ledger/presentation/cubit/ledger_cubit.dart';

import 'support/ledger_test_support.dart';

void main() {
  group('showBillFormBottomSheet', () {
    testWidgets('opens as bottom sheet and can be closed', (tester) async {
      final cubit = createTestLedgerCubit(
        initial: const LedgerState(
          isLoading: false,
          snapshot: LedgerSnapshot(),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          home: BlocProvider<LedgerCubit>.value(
            value: cubit,
            child: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () => showBillFormBottomSheet(context),
                  child: const Text('Add Bill'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap button to show bottom sheet
      await tester.tap(find.text('Add Bill'));
      await tester.pumpAndSettle();

      // Verify bottom sheet UI elements
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.text('Add a bill'), findsOneWidget);
      expect(find.text('Bill or payee name'), findsOneWidget);

      // Scroll within ListView
      await tester.dragUntilVisible(
        find.text('Save bill'),
        find.byType(SingleChildScrollView),
        const Offset(0, -180),
      );
      expect(find.text('Save bill'), findsOneWidget);

      // Close the bottom sheet via close button
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      // Verify sheet is closed
      expect(find.byType(BottomSheet), findsNothing);
    });

    testWidgets('shows validation errors if saved empty', (tester) async {
      final cubit = createTestLedgerCubit(
        initial: const LedgerState(
          isLoading: false,
          snapshot: LedgerSnapshot(),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          home: BlocProvider<LedgerCubit>.value(
            value: cubit,
            child: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () => showBillFormBottomSheet(context),
                  child: const Text('Add Bill'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Add Bill'));
      await tester.pumpAndSettle();

      // Scroll to Save bill button and tap it
      await tester.dragUntilVisible(
        find.text('Save bill'),
        find.byType(SingleChildScrollView),
        const Offset(0, -180),
      );
      await tester.tap(find.text('Save bill'));
      await tester.pumpAndSettle();

      // Scroll up to check validation error on bill name field
      await tester.dragUntilVisible(
        find.text('Enter a bill name.'),
        find.byType(SingleChildScrollView),
        const Offset(0, 180),
      );
      expect(find.text('Enter a bill name.'), findsOneWidget);
      expect(find.byType(BottomSheet), findsOneWidget);
    });
  });
}
