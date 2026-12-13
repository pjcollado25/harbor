import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/glass_panel.dart';
import '../../../../shared/widgets/harbor_sticky_scroll.dart';
import '../../../../shared/widgets/harbor_widgets.dart';
import '../../../../shared/widgets/money_amount_dialog.dart';
import '../../../ledger/domain/entities/ledger_entities.dart';
import '../../../ledger/presentation/cubit/ledger_cubit.dart';

class ActivityPage extends StatelessWidget {
  const ActivityPage({super.key});
  @override
  Widget build(BuildContext context) => BlocBuilder<LedgerCubit, LedgerState>(
    builder: (context, state) {
      final snapshot = state.snapshot;
      final payments = [...snapshot.payments]
        ..sort((a, b) => b.date.compareTo(a.date));
      final received =
          snapshot.incomes
              .where((income) => income.status == IncomeStatus.received)
              .toList()
            ..sort(
              (a, b) => (b.receivedDate ?? b.expectedDate).compareTo(
                a.receivedDate ?? a.expectedDate,
              ),
            );
      final now = DateTime.now();
      final monthPayments = payments
          .where(
            (payment) =>
                payment.date.month == now.month &&
                payment.date.year == now.year,
          )
          .toList();
      final monthTotal = monthPayments.fold<int>(
        0,
        (sum, payment) => sum + payment.amount,
      );
      final recurringTotal = snapshot.bills
          .where(
            (bill) => bill.isActive && bill.frequency != BillFrequency.once,
          )
          .fold<int>(0, (sum, bill) => sum + bill.amount);
      return HarborStickyScrollView(
        title: 'Activity',
        subtitle: 'Payments and income you recorded',
        children: [
          SectionLabel('This month'),
          Row(
            children: [
              Expanded(
                child: GlassPanel(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Payments',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 7),
                      Text(
                        formatMoney(
                          monthTotal,
                          snapshot.preferences.currencyCode,
                        ),
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${monthPayments.length} ${monthPayments.length == 1 ? 'entry' : 'entries'}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(
                            context,
                          ).colorScheme.onSurface.withValues(alpha: .58),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GlassPanel(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Monthly bills',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 7),
                      Text(
                        formatMoney(
                          recurringTotal,
                          snapshot.preferences.currencyCode,
                        ),
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Listed recurring amounts',
                        style: context.harborMutedText(
                          alpha: 0.54,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SectionLabel('Recorded payments'),
          if (payments.isEmpty)
            const HarborEmptyState(
              title: 'No payments recorded',
              body: 'When you record a bill payment, it will appear here.',
            )
          else
            GlassPanel(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (var i = 0; i < payments.take(12).length; i++)
                    _ActivityRow(
                      icon: Icons.check_rounded,
                      title: () {
                        final bills = snapshot.bills.where(
                          (bill) => bill.id == payments[i].billId,
                        );
                        return bills.isEmpty ? 'Bill' : bills.first.name;
                      }(),
                      subtitle:
                          '${formatDate(payments[i].date, year: true)} · recorded by you',
                      amount: formatMoney(
                        payments[i].amount,
                        snapshot.preferences.currencyCode,
                      ),
                      showDivider: i != payments.take(12).length - 1,
                    ),
                ],
              ),
            ),
          if (received.isNotEmpty) ...[
            const SizedBox(height: 18),
            SectionLabel('Income marked received'),
            GlassPanel(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (var i = 0; i < received.length; i++)
                    _ActivityRow(
                      icon: Icons.south_west_rounded,
                      title: received[i].source,
                      subtitle:
                          'Marked received by you · ${formatDate(received[i].receivedDate ?? received[i].expectedDate)}',
                      amount: formatMoney(
                        received[i].amount,
                        snapshot.preferences.currencyCode,
                      ),
                      showDivider: i != received.length - 1,
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 20),
          SectionLabel('Optional goal'),
          GlassPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Optional money goal',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  snapshot.bufferGoal == null
                      ? 'Set a personal amount if it helps. There are no streaks.'
                      : 'Your entered goal is ${formatMoney(snapshot.bufferGoal!, snapshot.preferences.currencyCode)}.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: .65),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [
                    OutlinedButton(
                      onPressed: () => _editGoal(context, snapshot.bufferGoal),
                      child: Text(
                        snapshot.bufferGoal == null ? 'Set goal' : 'Edit goal',
                      ),
                    ),
                    if (snapshot.bufferGoal != null)
                      TextButton(
                        onPressed: () =>
                            context.read<LedgerCubit>().saveBufferGoal(null),
                        child: const Text('Remove'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      );
    },
  );

  Future<void> _editGoal(BuildContext context, int? current) async {
    final amount = await showMoneyAmountDialog(
      context,
      title: 'Optional money goal',
      initialAmount: current?.toString() ?? '',
      currencyCode: context
          .read<LedgerCubit>()
          .state
          .snapshot
          .preferences
          .currencyCode,
    );
    if (amount != null && context.mounted) {
      await context.read<LedgerCubit>().saveBufferGoal(amount);
    }
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.amount,
    this.showDivider = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String amount;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Icon(
                icon,
                color: Theme.of(context).colorScheme.primary,
                size: 18,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: context.harborMutedText(fontSize: 12, alpha: .58),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                amount,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
        if (showDivider)
          Divider(height: 1, indent: 44, color: Theme.of(context).dividerColor),
      ],
    );
  }
}
