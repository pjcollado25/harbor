import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/release/app_release_links.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/glass_panel.dart';
import '../../../../shared/widgets/harbor_sticky_scroll.dart';
import '../../../../shared/widgets/harbor_toast.dart';
import '../../../../shared/widgets/harbor_widgets.dart';
import '../../../../shared/widgets/money_amount_dialog.dart';
import '../../../ledger/domain/entities/ledger_entities.dart';
import '../../../ledger/presentation/cubit/ledger_cubit.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key, this.packageInfoFuture});

  final Future<PackageInfo>? packageInfoFuture;

  static String formatVersion(PackageInfo info) {
    if (info.version.isEmpty && info.buildNumber.isEmpty) {
      return '';
    }
    if (info.buildNumber.isEmpty) {
      return 'Version ${info.version}';
    }
    if (info.version.isEmpty) {
      return 'Build ${info.buildNumber}';
    }
    return 'Version ${info.version} (Build ${info.buildNumber})';
  }

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final Future<PackageInfo> _packageInfoFuture;

  @override
  void initState() {
    super.initState();
    _packageInfoFuture = (widget.packageInfoFuture ?? _loadPackageInfo())
        .catchError((_) {
          return PackageInfo(
            appName: 'Drop27Payment',
            packageName: 'com.harbor.app',
            version: '',
            buildNumber: '',
            buildSignature: '',
          );
        });
  }

  static Future<PackageInfo> _loadPackageInfo() async {
    try {
      return await PackageInfo.fromPlatform();
    } catch (_) {
      return PackageInfo(
        appName: 'Drop27Payment',
        packageName: 'com.harbor.app',
        version: '1.0.0',
        buildNumber: '4',
        buildSignature: '',
      );
    }
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<LedgerCubit, LedgerState>(
    listenWhen: (before, after) =>
        before.message != after.message || before.failure != after.failure,
    listener: (context, state) {
      final text = state.failure ?? state.message;
      if (text != null && text.isNotEmpty) {
        showHarborToast(context, text, isError: state.failure != null);
      }
    },
    builder: (context, state) {
      final prefs = state.snapshot.preferences;
      return HarborStickyScrollView(
        title: 'Settings',
        subtitle: 'Appearance, reminders, and data',
        children: [
          SectionLabel('Appearance'),
          GlassPanel(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.dark_mode_outlined),
                  title: const Text('Appearance'),
                  subtitle: Text(
                    prefs.themeMode == ThemePreference.system
                        ? 'Matches your device'
                        : prefs.themeMode == ThemePreference.dark
                        ? 'Dark'
                        : 'Light',
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SegmentedButton<ThemePreference>(
                    segments: const [
                      ButtonSegment(
                        value: ThemePreference.light,
                        label: Text('Light'),
                        icon: Icon(Icons.light_mode_outlined, size: 18),
                      ),
                      ButtonSegment(
                        value: ThemePreference.dark,
                        label: Text('Dark'),
                        icon: Icon(Icons.dark_mode_outlined, size: 18),
                      ),
                      ButtonSegment(
                        value: ThemePreference.system,
                        label: Text('Auto'),
                        icon: Icon(Icons.brightness_auto_outlined, size: 18),
                      ),
                    ],
                    selected: {prefs.themeMode},
                    onSelectionChanged: (selected) {
                      final value = selected.first;
                      context.read<LedgerCubit>().updatePreferences(
                        prefs.copyWith(themeMode: value),
                      );
                    },
                  ),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  secondary: const Icon(Icons.visibility_off_outlined),
                  title: const Text('Hide reminder details'),
                  subtitle: const Text('Keep bill names off the lock screen'),
                  value: prefs.hideReminderDetails,
                  onChanged: (value) =>
                      context.read<LedgerCubit>().updatePreferences(
                        prefs.copyWith(hideReminderDetails: value),
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SectionLabel('Reminders'),
          GlassPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bill reminders',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Drop27Payment can remind you before bills are due. Reminders stay on this device.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: .65),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: state.isSaving
                      ? null
                      : () => context
                            .read<LedgerCubit>()
                            .requestReminderPermission(),
                  icon: const Icon(Icons.notifications_active_outlined),
                  label: const Text('Turn on reminders'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SectionLabel('Plan settings'),
          GlassPanel(
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Starting money'),
                  subtitle: Text(
                    state.snapshot.funds == null
                        ? 'No starting money entered'
                        : '${formatMoney(state.snapshot.funds!.amount, prefs.currencyCode)} · ${formatDate(state.snapshot.funds!.asOf, year: true)}',
                  ),
                  trailing: const Icon(Icons.edit_outlined),
                  onTap: () => _editFunds(context, state.snapshot.funds),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: prefs.currencyCode,
                  decoration: const InputDecoration(labelText: 'Currency'),
                  items: const ['PHP', 'USD', 'EUR', 'AUD', 'CAD']
                      .map(
                        (value) =>
                            DropdownMenuItem(value: value, child: Text(value)),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null)
                      context.read<LedgerCubit>().updatePreferences(
                        prefs.copyWith(currencyCode: value),
                      );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SectionLabel('Your information'),
          GlassPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your information stays on this device',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Your bills, payments, and expected income are saved on this device. Drop27Payment never connects to your bank.',
                  style: TextStyle(fontSize: 12, height: 1.45),
                ),
                const SizedBox(height: 8),
                const Text(
                  AppReleaseLinks.disclaimer,
                  style: TextStyle(fontSize: 12, height: 1.45),
                ),
                const SizedBox(height: 13),
                OutlinedButton.icon(
                  onPressed: () => _exportFile(context, state.snapshot),
                  icon: const Icon(Icons.ios_share_rounded),
                  label: const Text('Save a backup file'),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () => _export(context, state.snapshot),
                  icon: const Icon(Icons.copy_all_outlined),
                  label: const Text('Copy a backup'),
                ),
                const SizedBox(height: 3),
                const Text(
                  'Save a file, or copy the text into a note.',
                  style: TextStyle(fontSize: 12, height: 1.4),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () => _deleteAll(context),
                  icon: const Icon(Icons.delete_forever_outlined),
                  label: const Text('Clear all app data'),
                  style: TextButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SectionLabel('Help & legal'),
          GlassPanel(
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: const Text('Privacy Policy'),
                  subtitle: const Text('What stays on this device'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/privacy'),
                ),
                const Divider(height: 1),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.support_agent_outlined),
                  title: const Text('Contact support'),
                  subtitle: const Text('Ask a question or report a problem'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/support'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SectionLabel('Tutorial & Tour'),
          GlassPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.school_outlined),
                  title: const Text('App tutorial'),
                  subtitle: const Text(
                    'See how to enter money, add bills, and add income',
                  ),
                  onTap: () => context.push('/onboarding'),
                ),
              ],
            ),
          ),
          if (state.failure != null) ...[
            const SizedBox(height: 12),
            Text(
              state.failure!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: 16),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Drop27Payment · Your bills stay on this device',
                  style: context.harborMutedText(alpha: 0.54, fontSize: 12),
                ),
                const SizedBox(height: 4),
                FutureBuilder<PackageInfo>(
                  future: _packageInfoFuture,
                  builder: (context, snapshot) {
                    final info = snapshot.data;
                    if (info == null) {
                      return const SizedBox.shrink();
                    }
                    final versionText = SettingsPage.formatVersion(info);
                    if (versionText.isEmpty) {
                      return const SizedBox.shrink();
                    }
                    return Text(
                      versionText,
                      style: context.harborMutedText(alpha: 0.54, fontSize: 12),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      );
    },
  );

  Future<void> _editFunds(BuildContext context, FundsSnapshot? current) async {
    final amount = await showMoneyAmountDialog(
      context,
      title: 'Starting money',
      initialAmount: current?.amount.toString() ?? '',
      currencyCode: context
          .read<LedgerCubit>()
          .state
          .snapshot
          .preferences
          .currencyCode,
    );
    if (amount != null && context.mounted) {
      await context.read<LedgerCubit>().saveFunds(
        FundsSnapshot(amount: amount, asOf: dateOnly(DateTime.now())),
      );
    }
  }

  String _backupJson(LedgerSnapshot snapshot) {
    final data = {
      'exportedAt': DateTime.now().toIso8601String(),
      'currency': snapshot.preferences.currencyCode,
      'funds': snapshot.funds == null
          ? null
          : {
              'amount': snapshot.funds!.amount,
              'asOf': snapshot.funds!.asOf.toIso8601String(),
            },
      'bills': snapshot.bills
          .map(
            (bill) => {
              'id': bill.id,
              'name': bill.name,
              'amount': bill.amount,
              'dueDate': bill.dueDate.toIso8601String(),
              'frequency': bill.frequency.name,
              'category': bill.category,
              'estimate': bill.isEstimate,
              'reminderDays': bill.reminderDays,
            },
          )
          .toList(),
      'income': snapshot.incomes
          .map(
            (income) => {
              'id': income.id,
              'source': income.source,
              'amount': income.amount,
              'expectedDate': income.expectedDate.toIso8601String(),
              'status': income.status.name,
              'receivedDate': income.receivedDate?.toIso8601String(),
            },
          )
          .toList(),
      'payments': snapshot.payments
          .map(
            (payment) => {
              'id': payment.id,
              'billId': payment.billId,
              'amount': payment.amount,
              'date': payment.date.toIso8601String(),
              'note': payment.note,
            },
          )
          .toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(data);
  }

  Future<void> _exportFile(
    BuildContext context,
    LedgerSnapshot snapshot,
  ) async {
    final stamp = DateTime.now().toIso8601String().replaceAll(':', '-');
    final file = File('${Directory.systemTemp.path}/drop27payment-$stamp.json');
    await file.writeAsString(_backupJson(snapshot));
    if (!context.mounted) return;
    await SharePlus.instance.share(
      ShareParams(files: [XFile(file.path)], subject: 'Drop27Payment backup'),
    );
  }

  Future<void> _export(BuildContext context, LedgerSnapshot snapshot) async {
    await Clipboard.setData(ClipboardData(text: _backupJson(snapshot)));
    if (context.mounted)
      showHarborToast(
        context,
        'Backup copied. Paste it into a note to save it.',
      );
  }

  Future<void> _deleteAll(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear all Drop27Payment data?'),
        content: const Text(
          'This removes your bills, payments, expected income, and settings from this device. You can’t undo this.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep my data'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Clear data'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted)
      await context.read<LedgerCubit>().clearLocalData();
  }
}
