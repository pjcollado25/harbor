import 'package:flutter/material.dart';

import '../../core/motion/harbor_motion.dart';

/// Settles the incoming tab with a short rise while keeping branches mounted.
class HarborBranchContainer extends StatefulWidget {
  const HarborBranchContainer({
    super.key,
    required this.currentIndex,
    required this.children,
  });

  final int currentIndex;
  final List<Widget> children;

  @override
  State<HarborBranchContainer> createState() => _HarborBranchContainerState();
}

class _HarborBranchContainerState extends State<HarborBranchContainer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: HarborMotion.tab,
    value: 1,
  );
  late int _visibleIndex = widget.currentIndex;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller.duration = HarborMotion.of(context, HarborMotion.tab);
  }

  @override
  void didUpdateWidget(covariant HarborBranchContainer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentIndex == _visibleIndex) return;
    _visibleIndex = widget.currentIndex;
    if (HarborMotion.reduce(context)) {
      _controller.value = 1;
    } else {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = HarborMotion.curve.transform(_controller.value);
        final animating = _controller.isAnimating;
        return Stack(
          fit: StackFit.expand,
          children: [
            for (var index = 0; index < widget.children.length; index++)
              _branch(
                index: index,
                t: t,
                animating: animating,
                child: widget.children[index],
              ),
          ],
        );
      },
    );
  }

  Widget _branch({
    required int index,
    required double t,
    required bool animating,
    required Widget child,
  }) {
    final isCurrent = index == _visibleIndex;
    final settling = isCurrent && animating;
    final dy = settling ? 6 * (1 - t) : 0.0;

    return Offstage(
      offstage: !isCurrent,
      child: TickerMode(
        enabled: isCurrent,
        child: IgnorePointer(
          ignoring: !isCurrent,
          child: Transform.translate(offset: Offset(0, dy), child: child),
        ),
      ),
    );
  }
}
