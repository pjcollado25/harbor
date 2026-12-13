import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harbor/core/motion/harbor_motion.dart';
import 'package:harbor/shared/widgets/harbor_branch_container.dart';

void main() {
  testWidgets('Reduce Motion collapses durations to zero', (tester) async {
    late Duration duration;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: Builder(
          builder: (context) {
            duration = HarborMotion.of(context, HarborMotion.tab);
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(duration, Duration.zero);
  });

  testWidgets('tab branches settle with a short rise', (tester) async {
    var index = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) => Column(
            children: [
              TextButton(
                onPressed: () => setState(() => index = 1),
                child: const Text('Next tab'),
              ),
              Expanded(
                child: HarborBranchContainer(
                  currentIndex: index,
                  children: const [
                    Center(child: Text('Today')),
                    Center(child: Text('Plan')),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Plan'), findsNothing);

    await tester.tap(find.text('Next tab'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    expect(find.text('Today'), findsNothing);
    expect(find.text('Plan'), findsOneWidget);
    final mid = tester.getTopLeft(find.text('Plan'));

    await tester.pumpAndSettle();
    expect(find.text('Today'), findsNothing);
    expect(find.text('Plan'), findsOneWidget);
    expect(tester.getTopLeft(find.text('Plan')).dy, lessThan(mid.dy));
  });
}
