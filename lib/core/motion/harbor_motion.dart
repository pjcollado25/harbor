import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

/// Quiet motion for Drop27Payment. Short, physical, and skippable.
class HarborMotion {
  HarborMotion._();

  static const tab = Duration(milliseconds: 160);
  static const page = Duration(milliseconds: 280);
  static const sheet = Duration(milliseconds: 320);
  static const sheetReverse = Duration(milliseconds: 240);
  static const content = Duration(milliseconds: 220);
  static const save = Duration(milliseconds: 180);
  static const curve = Curves.easeOutCubic;
  static const reverseCurve = Curves.easeInCubic;

  static bool reduce(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

  static Duration of(BuildContext context, Duration duration) =>
      reduce(context) ? Duration.zero : duration;

  static AnimationStyle sheetStyle(BuildContext context) => AnimationStyle(
    duration: of(context, sheet),
    reverseDuration: of(context, sheetReverse),
    curve: curve,
    reverseCurve: reverseCurve,
  );
}

/// Push pages. iOS keeps the native slide and swipe-back.
Page<void> harborPage({
  required BuildContext context,
  required LocalKey key,
  required Widget child,
}) {
  if (HarborMotion.reduce(context)) {
    return NoTransitionPage<void>(key: key, child: child);
  }
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
    return CupertinoPage<void>(key: key, child: child);
  }
  return CustomTransitionPage<void>(
    key: key,
    child: child,
    transitionDuration: HarborMotion.page,
    reverseTransitionDuration: HarborMotion.page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: HarborMotion.curve,
        reverseCurve: HarborMotion.reverseCurve,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.035, 0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}
