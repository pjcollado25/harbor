import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/release/app_release_links.dart';
import '../../../../core/release/open_release_link.dart';
import '../../../../shared/widgets/glass_panel.dart';
import '../../../../shared/widgets/harbor_toast.dart';

class SupportPage extends StatelessWidget {
  const SupportPage({super.key});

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
        title: const Text('Contact support'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          GlassPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'How to get help',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Drop27Payment stores your planner on this device. Support can help with app questions, but cannot recover data that was cleared or never backed up.',
                  style: TextStyle(height: 1.45),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Use the public support page to ask a question or report a problem. Include the app version from Settings and a short description of what happened. That page lists the GitHub issues contact for this app.',
                  style: TextStyle(height: 1.45),
                ),
                const SizedBox(height: 16),
                SelectableText(AppReleaseLinks.supportUrl),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () =>
                      openReleaseLink(context, AppReleaseLinks.supportUrl),
                  icon: const Icon(Icons.open_in_new_rounded),
                  label: const Text('Open support page'),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(
                      const ClipboardData(text: AppReleaseLinks.supportUrl),
                    );
                    if (context.mounted) {
                      showHarborToast(context, 'Support link copied.');
                    }
                  },
                  icon: const Icon(Icons.copy_outlined),
                  label: const Text('Copy support link'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            AppReleaseLinks.disclaimer,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(height: 1.45),
          ),
        ],
      ),
    );
  }
}
