import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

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
    // ── Slide 1: Core Benefit (Buffer) ──────────────────────
    (
      badge: 'BENEFIT',
      icon: Icons.account_balance_wallet_outlined,
      headline: 'Know Your True Buffer',
      body:
          "Stop guessing what's safe to spend. Drop27Payment subtracts all your upcoming bills from your funds so you always know your real margin.",
      previewType: _PreviewType.buffer,
    ),
    // ── Slide 2: Core Benefit (Privacy) ─────────────────────
    (
      badge: 'PRIVACY',
      icon: Icons.lock_outline_rounded,
      headline: '100% Private & Offline',
      body:
          'Your financial data never leaves this phone. No bank logins, no accounts, and no servers. Purely on-device.',
      previewType: _PreviewType.privacy,
    ),
    // ── Step 1 Tutorial: Add Starting Funds ──────────────────
    (
      badge: 'STEP 1 · TUTORIAL',
      icon: Icons.savings_outlined,
      headline: 'Set Your Starting Balance',
      body:
          'Start by entering your current available money. This forms the foundation of your plan and safe spending calculation.',
      previewType: _PreviewType.startingFunds,
    ),
    // ── Step 2 Tutorial: Track Upcoming Bills ────────────────
    (
      badge: 'STEP 2 · TUTORIAL',
      icon: Icons.receipt_long_outlined,
      headline: 'Add Your Recurring Bills',
      body:
          'List rent, utilities, subscriptions, or credit cards with their due dates. Drop27Payment organizes them in a clear timeline.',
      previewType: _PreviewType.bills,
    ),
    // ── Step 3 Tutorial: Plan Against Income ─────────────────
    (
      badge: 'STEP 3 · TUTORIAL',
      icon: Icons.payments_outlined,
      headline: 'Map Paydays & Stay Ahead',
      body:
          'Add your expected paydays. Drop27Payment aligns bills with your income drops so you never fall short before payday.',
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
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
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

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar with Skip button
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
                  if (!isLastSlide)
                    TextButton(
                      onPressed: () => _finish(context),
                      child: const Text('Skip'),
                    )
                  else
                    const SizedBox(height: 48),
                ],
              ),
            ),

            // ── PageView ──────────────────────────────────────────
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

            // ── Dot indicators ────────────────────────────────────
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_slides.length, (index) {
                  final isActive = index == _currentPage;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: isActive ? 22 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(
                        alpha: isActive ? 1.0 : 0.25,
                      ),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  );
                }),
              ),
            ),

            // ── CTA area ──────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: isLastSlide
                    ? FilledButton(
                        key: const ValueKey('finish'),
                        onPressed: _isFinishing ? null : () => _finish(context),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(double.infinity, 52),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: _isFinishing
                            ? const HarborLoader(size: 32)
                            : const Text(
                                'Get Started',
                                style: TextStyle(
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
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: .5),
                            ),
                          ),
                          FilledButton.icon(
                            onPressed: _nextPage,
                            icon: const Icon(Icons.arrow_forward_rounded,
                                size: 18),
                            label: const Text('Next'),
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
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
          title: 'Available Buffer',
          subtitle: '₱14,500 safe to spend',
          highlight: '3 bills (₱8,200) reserved',
        );
      case _PreviewType.privacy:
        return _TutorialCard(
          icon: Icons.phone_android_rounded,
          title: '100% Local Ledger',
          subtitle: 'Zero network calls · Saved in device Hive storage',
          highlight: 'Private on lock screen',
        );
      case _PreviewType.startingFunds:
        return _TutorialCard(
          icon: Icons.account_balance_rounded,
          title: 'Starting Balance',
          subtitle: 'Settings > Starting amount',
          highlight: 'e.g. ₱25,000 in your wallet or account',
        );
      case _PreviewType.bills:
        return _TutorialCard(
          icon: Icons.receipt_outlined,
          title: 'Upcoming Bills List',
          subtitle: 'Electricity (Due in 3 days) · ₱3,450',
          highlight: 'Automatic on-device notifications',
        );
      case _PreviewType.income:
        return _TutorialCard(
          icon: Icons.event_available_rounded,
          title: 'Income Drops (Sahod)',
          subtitle: 'Next Payday: 15th · ₱22,000',
          highlight: 'Bills matched against pay cycles',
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
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.onSurface.withValues(alpha: .1),
        ),
      ),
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
                    color:
                        theme.colorScheme.onSurface.withValues(alpha: .6),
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
