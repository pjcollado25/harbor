import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/motion/harbor_motion.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/glass_panel.dart';
import '../../../../shared/widgets/obligation_row.dart';
import '../../../ledger/domain/entities/ledger_entities.dart';
import '../../../ledger/presentation/cubit/ledger_cubit.dart';
import '../../domain/bill_money_status.dart';
import 'bill_form_page.dart';

class BillsPage extends StatefulWidget {
  const BillsPage({super.key});

  @override
  State<BillsPage> createState() => _BillsPageState();
}

class _BillsPageState extends State<BillsPage> {
  static const _filters = ['All', 'Open', 'Paid', 'Overdue'];

  String _filter = 'All';
  String _query = '';
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _addBill() async {
    final added = await showBillFormBottomSheet(context);
    if (!mounted || added != true) return;
    _search.clear();
    setState(() {
      _filter = 'All';
      _query = '';
    });
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<LedgerCubit, LedgerState>(
    builder: (context, state) {
      final snapshot = state.snapshot;
      final bills = snapshot.bills.where((bill) {
        final status = _statusFor(snapshot, bill).label;
        return (_filter == 'All' ||
                (_filter == 'Open' ? status != 'Paid' : status == _filter)) &&
            bill.name.toLowerCase().contains(_query.toLowerCase());
      }).toList()..sort((a, b) => a.dueDate.compareTo(b.dueDate));
      final empty = bills.isEmpty;

      return Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: ListView(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 180),
            children: [
              _BillsHeading(
                subtitle: _listSubtitle(bills.length, snapshot.bills.length),
                onAddBill: _addBill,
              ),
              const SizedBox(height: 18),
              TextField(
                controller: _search,
                onChanged: (value) => setState(() => _query = value),
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search_rounded),
                  hintText: 'Search bills',
                ),
              ),
              const SizedBox(height: 14),
              _BillFilters(
                filters: _filters,
                selected: _filter,
                onSelected: (filter) => setState(() => _filter = filter),
              ),
              const SizedBox(height: 16),
              AnimatedSwitcher(
                duration: HarborMotion.of(context, HarborMotion.content),
                switchInCurve: HarborMotion.curve,
                switchOutCurve: HarborMotion.reverseCurve,
                child: empty
                    ? _EmptyBills(
                        key: ValueKey('bills-empty-$_filter-$_query'),
                        noBills: snapshot.bills.isEmpty,
                        onAddBill: _addBill,
                      )
                    : GlassPanel(
                        key: ValueKey(
                          '$_filter|$_query|${bills.map((bill) => bill.id).join(',')}',
                        ),
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            for (var i = 0; i < bills.length; i++)
                              ObligationRow(
                                key: ValueKey(bills[i].id),
                                name: bills[i].name,
                                detail: _billDetail(
                                  bills[i],
                                  _statusFor(snapshot, bills[i]),
                                ),
                                amount: _statusFor(
                                  snapshot,
                                  bills[i],
                                ).displayAmount,
                                currencyCode: snapshot.preferences.currencyCode,
                                category: bills[i].category,
                                showDivider: i != bills.length - 1,
                                onTap: () =>
                                    context.push('/bill/${bills[i].id}'),
                              ),
                          ],
                        ),
                      ),
              ),
            ],
          ),
        ),
      );
    },
  );

  BillMoneyStatus _statusFor(LedgerSnapshot snapshot, Bill bill) {
    final paid = snapshot.payments
        .where((payment) => payment.billId == bill.id)
        .fold<int>(0, (sum, payment) => sum + payment.amount);
    return billMoneyStatus(bill, paid, DateTime.now());
  }

  String _listSubtitle(int shown, int total) {
    if (_query.isNotEmpty || _filter != 'All') {
      if (shown == 0) return 'No matching bills';
      return shown == 1 ? '1 bill' : '$shown bills';
    }
    return total == 1 ? '1 bill' : '$total bills';
  }
}

class _BillsHeading extends StatelessWidget {
  const _BillsHeading({required this.subtitle, required this.onAddBill});
  final String subtitle;
  final VoidCallback onAddBill;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Bills',
                style: TextStyle(
                  color: scheme.onSurface,
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -.7,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: context.harborMutedText(fontSize: 15, alpha: 0.55),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: onAddBill,
          tooltip: 'Add bill',
          icon: const Icon(Icons.add_rounded),
          color: scheme.onSurface,
        ),
      ],
    );
  }
}

class _BillFilters extends StatelessWidget {
  const _BillFilters({
    required this.filters,
    required this.selected,
    required this.onSelected,
  });

  final List<String> filters;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        for (final filter in filters)
          Padding(
            padding: const EdgeInsets.only(right: 18),
            child: InkWell(
              onTap: () => onSelected(filter),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: AnimatedDefaultTextStyle(
                  duration: HarborMotion.of(context, HarborMotion.save),
                  curve: HarborMotion.curve,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: selected == filter
                        ? FontWeight.w700
                        : FontWeight.w500,
                    color: selected == filter
                        ? scheme.primary
                        : context.harborOnSurface(0.55),
                  ),
                  child: Text(filter),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _EmptyBills extends StatelessWidget {
  const _EmptyBills({
    super.key,
    required this.noBills,
    required this.onAddBill,
  });
  final bool noBills;
  final VoidCallback onAddBill;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            noBills ? 'No bills yet' : 'No matching bills',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            noBills
                ? 'Add the bills you want to keep track of.'
                : 'Try a different search or filter.',
            style: context.harborMutedText(fontSize: 13, alpha: 0.62),
          ),
          if (noBills) ...[
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: onAddBill,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add a bill'),
            ),
          ],
        ],
      ),
    );
  }
}

String _billDetail(Bill bill, BillMoneyStatus status) {
  final due = formatDate(bill.dueDate);
  return switch (status.label) {
    'Paid' => 'Paid · $due',
    'Overdue' => 'Overdue · $due',
    _ => 'Due $due',
  };
}
