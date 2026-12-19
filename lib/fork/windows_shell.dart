// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

// The Windows app's window (3.7.0.74 Windows 1): a phone-shaped 20:9
// window that can't stretch sideways, with no Windows title bar. A slim
// strip in the app's colours holds – and × and moves the window.

import 'dart:io';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:screen_retriever/screen_retriever.dart';
import 'package:window_manager/window_manager.dart';

class WinShell {
  WinShell._();

  /// Tests switch the Windows behaviour on.
  static bool? debugOverride;

  static bool get isWindows => debugOverride ?? Platform.isWindows;

  /// Width : height, the most common Android shape (20:9)
  static const double aspect = 9 / 20;
  static const Size start = Size(412, 916);
  static const double minWidth = 360;
  static const double maxWidth = 480;

  /// Height of the strip that replaces the Windows title bar
  static const double stripHeight = 30;

  /// Version label for About, passed in by the Windows build.
  static const String versionLabel = String.fromEnvironment('DY_VERSION_LABEL');

  static Future<void> init() async {
    if (!Platform.isWindows) return;
    await windowManager.ensureInitialized();

    var size = start;
    try {
      final display = await screenRetriever.getPrimaryDisplay();
      final visible = display.visibleSize ?? display.size;
      // Fit above the taskbar, keeping the shape
      final fitHeight = visible.height * 0.9;
      if (size.height > fitHeight) {
        size = Size(fitHeight * aspect, fitHeight);
      }
    } catch (_) {}

    final minimum = Size(math.min(minWidth, size.width),
        math.min(minWidth / aspect, size.height));
    const maximum = Size(maxWidth, maxWidth / aspect);

    final options = WindowOptions(
      size: size,
      minimumSize: minimum,
      maximumSize: maximum,
      center: true,
      title: 'Daily You Dev',
      titleBarStyle: TitleBarStyle.hidden,
    );
    await windowManager.waitUntilReadyToShow(options, () async {
      await windowManager.setAspectRatio(aspect);
      await windowManager.setMaximizable(false);
      await windowManager.show();
      await windowManager.focus();
    });
  }
}

/// Puts the slim window strip above every page (Windows only).
class WindowsFrame extends StatelessWidget {
  const WindowsFrame({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!WinShell.isWindows) return child;
    final theme = Theme.of(context);
    return ColoredBox(
      color: theme.scaffoldBackgroundColor,
      child: Column(
        children: [
          SizedBox(
            height: WinShell.stripHeight,
            child: Row(
              children: [
                const Expanded(
                  child: DragToMoveArea(child: SizedBox.expand()),
                ),
                _CaptionButton(
                  tooltip: 'Minimise',
                  icon: Icons.remove_rounded,
                  onPressed: () => windowManager.minimize(),
                ),
                _CaptionButton(
                  tooltip: 'Close',
                  icon: Icons.close_rounded,
                  isClose: true,
                  onPressed: () => windowManager.close(),
                ),
              ],
            ),
          ),
          Expanded(
            child: MediaQuery.removePadding(
                context: context, removeTop: true, child: child),
          ),
        ],
      ),
    );
  }
}

class _CaptionButton extends StatefulWidget {
  const _CaptionButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.isClose = false,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;
  final bool isClose;

  @override
  State<_CaptionButton> createState() => _CaptionButtonState();
}

class _CaptionButtonState extends State<_CaptionButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final background = !_hover
        ? Colors.transparent
        : widget.isClose
            ? const Color(0xFFC42B1C)
            : cs.surfaceContainerHighest;
    final foreground =
        _hover && widget.isClose ? Colors.white : cs.onSurfaceVariant;
    return Semantics(
      button: true,
      label: widget.tooltip,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: GestureDetector(
          onTap: widget.onPressed,
          child: Container(
            width: 40,
            height: WinShell.stripHeight,
            color: background,
            alignment: Alignment.center,
            child: Icon(widget.icon, size: 16, color: foreground),
          ),
        ),
      ),
    );
  }
}

/// Lets a Home greeting double as a handle for moving the window.
class WindowDragArea extends StatelessWidget {
  const WindowDragArea({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      WinShell.isWindows ? DragToMoveArea(child: child) : child;
}
