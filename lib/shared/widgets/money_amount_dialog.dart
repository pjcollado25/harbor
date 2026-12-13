import 'package:flutter/material.dart';

import '../../core/utils/formatters.dart';

/// Amount field decoration that follows the selected currency.
InputDecoration moneyAmountDecorationFor(String currencyCode) =>
    InputDecoration(
      labelText: 'Amount',
      prefixIcon: Text('${currencySymbol(currencyCode)} '),
      prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
      floatingLabelBehavior: FloatingLabelBehavior.always,
    );

/// Peso prefix stays visible before the field is focused.
final moneyAmountDecoration = moneyAmountDecorationFor('PHP');

/// Owns its text controller until the dialog route has finished closing.
Future<int?> showMoneyAmountDialog(
  BuildContext context, {
  required String title,
  String initialAmount = '',
  String currencyCode = 'PHP',
}) {
  return showDialog<int>(
    context: context,
    builder: (context) => _MoneyAmountDialog(
      title: title,
      initialAmount: initialAmount,
      currencyCode: currencyCode,
    ),
  );
}

class _MoneyAmountDialog extends StatefulWidget {
  const _MoneyAmountDialog({
    required this.title,
    required this.initialAmount,
    required this.currencyCode,
  });

  final String title;
  final String initialAmount;
  final String currencyCode;

  @override
  State<_MoneyAmountDialog> createState() => _MoneyAmountDialogState();
}

class _MoneyAmountDialogState extends State<_MoneyAmountDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialAmount);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        decoration: moneyAmountDecorationFor(widget.currencyCode),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () =>
              Navigator.pop(context, int.tryParse(_controller.text)),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
