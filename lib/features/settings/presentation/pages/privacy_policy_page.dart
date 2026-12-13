import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/release/app_release_links.dart';
import '../../../../core/release/open_release_link.dart';
import '../../../../shared/widgets/glass_panel.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  static const sections = <(String, String)>[
    (
      'Who this policy covers',
      'This policy is for Drop27Payment, a local bill and income planner. It explains what the app stores, what leaves the device, and how you can delete your information.',
    ),
    (
      'What the app stores',
      'Drop27Payment stores the bills, payments, expected income, starting money, reminders, and settings you enter. That information stays on this device in the app’s local storage.',
    ),
    (
      'What we collect',
      'The developer does not collect, sell, or receive your bills, payments, income, or settings. The app has no account, no analytics, no ads, and no bank connection.',
    ),
    (
      'Notifications',
      'If you turn on reminders, Drop27Payment schedules local notifications on this device. Reminder text can hide bill names. Notification permission is optional.',
    ),
    (
      'Backups and sharing',
      'If you save or copy a backup, you choose where that file or text goes. iPhone or iCloud device backups may also include app data, depending on your device settings. The developer does not receive those backups.',
    ),
    (
      'How to delete your data',
      'Open Settings and choose Clear all app data. That removes the bills, payments, expected income, and settings stored by Drop27Payment on this device. Uninstalling the app also removes local app data, unless a device backup still holds a copy.',
    ),
    (
      'Children',
      'Drop27Payment is a general personal planner. It does not create accounts or knowingly collect personal information from children.',
    ),
    (
      'Contact',
      'For privacy questions, use Contact support in Settings or the public support page.',
    ),
    (
      'Changes',
      'If this policy changes, the in-app Privacy Policy and the public policy page will be updated together.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        leading: IconButton(
          onPressed: context.pop,
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Back',
        ),
        title: const Text('Privacy Policy'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Text(
            'Effective 13 December 2026',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          const Text(
            'Drop27Payment keeps your planner on this device. Read this page to see what is stored, what is never sent to the developer, and how to delete it.',
            style: TextStyle(height: 1.45),
          ),
          const SizedBox(height: 16),
          for (final section in sections) ...[
            GlassPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    section.$1,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(section.$2, style: const TextStyle(height: 1.45)),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          OutlinedButton.icon(
            onPressed: () =>
                openReleaseLink(context, AppReleaseLinks.privacyPolicyUrl),
            icon: const Icon(Icons.open_in_new_rounded),
            label: const Text('Open public policy page'),
          ),
        ],
      ),
    );
  }
}
