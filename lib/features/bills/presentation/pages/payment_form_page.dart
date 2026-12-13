import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/motion/harbor_motion.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/harbor_toast.dart';
import '../../../ledger/domain/entities/ledger_entities.dart';
import '../../../ledger/presentation/cubit/ledger_cubit.dart';

class PaymentFormPage extends StatefulWidget {
  const PaymentFormPage({super.key, required this.billId});
  final String billId;
  @override
  State<PaymentFormPage> createState() => _PaymentFormPageState();
}

class _PaymentFormPageState extends State<PaymentFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  late DateTime _date;
  bool _saving = false;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _date = dateOnly(DateTime.now());
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<LedgerCubit, LedgerState>(
    builder: (context, state) {
      final matches = state.snapshot.bills.where(
        (bill) => bill.id == widget.billId,
      );
      if (matches.isEmpty)
        return Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(),
          body: const Center(child: Text('This bill is no longer available.')),
        );
      final bill = matches.first;
      final paid = state.snapshot.payments
          .where((payment) => payment.billId == bill.id)
          .fold<int>(0, (sum, payment) => sum + payment.amount);
      final remaining = (bill.amount - paid).clamp(0, bill.amount).toInt();
      if (_amount.text.isEmpty) _amount.text = remaining.toString();
      return Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          leading: IconButton(
            onPressed: context.pop,
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          title: const Text('Record payment'),
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
            children: [
              Text(
                bill.name,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Text(
                'Due ${formatDate(bill.dueDate, year: true)} · ${formatMoney(remaining, state.snapshot.preferences.currencyCode)} remaining',
                style: context.harborMutedText(fontSize: 13, alpha: .62),
              ),
              const SizedBox(height: 18),
              Text(
                'Amount paid',
                style: context.harborMutedText(
                  fontSize: 13,
                  alpha: .58,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              TextFormField(
                controller: _amount,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: false,
                ),
                style: const TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.8,
                  height: 1.15,
                ),
                decoration: InputDecoration(
                  prefixIcon: Text(
                    '${currencySymbol(state.snapshot.preferences.currencyCode)} ',
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.8,
                      height: 1.15,
                    ),
                  ),
                  prefixIconConstraints: const BoxConstraints(
                    minWidth: 0,
                    minHeight: 0,
                  ),
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  focusedErrorBorder: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
                validator: (value) {
                  final parsed = int.tryParse(value ?? '');
                  return parsed == null || parsed <= 0 || parsed > remaining
                      ? 'Enter an amount up to ${formatMoney(remaining)}.'
                      : null;
                },
              ),
              const SizedBox(height: 14),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Paid on'),
                subtitle: Text(formatDate(_date, year: true)),
                trailing: const Icon(Icons.calendar_today_rounded),
                onTap: _pickDate,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _note,
                decoration: const InputDecoration(labelText: 'Note (optional)'),
              ),
              const SizedBox(height: 14),
              Text(
                'This payment is recorded from your entry. Drop27Payment does not connect to your bank.',
                style: context.harborMutedText(alpha: 0.6, fontSize: 12),
              ),
              const SizedBox(height: 22),
              FilledButton(
                onPressed: _saving ? null : () => _save(bill),
                child: AnimatedSwitcher(
                  duration: HarborMotion.of(context, HarborMotion.save),
                  child: _saved
                      ? const Row(
                          key: ValueKey('paid'),
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.check_rounded, size: 18),
                            SizedBox(width: 8),
                            Text('Recorded'),
                          ],
                        )
                      : const Text(key: ValueKey('confirm'), 'Confirm payment'),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final value = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 1),
    );
    if (value != null && mounted) setState(() => _date = dateOnly(value));
  }

  Future<void> _save(Bill bill) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final payment = Payment(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      billId: bill.id,
      amount: int.parse(_amount.text),
      date: _date,
      note: _note.text.trim(),
    );
    final success = await context.read<LedgerCubit>().recordPayment(payment);
    if (!mounted) return;
    if (success) {
      setState(() {
        _saved = true;
        _saving = false;
      });
      if (!HarborMotion.reduce(context)) {
        await Future<void>.delayed(const Duration(milliseconds: 280));
      }
      if (!mounted) return;
      final prefs = context.read<LedgerCubit>().state.snapshot.preferences;
      if (!prefs.interactiveTutorialCompleted) {
        await context.read<LedgerCubit>().updatePreferences(
          prefs.copyWith(interactiveTutorialCompleted: true),
          announce: false,
        );
        if (!mounted) return;
        showHarborToast(context, 'Tutorial finished. Payment recorded.');
      } else {
        showHarborToast(
          context,
          'Payment recorded',
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () =>
                context.read<LedgerCubit>().undoPayment(payment.id),
          ),
        );
      }
      context.pop();
    } else {
      setState(() => _saving = false);
      showHarborToast(
        context,
        context.read<LedgerCubit>().state.failure ??
            'Could not record payment.',
        isError: true,
      );
    }
  }
}
