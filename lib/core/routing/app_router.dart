import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/activity/presentation/pages/activity_page.dart';
import '../../features/bills/presentation/pages/bill_detail_page.dart';
import '../../features/bills/presentation/pages/bill_form_page.dart';
import '../../features/bills/presentation/pages/bills_page.dart';
import '../../features/bills/presentation/pages/payment_form_page.dart';
import '../../features/dashboard/presentation/pages/today_page.dart';
import '../../features/ledger/domain/entities/ledger_entities.dart';
import '../../features/ledger/presentation/cubit/ledger_cubit.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../../features/plan/presentation/pages/income_form_page.dart';
import '../../features/plan/presentation/pages/plan_page.dart';
import '../../features/settings/presentation/pages/privacy_policy_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/settings/presentation/pages/support_page.dart';
import '../../core/motion/harbor_motion.dart';
import '../../shared/widgets/harbor_branch_container.dart';
import '../../shared/widgets/harbor_shell.dart';

GoRouter createAppRouter() => GoRouter(
  initialLocation: '/',
  redirect: (context, state) {
    final preferences = context.read<LedgerCubit>().state.snapshot.preferences;
    final onboarding = state.matchedLocation == '/onboarding';
    if (!preferences.hasCompletedOnboarding && !onboarding) {
      return '/onboarding';
    }
    return null;
  },
  routes: [
    StatefulShellRoute(
      builder: (context, state, shell) => HarborShell(navigationShell: shell),
      navigatorContainerBuilder: (context, shell, children) =>
          HarborBranchContainer(
            currentIndex: shell.currentIndex,
            children: children,
          ),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/', builder: (context, state) => const TodayPage()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/plan',
              builder: (context, state) => const PlanPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/bills',
              builder: (context, state) => const BillsPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/activity',
              builder: (context, state) => const ActivityPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/settings',
              builder: (context, state) => const SettingsPage(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/bills/new',
      pageBuilder: (context, state) => harborPage(
        context: context,
        key: state.pageKey,
        child: const BillFormPage(),
      ),
    ),
    GoRoute(
      path: '/bill/:id',
      pageBuilder: (context, state) => harborPage(
        context: context,
        key: state.pageKey,
        child: BillDetailPage(billId: state.pathParameters['id']!),
      ),
    ),
    GoRoute(
      path: '/bill/:id/edit',
      pageBuilder: (context, state) {
        final id = state.pathParameters['id']!;
        final extra = state.extra;
        final bills = context.read<LedgerCubit>().state.snapshot.bills.where(
          (bill) => bill.id == id,
        );
        final bill = extra is Bill
            ? extra
            : bills.isEmpty
            ? null
            : bills.first;
        return harborPage(
          context: context,
          key: state.pageKey,
          child: bill == null
              ? const _MissingRoute(title: 'Bill not found')
              : BillFormPage(bill: bill),
        );
      },
    ),
    GoRoute(
      path: '/bill/:id/payment',
      pageBuilder: (context, state) => harborPage(
        context: context,
        key: state.pageKey,
        child: PaymentFormPage(billId: state.pathParameters['id']!),
      ),
    ),
    GoRoute(
      path: '/income/new',
      pageBuilder: (context, state) => harborPage(
        context: context,
        key: state.pageKey,
        child: const IncomeFormPage(),
      ),
    ),
    GoRoute(
      path: '/onboarding',
      pageBuilder: (context, state) => harborPage(
        context: context,
        key: state.pageKey,
        child: const OnboardingPage(),
      ),
    ),
    GoRoute(
      path: '/privacy',
      pageBuilder: (context, state) => harborPage(
        context: context,
        key: state.pageKey,
        child: const PrivacyPolicyPage(),
      ),
    ),
    GoRoute(
      path: '/support',
      pageBuilder: (context, state) => harborPage(
        context: context,
        key: state.pageKey,
        child: const SupportPage(),
      ),
    ),
  ],
  errorBuilder: (context, state) =>
      _MissingRoute(title: 'Page not found', message: state.error?.toString()),
);

class _MissingRoute extends StatelessWidget {
  const _MissingRoute({required this.title, this.message});
  final String title;
  final String? message;
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.transparent,
    appBar: AppBar(),
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            if (message != null) Text(message!),
            const SizedBox(height: 12),
            FilledButton(onPressed: context.pop, child: const Text('Go back')),
          ],
        ),
      ),
    ),
  );
}
