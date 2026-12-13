import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/glass_panel.dart';
import '../../../../shared/widgets/harbor_widgets.dart';
import '../../../../shared/widgets/tutorial_coachmark_bubble.dart';
import '../../../ledger/domain/entities/ledger_entities.dart';
import '../../../ledger/presentation/cubit/ledger_cubit.dart';
import '../../domain/bill_money_status.dart';

class BillDetailPage extends StatelessWidget {
  const BillDetailPage({super.key, required this.billId});
  final String billId;

  @override
  Widget build(BuildContext context) => BlocBuilder<LedgerCubit, LedgerState>(
    builder: (context, state) {
      final matches = state.snapshot.bills.where((bill) => bill.id == billId);
      if (matches.isEmpty)
        return Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(),
          body: const Center(child: Text('This bill is no longer available.')),
        );
      final bill = matches.first;
      final payments =
          state.snapshot.payments
              .where((payment) => payment.billId == bill.id)
              .toList()
            ..sort((a, b) => b.date.compareTo(a.date));
      final paid = payments.fold<int>(
        0,
        (sum, payment) => sum + payment.amount,
      );
      final money = billMoneyStatus(bill, paid, DateTime.now());
      final remaining = money.remaining;
      return Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          leading: IconButton(
            onPressed: context.pop,
            icon: const Icon(Icons.arrow_back_rounded),
            tooltip: 'Back',
          ),
          title: const Text('Bill details'),
          actions: [
            IconButton(
              onPressed: () =>
                  context.push('/bill/${bill.id}/edit', extra: bill),
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Edit bill',
            ),
            IconButton(
              onPressed: () => _delete(context, bill),
              icon: const Icon(Icons.delete_outline_rounded),
              tooltip: 'Delete bill',
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
          children: [
            ScreenHeading(title: bill.name, subtitle: bill.category),
            GlassPanel(
              frosted: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    formatMoney(
                      money.displayAmount,
                      state.snapshot.preferences.currencyCode,
                    ),
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.8,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${bill.isEstimate ? 'Estimated' : 'Fixed'} amount · ${bill.frequency.label}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: .6),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Next due',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: .6),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formatDate(bill.dueDate, year: true),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (paid > 0 && remaining > 0) ...[
                    const SizedBox(height: 14),
                    Text(
                      '${formatMoney(paid, state.snapshot.preferences.currencyCode)} recorded toward this bill',
                    ),
                  ],
                  const SizedBox(height: 14),
                  StatusTag(money.label),
                ],
              ),
            ),
            const SizedBox(height: 18),
            GlassPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Reminder',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    bill.reminderDays == 0
                        ? 'No reminder'
                        : '${bill.reminderDays} ${bill.reminderDays == 1 ? 'day' : 'days'} before · saved on this device',
                    style: TextStyle(
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: .65),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            if (remaining > 0) ...[
              if (!state.snapshot.preferences.interactiveTutorialCompleted)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TutorialCoachmarkBubble(
                    title: 'Record a payment',
                    description:
                        'Tap Record payment to log what you paid. This finishes the tutorial.',
                    stepText: 'TUTORIAL · STEP 3 OF 3',
                    arrowDirection: ArrowDirection.down,
                    arrowAlignment: Alignment.bottomCenter,
                    onDismiss: () =>
                        context.read<LedgerCubit>().updatePreferences(
                          state.snapshot.preferences.copyWith(
                            interactiveTutorialCompleted: true,
                          ),
                        ),
                  ),
                ),
              FilledButton.icon(
                onPressed: () => context.push('/bill/${bill.id}/payment'),
                icon: const Icon(Icons.check_rounded),
                label: const Text('Record payment'),
              ),
            ],
            const SizedBox(height: 18),
            const SectionLabel('Payment history'),
            if (payments.isEmpty)
              Text(
                'No payments recorded yet.',
                style: TextStyle(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: .65),
                ),
              )
            else
              GlassPanel(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (var i = 0; i < payments.length; i++)
                      Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.check_rounded,
                                  size: 18,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    formatDate(payments[i].date, year: true),
                                  ),
                                ),
                                Text(
                                  formatMoney(
                                    payments[i].amount,
                                    state.snapshot.preferences.currencyCode,
                                  ),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (i != payments.length - 1)
                            const Divider(height: 1, indent: 42),
                        ],
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 10),
            Text(
              'You entered these details. Drop27Payment has not verified them with a bank.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: .55),
              ),
            ),
          ],
        ),
      );
    },
  );

  Future<void> _delete(BuildContext context, Bill bill) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete ${bill.name}?'),
        content: const Text(
          'This removes the bill and its local payment history.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final ok = await context.read<LedgerCubit>().deleteBill(bill);
    if (context.mounted && ok) context.pop();
  }
}
