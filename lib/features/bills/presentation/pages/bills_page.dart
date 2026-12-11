import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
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
      final theme = Theme.of(context);
      final scheme = theme.colorScheme;
      final snapshot = state.snapshot;
      final bills = snapshot.bills.where((bill) {
        final status = _statusFor(snapshot, bill).label;
        return (_filter == 'All' ||
                (_filter == 'Open' ? status != 'Paid' : status == _filter)) &&
            bill.name.toLowerCase().contains(_query.toLowerCase());
      }).toList()..sort((a, b) => a.dueDate.compareTo(b.dueDate));
      final empty = bills.isEmpty;

      return Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        body: SafeArea(
          bottom: false,
          child: ListView.builder(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 126),
            itemCount: 3 + (empty ? 1 : bills.length),
            itemBuilder: (context, index) {
              if (index == 0) {
                return _BillsHeading(
                  subtitle: _listSubtitle(bills.length, snapshot.bills.length),
                  onAddBill: _addBill,
                );
              }
              if (index == 1) {
                return Padding(
                  padding: const EdgeInsets.only(top: 22),
                  child: TextField(
                    controller: _search,
                    onChanged: (value) => setState(() => _query = value),
                    style: TextStyle(color: scheme.onSurface, fontSize: 15),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: scheme.surface,
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: context.harborOnSurface(0.45),
                      ),
                      hintText: 'Search bills',
                      hintStyle: TextStyle(color: context.harborOnSurface(0.45)),
                      contentPadding: const EdgeInsets.symmetric(vertical: 15),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(17),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(17),
                        borderSide: theme.brightness == Brightness.light
                            ? BorderSide(color: scheme.outline)
                            : BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(17),
                        borderSide: theme.brightness == Brightness.light
                            ? BorderSide(color: scheme.outline)
                            : BorderSide.none,
                      ),
                    ),
                  ),
                );
              }
              if (index == 2) {
                return Padding(
                  padding: const EdgeInsets.only(top: 15, bottom: 12),
                  child: _BillFilters(
                    filters: _filters,
                    selected: _filter,
                    onSelected: (filter) => setState(() => _filter = filter),
                  ),
                );
              }
              if (empty) {
                return _EmptyBills(
                  noBills: snapshot.bills.isEmpty,
                  onAddBill: _addBill,
                );
              }

              final bill = bills[index - 3];
              final status = _statusFor(snapshot, bill);
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: ObligationRow(
                  key: ValueKey(bill.id),
                  name: bill.name,
                  detail: _billDetail(bill, status),
                  amount: status.displayAmount,
                  currencyCode: snapshot.preferences.currencyCode,
                  category: bill.category,
                  onTap: () => context.push('/bill/${bill.id}'),
                ),
              );
            },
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
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final filter in filters)
            Padding(
              padding: const EdgeInsets.only(right: 20),
              child: InkWell(
                onTap: () => onSelected(filter),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    filter,
                    style: TextStyle(
                      color: selected == filter
                          ? scheme.onSurface
                          : context.harborOnSurface(0.45),
                      fontSize: 14,
                      fontWeight: selected == filter
                          ? FontWeight.w600
                          : FontWeight.w400,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptyBills extends StatelessWidget {
  const _EmptyBills({required this.noBills, required this.onAddBill});
  final bool noBills;
  final VoidCallback onAddBill;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            noBills ? 'No bills yet' : 'No matching bills',
            style: TextStyle(
              color: scheme.onSurface,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            noBills
                ? 'Add the bills you want to keep track of.'
                : 'Try a different search or filter.',
            style: context.harborMutedText(fontSize: 13, alpha: 0.55),
          ),
          if (noBills)
            TextButton(onPressed: onAddBill, child: const Text('Add a bill')),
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
