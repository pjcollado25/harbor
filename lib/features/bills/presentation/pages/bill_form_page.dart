import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/motion/harbor_motion.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/glass_chrome.dart';
import '../../../../shared/widgets/glass_panel.dart';
import '../../../../shared/widgets/harbor_toast.dart';
import '../../../../shared/widgets/obligation_row.dart';
import '../../../ledger/domain/entities/ledger_entities.dart';
import '../../../ledger/presentation/cubit/ledger_cubit.dart';

const _billCategories = [
  'Home',
  'Utilities',
  'Transport',
  'Health',
  'Subscriptions',
  'Other',
];

/// Shows the bill form as a modal bottom sheet.
Future<bool?> showBillFormBottomSheet(BuildContext context, {Bill? bill}) {
  final theme = Theme.of(context);
  final cubit = context.read<LedgerCubit>();
  final dark = theme.brightness == Brightness.dark;
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: dark ? .45 : .28),
    useSafeArea: true,
    sheetAnimationStyle: HarborMotion.sheetStyle(context),
    builder: (sheetContext) => BlocProvider<LedgerCubit>.value(
      value: cubit,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        child: HarborGlassChrome(
          edge: HarborGlassChromeEdge.rounded,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
          blurSigma: 28,
          tint: dark
              ? const Color(0xFF101C27).withValues(alpha: .92)
              : Colors.white.withValues(alpha: .94),
          child: BillFormPage(bill: bill, isBottomSheet: true),
        ),
      ),
    ),
  );
}

class BillFormPage extends StatefulWidget {
  const BillFormPage({super.key, this.bill, this.isBottomSheet = false});
  final Bill? bill;
  final bool isBottomSheet;

  @override
  State<BillFormPage> createState() => _BillFormPageState();
}

