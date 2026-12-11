import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:soft_edge_blur/soft_edge_blur.dart';

import '../../features/ledger/presentation/cubit/ledger_cubit.dart';
import 'harbor_sticky_header_surface.dart';
import 'native_frost_tab_bar.dart';

class HarborShell extends StatefulWidget {
  const HarborShell({super.key, required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  static const destinations = <HarborNavDestination>[
    HarborNavDestination(
      label: 'Today',
      icon: Icons.home_outlined,
      symbol: 'house',
    ),
    HarborNavDestination(
      label: 'Plan',
      icon: Icons.calendar_month_outlined,
      symbol: 'calendar',
    ),
    HarborNavDestination(
      label: 'Bills',
      icon: Icons.receipt_long_outlined,
      symbol: 'doc.text',
    ),
    HarborNavDestination(
      label: 'Activity',
      icon: Icons.show_chart_rounded,
      symbol: 'chart.line.uptrend.xyaxis',
    ),
    HarborNavDestination(
      label: 'Settings',
      icon: Icons.settings_outlined,
      symbol: 'gearshape',
    ),
  ];

  @override
  State<HarborShell> createState() => _HarborShellState();
}

class _HarborShellState extends State<HarborShell> {
  bool _notificationPromptStarted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _maybePromptForNotifications();
    });
  }

  Future<void> _maybePromptForNotifications() async {
    if (_notificationPromptStarted) return;
    _notificationPromptStarted = true;
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;

    final ledgerCubit = context.read<LedgerCubit>();
    final preferences = ledgerCubit.state.snapshot.preferences;
    if (preferences.reminderPromptDismissed) return;
    if (ledgerCubit.state.snapshot.bills.isEmpty) return;
    final enabled = await ledgerCubit.checkReminderPermission();
    if (!mounted || enabled) return;

    final shouldRequest = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.notifications_active_outlined),
        title: const Text('Turn on bill reminders?'),
        content: const Text(
          'Allow Drop27Payment to notify you before a bill is due. Your reminders stay on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Not now'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (shouldRequest != true) {
      await ledgerCubit.updatePreferences(
        ledgerCubit.state.snapshot.preferences.copyWith(
          reminderPromptDismissed: true,
        ),
        announce: false,
      );
      return;
    }

    final granted = await ledgerCubit.requestReminderPermission();
    if (!mounted || granted) return;

    final openSettings = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.notifications_off_outlined),
        title: const Text('Notifications are turned off'),
        content: const Text(
          'You can still use Drop27Payment. Turn on notifications in your device settings to receive bill reminders.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Not now'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
    if (openSettings == true && mounted) {
      await ledgerCubit.openReminderSettings();
    }
  }

  @override
  Widget build(BuildContext context) {
    final navigationShell = widget.navigationShell;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final isDemoMode = context
        .watch<LedgerCubit>()
        .state
        .snapshot
        .preferences
        .isDemoMode;
    // SoftEdgeBlur under a native UITabBar muddies system Liquid Glass.
    // Keep it for Android Flutter glass only.
    final useSoftBottomEdge = kIsWeb || !Platform.isIOS;
    final body = Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      body: SafeArea(
        top: false,
        bottom: false,
        child: Column(
          children: [
            if (isDemoMode) const _DemoModeBanner(),
            Expanded(child: navigationShell),
          ],
        ),
      ),
    );

    return Stack(
      fit: StackFit.expand,
      children: [
        _AmbientBackdrop(dark: dark),
        if (useSoftBottomEdge)
          SoftEdgeBlur(
            edges: [
              HarborSoftEdgeBlur.bottomScrollEdge(
                context,
                height: HarborSoftEdgeBlur.bottomEdgeHeight(context),
              ),
            ],
            child: body,
          )
        else
          body,
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: HarborFrostBottomNav(
            destinations: HarborShell.destinations,
            currentIndex: navigationShell.currentIndex,
            onDestinationSelected: (index) => navigationShell.goBranch(
              index,
              initialLocation: index == navigationShell.currentIndex,
            ),
          ),
        ),
      ],
    );
  }
}

class _DemoModeBanner extends StatelessWidget {
  const _DemoModeBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
      width: double.infinity,
      color: const Color(0xFF255D96),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: const Text(
              'Demo Mode — sample data loaded',
              style: TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              textStyle: const TextStyle(fontSize: 12),
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            onPressed: () => context.read<LedgerCubit>().exitDemoMode(),
            child: const Text('Exit'),
          ),
        ],
      ),
    );
  }
}

class _AmbientBackdrop extends StatelessWidget {
  const _AmbientBackdrop({required this.dark});
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: dark
              ? const [Color(0xFF0A0A0A), Color(0xFF0A0A0A)]
              : const [Color(0xFFF8FAFC), Color(0xFFEEF2F6)],
        ),
      ),
    );
  }
}
