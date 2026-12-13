import 'package:flutter/material.dart';

import '../../core/motion/harbor_motion.dart';
import 'harbor_loader.dart';

class HarborSplashScreen extends StatefulWidget {
  const HarborSplashScreen({super.key});

  @override
  State<HarborSplashScreen> createState() => _HarborSplashScreenState();
}

class _HarborSplashScreenState extends State<HarborSplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breathing = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  late final Animation<double> _scale = Tween<double>(
    begin: .96,
    end: 1.04,
  ).animate(CurvedAnimation(parent: _breathing, curve: Curves.easeInOut));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (HarborMotion.reduce(context)) {
      _breathing
        ..stop()
        ..value = 1;
    } else if (!_breathing.isAnimating) {
      _breathing.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _breathing.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Semantics(
        label: 'Loading Drop27Payment',
        child: SizedBox.expand(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ScaleTransition(
                scale: _scale,
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: colors.primary.withValues(alpha: .10),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: colors.onSurface.withValues(alpha: .20),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: colors.primary.withValues(alpha: .12),
                        blurRadius: 28,
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '27',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.8,
                      color: colors.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Text(
                'Drop27Payment',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -.5,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                'Your bills stay on this device',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurface.withValues(alpha: .62),
                ),
              ),
              const SizedBox(height: 34),
              const HarborLoader(size: 180),
            ],
          ),
        ),
      ),
    );
  }
}
