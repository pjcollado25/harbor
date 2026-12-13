import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:harbor/core/release/app_release_links.dart';
import 'package:harbor/core/theme/app_theme.dart';
import 'package:harbor/features/settings/presentation/pages/privacy_policy_page.dart';
import 'package:harbor/features/settings/presentation/pages/support_page.dart';

Widget _legalApp(Widget page) {
  final router = GoRouter(
    routes: [GoRoute(path: '/', builder: (context, state) => page)],
  );
  return MaterialApp.router(theme: AppTheme.dark(), routerConfig: router);
}

void main() {
  testWidgets('privacy policy explains local storage and deletion', (
    tester,
  ) async {
    await tester.pumpWidget(_legalApp(const PrivacyPolicyPage()));
    await tester.pumpAndSettle();

    expect(find.text('Privacy Policy'), findsOneWidget);
    expect(find.text('What we collect'), findsOneWidget);
    expect(
      find.textContaining('does not collect, sell, or receive'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(find.text('How to delete your data'), 200);
    expect(find.text('How to delete your data'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Open public policy page'), 200);
    expect(find.text('Open public policy page'), findsOneWidget);
  });

  testWidgets('support page shows the public support URL', (tester) async {
    await tester.pumpWidget(_legalApp(const SupportPage()));
    await tester.pumpAndSettle();

    expect(find.text('Contact support'), findsOneWidget);
    expect(find.text('How to get help'), findsOneWidget);
    expect(find.text(AppReleaseLinks.supportUrl), findsOneWidget);
    expect(find.text(AppReleaseLinks.disclaimer), findsOneWidget);
  });
}
