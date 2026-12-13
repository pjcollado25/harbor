import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'glass_chrome.dart';

class HarborNavDestination {
  const HarborNavDestination({
    required this.label,
    required this.icon,
    required this.symbol,
  });

  final String label;
  final IconData icon;

  /// SF Symbol name used by the native iOS tab bar.
  final String symbol;
}

/// Floating frost bottom nav.
///
/// iOS: system [UITabBar] via platform view (native material).
/// Android / other: Flutter glass fallback only.
class HarborFrostBottomNav extends StatelessWidget {
  const HarborFrostBottomNav({
    super.key,
    required this.destinations,
    required this.currentIndex,
    required this.onDestinationSelected,
  });

  final List<HarborNavDestination> destinations;
  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;

  /// iOS → native `UITabBar`. Android (and others) → Flutter glass.
  static bool get usesNativeIos => !kIsWeb && Platform.isIOS;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    if (usesNativeIos) {
      // Full-bleed bottom inset so stock UITabBar can draw system Liquid Glass
      // (Apple Music style). Do not wrap in SafeArea or a Flutter pill.
      final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
      return SizedBox(
        height: bottomInset + 49,
        width: double.infinity,
        child: _NativeIosFrostTabBar(
          destinations: destinations,
          currentIndex: currentIndex,
          isDark: dark,
          accent: Theme.of(context).colorScheme.primary,
          onDestinationSelected: onDestinationSelected,
        ),
      );
    }

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
        child: _FlutterFrostTabBar(
          destinations: destinations,
          currentIndex: currentIndex,
          dark: dark,
          onDestinationSelected: onDestinationSelected,
        ),
      ),
    );
  }
}

class _NativeIosFrostTabBar extends StatefulWidget {
  const _NativeIosFrostTabBar({
    required this.destinations,
    required this.currentIndex,
    required this.isDark,
    required this.accent,
    required this.onDestinationSelected,
  });

  final List<HarborNavDestination> destinations;
  final int currentIndex;
  final bool isDark;
  final Color accent;
  final ValueChanged<int> onDestinationSelected;

  @override
  State<_NativeIosFrostTabBar> createState() => _NativeIosFrostTabBarState();
}

class _NativeIosFrostTabBarState extends State<_NativeIosFrostTabBar> {
  MethodChannel? _channel;

  int get _accentArgb {
    final c = widget.accent;
    return ((c.a * 255).round() << 24) |
        ((c.r * 255).round() << 16) |
        ((c.g * 255).round() << 8) |
        (c.b * 255).round();
  }

  @override
  void didUpdateWidget(covariant _NativeIosFrostTabBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final channel = _channel;
    if (channel == null) return;
    if (oldWidget.currentIndex != widget.currentIndex) {
      channel.invokeMethod<void>('setSelectedIndex', widget.currentIndex);
    }
    if (oldWidget.isDark != widget.isDark ||
        oldWidget.accent != widget.accent) {
      channel.invokeMethod<void>('setAppearance', {
        'isDark': widget.isDark,
        'accent': _accentArgb,
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Avoid importing Platform only for asserts; creation is iOS-gated above.
    assert(!kIsWeb && Platform.isIOS);
    return UiKitView(
      viewType: 'harbor/native_frost_tab_bar',
      creationParams: <String, Object>{
        'selectedIndex': widget.currentIndex,
        'isDark': widget.isDark,
        'accent': _accentArgb,
        'labels': widget.destinations.map((d) => d.label).toList(),
        'symbols': widget.destinations.map((d) => d.symbol).toList(),
      },
      creationParamsCodec: const StandardMessageCodec(),
      onPlatformViewCreated: (id) {
        final channel = MethodChannel('harbor/native_frost_tab_bar/$id');
        _channel = channel;
        channel.setMethodCallHandler((call) async {
          if (call.method == 'onSelected' && call.arguments is int) {
            widget.onDestinationSelected(call.arguments as int);
          }
        });
      },
    );
  }
}

class _FlutterFrostTabBar extends StatelessWidget {
  const _FlutterFrostTabBar({
    required this.destinations,
    required this.currentIndex,
    required this.dark,
    required this.onDestinationSelected,
  });

  final List<HarborNavDestination> destinations;
  final int currentIndex;
  final bool dark;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? .28 : .10),
            blurRadius: 28,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: RepaintBoundary(
        child: HarborGlassChrome(
          edge: HarborGlassChromeEdge.rounded,
          borderRadius: BorderRadius.circular(32),
          blurSigma: 48,
          tint: dark
              ? const Color(0xFF102433).withValues(alpha: 0.72)
              : Colors.white.withValues(alpha: 0.72),
          borderColor: dark
              ? Colors.white.withValues(alpha: 0.12)
              : const Color(0xFFD5DEE6),
          child: SizedBox(
            height: 56,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final tabWidth = constraints.maxWidth / destinations.length;
                return Stack(
                  children: [
                    AnimatedPositioned(
                      duration: const Duration(milliseconds: 420),
                      curve: Curves.easeOutCubic,
                      top: 6,
                      bottom: 6,
                      left: currentIndex * tabWidth + 4,
                      width: tabWidth - 8,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary
                              .withValues(alpha: dark ? .28 : .16),
                          borderRadius: BorderRadius.circular(22),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        for (
                          var index = 0;
                          index < destinations.length;
                          index++
                        )
                          Expanded(
                            child: Tooltip(
                              message: destinations[index].label,
                              excludeFromSemantics: true,
                              child: Semantics(
                                label: destinations[index].label,
                                button: true,
                                selected: currentIndex == index,
                                child: InkWell(
                                  onTap: () => onDestinationSelected(index),
                                  borderRadius: BorderRadius.circular(22),
                                  child: Center(
                                    child: Icon(
                                      destinations[index].icon,
                                      size: 24,
                                      color: currentIndex == index
                                          ? Theme.of(
                                              context,
                                            ).colorScheme.primary
                                          : Theme.of(context)
                                                .colorScheme
                                                .onSurface
                                                .withValues(alpha: .66),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
