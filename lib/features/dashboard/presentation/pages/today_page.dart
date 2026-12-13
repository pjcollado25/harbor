import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/motion/harbor_motion.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/harbor_sticky_scroll.dart';
import '../../../../shared/widgets/harbor_loader.dart';
import '../../../../shared/widgets/glass_panel.dart';
import '../../../../shared/widgets/money_amount_dialog.dart';
import '../../../../shared/widgets/obligation_row.dart';
import '../../../../shared/widgets/tutorial_coachmark_bubble.dart';
import '../../../bills/presentation/pages/bill_form_page.dart';
import '../../../ledger/domain/entities/ledger_entities.dart';
import '../../../ledger/presentation/cubit/ledger_cubit.dart';
import '../../domain/today_plan_builder.dart';
import '../widgets/available_buffer_card.dart';
import '../widgets/week_tide_strip.dart';

class TodayPage extends StatelessWidget {
  const TodayPage({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<LedgerCubit, LedgerState>(
    builder: (context, state) {
      if (state.isLoading) {
        return const Scaffold(
          backgroundColor: Colors.transparent,
          body: Center(child: HarborLoader(size: 180)),
        );
      }

      final snapshot = state.snapshot;
      final today = dateOnly(DateTime.now());
      final windowEnd = today.add(const Duration(days: 30));
      final bills = snapshot.bills.where((bill) {
        final due = dateOnly(bill.dueDate);
        return bill.isActive &&
            !due.isAfter(windowEnd) &&
            billRemaining(snapshot, bill) > 0;
      }).toList()..sort((a, b) => a.dueDate.compareTo(b.dueDate));
      final nearTermBills = bills
          .where(
            (bill) => !dateOnly(
              bill.dueDate,
            ).isAfter(today.add(const Duration(days: 7))),
          )
          .toList();
      final nearTermAmount = nearTermBills.fold<int>(
        0,
        (total, bill) => total + billRemaining(snapshot, bill),
      );
      final bufferSubtitle = _bufferSubtitle(
        funds: snapshot.funds?.amount ?? 0,
        currencyCode: snapshot.preferences.currencyCode,
        bills: bills,
        nearTermBills: nearTermBills,
        nearTermAmount: nearTermAmount,
      );
      final upcomingTotal = bills.fold<int>(
        0,
        (total, bill) => total + billRemaining(snapshot, bill),
      );
      final coverage = snapshot.funds == null || upcomingTotal <= 0
          ? (snapshot.funds == null ? 0.12 : 1.0)
          : ((snapshot.funds!.amount / upcomingTotal).clamp(0.08, 1.0));
      final nextBill = bills.isEmpty ? null : bills.first;
      final showCreateBillCoachmark =
          !snapshot.preferences.interactiveTutorialCompleted &&
          snapshot.bills.isEmpty;
      final showTapBillCoachmark =
          !snapshot.preferences.interactiveTutorialCompleted &&
          snapshot.bills.isNotEmpty &&
          snapshot.payments.isEmpty;

      return Scaffold(
        backgroundColor: Colors.transparent,
        body: HarborStickyScrollView(
          title: 'Today',
          subtitle: DateFormat('EEEE, MMMM d').format(DateTime.now()),
          trailing: IconButton(
            onPressed: () => showBillFormBottomSheet(context),
            tooltip: 'Add a bill',
            icon: const Icon(Icons.add_rounded),
          ),
          horizontalPadding: 20,
          bottomPadding: 220,
          expandedTitleSize: 30,
          collapsedTitleSize: 18,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
              sliver: SliverToBoxAdapter(
                child: AvailableBufferCard(
                  amount: snapshot.funds?.amount ?? 0,
                  currencyCode: snapshot.preferences.currencyCode,
                  subtitle: bufferSubtitle,
                  coverage: coverage.toDouble(),
                  hasStartingMoney: snapshot.funds != null,
                  nextName: nextBill?.name,
                  nextDetail: nextBill == null
                      ? null
                      : _dueDescription(nextBill.dueDate, today),
                  nextAmount: nextBill == null
                      ? null
                      : billRemaining(snapshot, nextBill),
                  onNextTap: nextBill == null
                      ? null
                      : () => context.push('/bill/${nextBill.id}'),
                  onEnterStartingMoney: snapshot.funds == null
                      ? () => _enterStartingMoney(context, snapshot)
                      : null,
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Next 7 days',
                      style: context.harborMutedText(
                        fontSize: 13,
                        alpha: 0.62,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    WeekTideStrip(bills: bills),
                  ],
                ),
              ),
            ),
            if (showCreateBillCoachmark)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                sliver: SliverToBoxAdapter(
                  child: TutorialCoachmarkBubble(
                    title: 'Add your first bill',
                    description:
                        'Tap the plus button at the top, or Add a bill below, to save a bill and its due date.',
                    stepText: 'TUTORIAL · STEP 1 OF 3',
                    arrowDirection: ArrowDirection.down,
                    arrowAlignment: Alignment.bottomLeft,
                    onDismiss: () =>
                        _dismissTutorial(context, snapshot.preferences),
                  ),
                ),
              ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 30, 20, 12),
              sliver: SliverToBoxAdapter(
                child: Text(
                  'Upcoming bills',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            if (showTapBillCoachmark)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                sliver: SliverToBoxAdapter(
                  child: TutorialCoachmarkBubble(
                    title: 'Open your bill',
                    description:
                        'Tap the bill below to see the details, edit it, or record a payment.',
                    stepText: 'TUTORIAL · STEP 2 OF 3',
                    arrowDirection: ArrowDirection.down,
                    arrowAlignment: Alignment.bottomCenter,
                    onDismiss: () =>
                        _dismissTutorial(context, snapshot.preferences),
                  ),
                ),
              ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverToBoxAdapter(
                child: AnimatedSwitcher(
                  duration: HarborMotion.of(context, HarborMotion.content),
                  switchInCurve: HarborMotion.curve,
                  switchOutCurve: HarborMotion.reverseCurve,
                  child: bills.isEmpty
                      ? Padding(
                          key: const ValueKey('today-empty'),
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'No upcoming bills',
                                style: TextStyle(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurface,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Add a bill to see what is due next.',
                                style: context.harborMutedText(
                                  fontSize: 13,
                                  alpha: 0.62,
                                ),
                              ),
                            ],
                          ),
                        )
                      : GlassPanel(
                          key: ValueKey(bills.map((bill) => bill.id).join(',')),
                          padding: EdgeInsets.zero,
                          child: Column(
                            children: [
                              for (var i = 0; i < bills.length; i++)
                                ObligationRow(
                                  key: ValueKey(bills[i].id),
                                  name: bills[i].name,
                                  detail: _dueDescription(
                                    bills[i].dueDate,
                                    today,
                                  ),
                                  amount: billRemaining(snapshot, bills[i]),
                                  currencyCode:
                                      snapshot.preferences.currencyCode,
                                  category: bills[i].category,
                                  showDivider: i != bills.length - 1,
                                  onTap: () =>
                                      context.push('/bill/${bills[i].id}'),
                                ),
                            ],
                          ),
                        ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              sliver: SliverToBoxAdapter(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => showBillFormBottomSheet(context),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Add a bill'),
                    style: TextButton.styleFrom(
                      foregroundColor: context.harborOnSurface(0.62),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

void _dismissTutorial(BuildContext context, UserPreferences preferences) {
  context.read<LedgerCubit>().updatePreferences(
    preferences.copyWith(interactiveTutorialCompleted: true),
  );
}

Future<void> _enterStartingMoney(
  BuildContext context,
  LedgerSnapshot snapshot,
) async {
  final amount = await showMoneyAmountDialog(
    context,
    title: 'Starting money',
    currencyCode: snapshot.preferences.currencyCode,
    initialAmount: snapshot.funds?.amount.toString() ?? '',
  );
  if (amount != null && context.mounted) {
    await context.read<LedgerCubit>().saveFunds(
      FundsSnapshot(amount: amount, asOf: dateOnly(DateTime.now())),
    );
  }
}

String _dueDescription(DateTime dueDate, DateTime today) {
  final due = dateOnly(dueDate);
  if (due.isBefore(today)) return 'Overdue · ${formatDate(dueDate)}';
  if (due == today) return 'Due today';
  if (due == today.add(const Duration(days: 1))) return 'Due tomorrow';
  return 'Due ${formatDate(dueDate)}';
}

String _bufferSubtitle({
  required int funds,
  required String currencyCode,
  required List<Bill> bills,
  required List<Bill> nearTermBills,
  required int nearTermAmount,
}) {
  final billCount = bills.length;
  final countLabel =
      '$billCount ${billCount == 1 ? 'bill' : 'bills'} remaining';
  if (nearTermBills.isEmpty) {
    return '$countLabel · No bills due in the next 7 days';
  }
  if (funds <= 0) {
    return '$countLabel · No starting money entered';
  }

  final dueThrough = nearTermBills
      .map((bill) => dateOnly(bill.dueDate))
      .reduce((a, b) => a.isAfter(b) ? a : b);
  final remaining = funds - nearTermAmount;
  final dueText = dueThrough.isBefore(dateOnly(DateTime.now()))
      ? 'overdue bills'
      : 'bills through ${DateFormat('EEEE').format(dueThrough)}';
  if (remaining >= 0) {
    return '$countLabel · The money you entered covers $dueText';
  }
  return '$countLabel · ${formatMoney(remaining.abs(), currencyCode)} short for $dueText';
}
