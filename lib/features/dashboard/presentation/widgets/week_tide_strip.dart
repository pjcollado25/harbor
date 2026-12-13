import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/motion/harbor_motion.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../ledger/domain/entities/ledger_entities.dart';

class WeekTideStrip extends StatelessWidget {
  const WeekTideStrip({super.key, required this.bills});

  final List<Bill> bills;

  @override
  Widget build(BuildContext context) {
    final today = dateOnly(DateTime.now());
    final days = List.generate(7, (index) => today.add(Duration(days: index)));
    final dueDays = {for (final bill in bills) dateOnly(bill.dueDate)};
    final scheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        for (final day in days)
          Expanded(
            child: _TideDay(
              day: day,
              isToday: day == today,
              hasBill: dueDays.contains(day),
              scheme: scheme,
            ),
          ),
      ],
    );
  }
}

class _TideDay extends StatelessWidget {
  const _TideDay({
    required this.day,
    required this.isToday,
    required this.hasBill,
    required this.scheme,
  });

  final DateTime day;
  final bool isToday;
  final bool hasBill;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    final weekday = DateFormat('EEEE').format(day);
    return Semantics(
      label: hasBill ? '$weekday ${day.day}, bill due' : '$weekday ${day.day}',
      child: Column(
        children: [
          Text(
            DateFormat('E').format(day).substring(0, 1),
            style: context.harborMutedText(fontSize: 11, alpha: .5),
          ),
          const SizedBox(height: 6),
          AnimatedContainer(
            duration: HarborMotion.of(context, HarborMotion.save),
            curve: HarborMotion.curve,
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isToday
                  ? scheme.primary.withValues(alpha: .16)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Text(
              '${day.day}',
              style: TextStyle(
                fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                color: scheme.onSurface,
              ),
            ),
          ),
          const SizedBox(height: 5),
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              color: hasBill ? scheme.primary : Colors.transparent,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}