class _BillFormPageState extends State<BillFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _amount;
  late DateTime _dueDate;
  late BillFrequency _frequency;
  late String _category;
  late int _reminderDays;
  late bool _estimate;
  bool _saving = false;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    final bill = widget.bill;
    _name = TextEditingController(text: bill?.name ?? '');
    _amount = TextEditingController(text: bill?.amount.toString() ?? '');
    _dueDate = bill?.dueDate ?? DateTime.now().add(const Duration(days: 7));
    _frequency = bill?.frequency ?? BillFrequency.monthly;
    _category = bill?.category ?? 'Utilities';
    _reminderDays = bill?.reminderDays ?? 3;
    _estimate = bill?.isEstimate ?? false;
    _name.addListener(_onDraftChanged);
    _amount.addListener(_onDraftChanged);
  }

  void _onDraftChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _name
      ..removeListener(_onDraftChanged)
      ..dispose();
    _amount
      ..removeListener(_onDraftChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final titleText = widget.bill == null ? 'Add a bill' : 'Edit bill';
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final currency = context
        .read<LedgerCubit>()
        .state
        .snapshot
        .preferences
        .currencyCode;
    final previewName = _name.text.trim().isEmpty
        ? 'New bill'
        : _name.text.trim();
    final previewAmount = int.tryParse(_amount.text) ?? 0;
    final symbol = currencySymbol(currency);

    final formContent = Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 8, 20, 28 + bottomInset),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Amount',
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
                  '$symbol ',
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
                hintText: '0',
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
              validator: (value) {
                final amount = int.tryParse(value ?? '');
                return amount == null || amount <= 0
                    ? 'Enter an amount greater than zero.'
                    : null;
              },
            ),
            const SizedBox(height: 16),
            GlassPanel(
              padding: EdgeInsets.zero,
              child: ObligationRow(
                name: previewName,
                detail: 'Due ${formatDate(_dueDate)} · $_category',
                amount: previewAmount,
                currencyCode: currency,
                category: _category,
              ),
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Bill or payee name',
                hintText: 'e.g. Internet service',
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter a bill name.'
                  : null,
            ),
            const SizedBox(height: 12),
            GlassPanel(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  SwitchListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14),
                    title: const Text('Variable amount'),
                    subtitle: const Text('This amount is an estimate'),
                    value: _estimate,
                    onChanged: (value) => setState(() => _estimate = value),
                  ),
                  const Divider(height: 1, indent: 14),
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14),
                    title: const Text('Next due date'),
                    trailing: Text(
                      formatDate(_dueDate, year: true),
                      style: context.harborMutedText(fontSize: 14, alpha: .7),
                    ),
                    onTap: _chooseDate,
                  ),
                  const Divider(height: 1, indent: 14),
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14),
                    title: const Text('Frequency'),
                    trailing: Text(
                      _frequencyLabel(_frequency),
                      style: context.harborMutedText(fontSize: 14, alpha: .7),
                    ),
                    onTap: () => _pickFrequency(),
                  ),
                  const Divider(height: 1, indent: 14),
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14),
                    title: const Text('Category'),
                    trailing: Text(
                      _category,
                      style: context.harborMutedText(fontSize: 14, alpha: .7),
                    ),
                    onTap: () => _pickCategory(),
                  ),
                  const Divider(height: 1, indent: 14),
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14),
                    title: const Text('Reminder'),
                    trailing: Text(
                      _reminderLabel(_reminderDays),
                      style: context.harborMutedText(fontSize: 14, alpha: .7),
                    ),
                    onTap: () => _pickReminder(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Reminders stay on this device. You can change notification permission in Settings.',
              style: context.harborMutedText(alpha: 0.58, fontSize: 12),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: AnimatedSwitcher(
                duration: HarborMotion.of(context, HarborMotion.save),
                child: _saved
                    ? const Row(
                        key: ValueKey('saved'),
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check_rounded, size: 18),
                          SizedBox(width: 8),
                          Text('Saved'),
                        ],
                      )
                    : Text(
                        key: const ValueKey('save'),
                        widget.bill == null ? 'Save bill' : 'Save changes',
                      ),
              ),
            ),
          ],
        ),
      ),
    );

    if (widget.isBottomSheet) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 8),
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: .2),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 12, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    titleText,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    icon: const Icon(Icons.close_rounded),
                    tooltip: 'Close',
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(child: formContent),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(false),
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Back',
        ),
        title: Text(titleText),
      ),
      body: formContent,
    );
  }

  Future<void> _chooseDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 20),
    );
    if (date != null && mounted) setState(() => _dueDate = dateOnly(date));
  }

  Future<void> _pickFrequency() async {
    final selected = await _pickOption<BillFrequency>(
      title: 'Frequency',
      options: [
        for (final frequency in BillFrequency.values)
          (frequency, _frequencyLabel(frequency)),
      ],
      current: _frequency,
    );
    if (selected != null && mounted) setState(() => _frequency = selected);
  }

  Future<void> _pickCategory() async {
    final selected = await _pickOption<String>(
      title: 'Category',
      options: [for (final category in _billCategories) (category, category)],
      current: _category,
    );
    if (selected != null && mounted) setState(() => _category = selected);
  }

  Future<void> _pickReminder() async {
    final selected = await _pickOption<int>(
      title: 'Reminder',
      options: const [
        (0, 'No reminder'),
        (1, '1 day before'),
        (3, '3 days before'),
        (7, '7 days before'),
      ],
      current: _reminderDays,
    );
    if (selected != null && mounted) setState(() => _reminderDays = selected);
  }

  Future<T?> _pickOption<T>({
    required String title,
    required List<(T, String)> options,
    required T current,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      showDragHandle: true,
      sheetAnimationStyle: HarborMotion.sheetStyle(context),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            for (final option in options)
              ListTile(
                title: Text(option.$2),
                trailing: option.$1 == current
                    ? Icon(
                        Icons.check_rounded,
                        color: Theme.of(context).colorScheme.primary,
                      )
                    : null,
                onTap: () => Navigator.pop(context, option.$1),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final id =
        widget.bill?.id ?? DateTime.now().microsecondsSinceEpoch.toString();
    final bill = Bill(
      id: id,
      name: _name.text,
      amount: int.parse(_amount.text),
      dueDate: _dueDate,
      frequency: _frequency,
      category: _category,
      isEstimate: _estimate,
      reminderDays: _reminderDays,
      isActive: widget.bill?.isActive ?? true,
    );
    final saved = await context.read<LedgerCubit>().saveBill(bill);
    if (!mounted) return;
    if (saved) {
      setState(() {
        _saved = true;
        _saving = false;
      });
      if (!HarborMotion.reduce(context)) {
        await Future<void>.delayed(const Duration(milliseconds: 280));
      }
      if (mounted) Navigator.of(context).pop(true);
    } else {
      setState(() => _saving = false);
      final message =
          context.read<LedgerCubit>().state.failure ??
          'Could not save this bill.';
      showHarborToast(context, message, isError: true);
    }
  }

  String _frequencyLabel(BillFrequency value) => value.label;

  String _reminderLabel(int days) => switch (days) {
    0 => 'No reminder',
    1 => '1 day before',
    _ => '$days days before',
  };
}
