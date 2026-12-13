import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/motion/harbor_motion.dart';
import '../../../../shared/widgets/glass_panel.dart';
import '../../../../shared/widgets/harbor_loader.dart';
import '../../../ledger/presentation/cubit/ledger_cubit.dart';
import '../widgets/onboarding_slide.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _isFinishing = false;

  static const _slides = [
    (
      badge: 'START',
      icon: Icons.account_balance_wallet_outlined,
      headline: 'See what is still due',
      body:
          'Enter the money you have and the bills you need to pay. Drop27Payment shows what is still due from your own entries.',
      previewType: _PreviewType.buffer,
    ),
    (
      badge: 'PRIVATE',
      icon: Icons.lock_outline_rounded,
      headline: 'Stays on this phone',
      body:
          'Your bills, payments, and income stay on this device. There is no bank login and no account. Drop27Payment is a personal planner, not a bank or financial advisor.',
      previewType: _PreviewType.privacy,
    ),
    (
      badge: 'STEP 1',
      icon: Icons.savings_outlined,
      headline: 'Enter starting money',
      body:
          'Start with the money you have now. You can change this later on Today or in Settings.',
      previewType: _PreviewType.startingFunds,
    ),
    (
      badge: 'STEP 2',
      icon: Icons.receipt_long_outlined,
      headline: 'Add your bills',
      body:
          'Add rent, utilities, or subscriptions with the due date. They appear on Today so you can see what is next.',
      previewType: _PreviewType.bills,
    ),
    (
      badge: 'STEP 3',
      icon: Icons.payments_outlined,
      headline: 'Add expected income',
      body:
          'Add money you expect to receive. Expected income stays separate until you mark it received.',
      previewType: _PreviewType.income,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    _pageController.nextPage(
      duration: HarborMotion.of(context, const Duration(milliseconds: 320)),
      curve: HarborMotion.curve,
    );
  }

  Future<void> _leave(BuildContext context) async {
    final replay = context
        .read<LedgerCubit>()
        .state
        .snapshot
        .preferences
        .hasCompletedOnboarding;
    if (replay) {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/settings');
      }
      return;
    }
    await _finish(context);
  }

  Future<void> _finish(BuildContext context) async {
    if (_isFinishing) return;
    setState(() => _isFinishing = true);

    final cubit = context.read<LedgerCubit>();
    await cubit.completeOnboarding(isDemoMode: false);
    if (!context.mounted) return;
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLastSlide = _currentPage == _slides.length - 1;
    final replay = context
        .watch<LedgerCubit>()
        .state
        .snapshot
        .preferences
        .hasCompletedOnboarding;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Drop27Payment',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurface.withValues(alpha: .5),
                    ),
                  ),
                  if (replay)
                    TextButton(
                      onPressed: () => _leave(context),
                      child: const Text('Close'),
                    )
                  else if (!isLastSlide)
                    TextButton(
                      onPressed: () => _finish(context),
                      child: const Text('Skip'),
                    )
                  else
                    const SizedBox(height: 48),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _slides.length,
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                itemBuilder: (context, index) {
                  final slide = _slides[index];
                  return OnboardingSlide(
                    badge: slide.badge,
                    icon: slide.icon,
                    headline: slide.headline,
                    body: slide.body,
                    preview: _buildPreview(slide.previewType, theme),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_slides.length, (index) {
                  final isActive = index == _currentPage;
                  return AnimatedContainer(
                    duration: HarborMotion.of(context, HarborMotion.content),
                    curve: HarborMotion.curve,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: isActive ? 22 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(
                        alpha: isActive ? 1.0 : 0.28,
                      ),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  );
                }),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
              child: AnimatedSwitcher(
                duration: HarborMotion.of(
                  context,
                  const Duration(milliseconds: 280),
                ),
                child: isLastSlide
                    ? FilledButton(
                        key: const ValueKey('finish'),
                        onPressed: _isFinishing
                            ? null
                            : () => replay ? _leave(context) : _finish(context),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(double.infinity, 52),
                        ),
                        child: _isFinishing
                            ? const HarborLoader(size: 32)
                            : Text(
                                replay ? 'Done' : 'Get Started',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                ),
                              ),
                      )
                    : Row(
                        key: const ValueKey('next_row'),
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Step ${_currentPage + 1} of ${_slides.length}',
                            style: TextStyle(
                              fontSize: 13,
                              color: theme.colorScheme.onSurface.withValues(
                                alpha: .5,
                              ),
                            ),
                          ),
                          FilledButton.icon(
                            onPressed: _nextPage,
                            icon: const Icon(
                              Icons.arrow_forward_rounded,
                              size: 18,
                            ),
                            label: const Text('Next'),
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreview(_PreviewType type, ThemeData theme) {
    switch (type) {
      case _PreviewType.buffer:
        return _TutorialCard(
          icon: Icons.shield_outlined,
          title: 'Money you entered',
          subtitle: '₱14,500 from your entries',
          highlight: '3 bills still due',
        );
      case _PreviewType.privacy:
        return _TutorialCard(
          icon: Icons.phone_android_rounded,
          title: 'Saved on this phone',
          subtitle: 'No bank connection',
          highlight: 'Private on the lock screen',
        );
      case _PreviewType.startingFunds:
        return _TutorialCard(
          icon: Icons.account_balance_rounded,
          title: 'Starting money',
          subtitle: 'Today or Settings',
          highlight: 'Example: ₱25,000 you have now',
        );
      case _PreviewType.bills:
        return _TutorialCard(
          icon: Icons.receipt_outlined,
          title: 'Upcoming bills',
          subtitle: 'Electricity · Due in 3 days · ₱3,450',
          highlight: 'Reminders stay on this device',
        );
      case _PreviewType.income:
        return _TutorialCard(
          icon: Icons.event_available_rounded,
          title: 'Expected income',
          subtitle: 'Next payday · ₱22,000',
          highlight: 'Mark received only after it arrives',
        );
    }
  }
}

enum _PreviewType { buffer, privacy, startingFunds, bills, income }

class _TutorialCard extends StatelessWidget {
  const _TutorialCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.highlight,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String highlight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GlassPanel(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      radius: 16,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: theme.colorScheme.primary, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: theme.colorScheme.onSurface.withValues(alpha: .6),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  highlight,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
