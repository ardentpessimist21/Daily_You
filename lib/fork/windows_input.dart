// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

// Mouse and keyboard for the Windows app (3.7.0.74 Windows 1). Nothing
// here changes the phone app: every piece checks [WinShell.isWindows].

import 'dart:async';

import 'package:daily_you/fork/editor_buttons.dart';
import 'package:daily_you/fork/windows_shell.dart';
import 'package:daily_you/widgets/settings_group.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// What the app-wide shortcuts reach into. Home, Gallery and the tabs fill
/// these in while they're showing.
class WinHooks {
  WinHooks._();

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  /// Switch to a bottom tab (0 Home, 1 Gallery, 2 Statistics)
  static void Function(int index)? showTab;
  static VoidCallback? openSettings;
  static Future<void> Function()? newEntryToday;
  static VoidCallback? focusGallerySearch;

  /// Back on the main screen: clears a Gallery selection or goes to Home,
  /// never closes the app.
  static VoidCallback? rootBack;

  /// Pages in select mode (Gallery, Timeline, Tags): each clears its
  /// selection and says true, if it's the page showing and has one.
  static final List<bool Function()> selectionClearers = [];

  /// Esc first clears a selection on the page showing (Windows 2)
  static bool clearSelection() {
    for (final clear in selectionClearers.reversed.toList()) {
      if (clear()) return true;
    }
    return false;
  }
}

/// App-wide shortcuts. Editor shortcuts live in [WinEditorKeys].
class WinAppKeys extends StatelessWidget {
  const WinAppKeys({super.key, required this.child});
  final Widget child;

  static NavigatorState? get _navigator => WinHooks.navigatorKey.currentState;

  /// On the main screen, with no page on top
  static bool get _atRoot => !(_navigator?.canPop() ?? true);

  static void back() {
    final navigator = _navigator;
    if (navigator == null) return;
    if (navigator.canPop()) {
      unawaited(navigator.maybePop());
    } else {
      WinHooks.rootBack?.call();
    }
  }

  static void _atRootDo(VoidCallback? action) {
    if (_atRoot) action?.call();
  }

  @override
  Widget build(BuildContext context) {
    if (!WinShell.isWindows) return child;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () {
          if (!WinHooks.clearSelection()) back();
        },
        const SingleActivator(LogicalKeyboardKey.arrowLeft, alt: true): back,
        const SingleActivator(LogicalKeyboardKey.digit1, control: true): () =>
            _atRootDo(() => WinHooks.showTab?.call(0)),
        const SingleActivator(LogicalKeyboardKey.digit2, control: true): () =>
            _atRootDo(() => WinHooks.showTab?.call(1)),
        const SingleActivator(LogicalKeyboardKey.digit3, control: true): () =>
            _atRootDo(WinHooks.openSettings),
        const SingleActivator(LogicalKeyboardKey.keyN, control: true): () =>
            _atRootDo(() => WinHooks.newEntryToday?.call()),
        const SingleActivator(LogicalKeyboardKey.keyF, control: true): () =>
            _atRootDo(() {
              WinHooks.showTab?.call(1);
              WidgetsBinding.instance.addPostFrameCallback(
                  (_) => WinHooks.focusGallerySearch?.call());
            }),
      },
      child: Focus(
        // Keys still arrive when nothing else has focus
        autofocus: true,
        child: child,
      ),
    );
  }
}

/// On Windows, an error shows as text instead of a blank page, so a
/// screenshot says what went wrong.
void installWindowsErrorView() {
  if (!WinShell.isWindows) return;
  ErrorWidget.builder = (details) => Material(
        color: const Color(0xFF2B0F12),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Text(
            'Something went wrong here (please screenshot this):\n\n'
            '${details.exceptionAsString()}\n\n'
            '${details.stack.toString().split('\n').take(8).join('\n')}',
            style: const TextStyle(color: Color(0xFFFFDAD6), fontSize: 11),
          ),
        ),
      );
}

/// The editor's shortcuts: formatting runs the same actions as the
/// toolbar buttons, so they light up the same way. Ctrl+S and Esc save and
/// close, like ✓.
class WinEditorKeys extends StatelessWidget {
  const WinEditorKeys({
    super.key,
    required this.controller,
    required this.onClose,
    required this.child,
    this.entryDate,
    this.onTags,
    this.onLocations,
  });

  final TextEditingController controller;
  final VoidCallback onClose;

  /// Ctrl+T and Ctrl+M (Windows 2): the toolbar's Tags and Locations.
  final VoidCallback? onTags;
  final VoidCallback? onLocations;
  final DateTime Function()? entryDate;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!WinShell.isWindows) return child;
    void run(EditorAction action) =>
        unawaited(EditorButtons.run(action, context, controller,
            entryDate: entryDate?.call()));
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyB, control: true): () =>
            run(EditorAction.bold),
        const SingleActivator(LogicalKeyboardKey.keyI, control: true): () =>
            run(EditorAction.italic),
        const SingleActivator(LogicalKeyboardKey.keyK, control: true): () =>
            run(EditorAction.addLink),
        const SingleActivator(LogicalKeyboardKey.keyH,
            control: true, shift: true): () => run(EditorAction.highlight),
        const SingleActivator(LogicalKeyboardKey.keyQ, control: true): () =>
            run(EditorAction.time),
        if (onTags != null)
          const SingleActivator(LogicalKeyboardKey.keyT, control: true):
              onTags!,
        if (onLocations != null)
          const SingleActivator(LogicalKeyboardKey.keyM, control: true):
              onLocations!,
        const SingleActivator(LogicalKeyboardKey.keyS, control: true): onClose,
        const SingleActivator(LogicalKeyboardKey.escape): onClose,
      },
      child: child,
    );
  }
}

/// ← and → page through a swipeable page view, and hovering near its
/// edges shows ‹ › buttons that do the same.
class WinPageKeys extends StatefulWidget {
  const WinPageKeys({
    super.key,
    required this.controller,
    required this.child,
    this.reverse = false,
    this.wheel = false,
  });

  final PageController controller;
  final Widget child;

  /// The mouse wheel pages too (the Jump to month picker's years)
  final bool wheel;

  /// For a page view built with `reverse: true`
  final bool reverse;

  @override
  State<WinPageKeys> createState() => _WinPageKeysState();
}

class _WinPageKeysState extends State<WinPageKeys> {
  bool _hoverLeft = false;
  bool _hoverRight = false;
  DateTime _lastWheel = DateTime(0);

  void _onWheel(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    final delta =
        event.scrollDelta.dy != 0 ? event.scrollDelta.dy : event.scrollDelta.dx;
    if (delta == 0) return;
    GestureBinding.instance.pointerSignalResolver.register(event, (_) {
      // One page per wheel flick
      final now = DateTime.now();
      if (now.difference(_lastWheel) < const Duration(milliseconds: 300)) {
        return;
      }
      _lastWheel = now;
      _go(left: delta < 0);
    });
  }

  void _go({required bool left}) {
    final controller = widget.controller;
    if (!controller.hasClients) return;
    // Going left shows the page on the left: an earlier page, unless the
    // page view runs in reverse
    final forward = left == widget.reverse;
    const duration = Duration(milliseconds: 250);
    if (forward) {
      unawaited(controller.nextPage(duration: duration, curve: Curves.easeOut));
    } else {
      unawaited(
          controller.previousPage(duration: duration, curve: Curves.easeOut));
    }
  }

  Widget _edge({required bool left}) {
    final visible = left ? _hoverLeft : _hoverRight;
    final cs = Theme.of(context).colorScheme;
    return MouseRegion(
      onEnter: (_) =>
          setState(() => left ? _hoverLeft = true : _hoverRight = true),
      onExit: (_) =>
          setState(() => left ? _hoverLeft = false : _hoverRight = false),
      opaque: false,
      child: SizedBox(
        width: 56,
        child: Center(
          child: AnimatedOpacity(
            opacity: visible ? 1 : 0,
            duration: const Duration(milliseconds: 150),
            child: IgnorePointer(
              ignoring: !visible,
              child: IconButton(
                tooltip: left ? 'Previous' : 'Next',
                style: IconButton.styleFrom(
                  backgroundColor:
                      cs.surfaceContainerHighest.withValues(alpha: 0.9),
                ),
                icon: Icon(left
                    ? Icons.chevron_left_rounded
                    : Icons.chevron_right_rounded),
                onPressed: () => _go(left: left),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!WinShell.isWindows) return widget.child;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
            _go(left: true),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
            _go(left: false),
      },
      child: Focus(
        autofocus: true,
        child: Stack(
          children: [
            if (widget.wheel)
              Listener(onPointerSignal: _onWheel, child: widget.child)
            else
              widget.child,
            Positioned(left: 0, top: 0, bottom: 0, child: _edge(left: true)),
            Positioned(right: 0, top: 0, bottom: 0, child: _edge(left: false)),
          ],
        ),
      ),
    );
  }
}

/// A soft highlight while the mouse is over a calendar day (Windows).
class WinHover extends StatefulWidget {
  const WinHover({super.key, required this.child});
  final Widget child;

  @override
  State<WinHover> createState() => _WinHoverState();
}

class _WinHoverState extends State<WinHover> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    if (!WinShell.isWindows) return widget.child;
    final cs = Theme.of(context).colorScheme;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: Stack(
        children: [
          widget.child,
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                margin: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: _hover
                      ? cs.onSurface.withValues(alpha: 0.10)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                      color: _hover
                          ? cs.primary.withValues(alpha: 0.55)
                          : Colors.transparent,
                      width: 1.5),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// On Windows, "long-press" in a tip becomes "right-click".
String winMouseText(String text) {
  if (!WinShell.isWindows) return text;
  return text
      .replaceAll('Long-press', 'Right-click')
      .replaceAll('long-press', 'right-click')
      .replaceAll('Long press', 'Right-click')
      .replaceAll('long press', 'right-click');
}

/// A sideways row (filter pills, chips, toolbar) that a mouse can drag,
/// and that the mouse wheel scrolls (Shift + wheel works too). The main
/// screens keep touch-only dragging, so dragging across text still
/// selects it.
class WinSideways extends StatelessWidget {
  const WinSideways({super.key, required this.child});
  final Widget child;

  /// The row's own scroll view, found below this widget
  static ScrollableState? _rowScrollable(BuildContext context) {
    ScrollableState? found;
    void visit(Element element) {
      if (found != null) return;
      if (element is StatefulElement && element.state is ScrollableState) {
        final state = element.state as ScrollableState;
        if (state.position.axis == Axis.horizontal) {
          found = state;
          return;
        }
      }
      element.visitChildren(visit);
    }

    context.visitChildElements(visit);
    return found;
  }

  @override
  Widget build(BuildContext context) {
    if (!WinShell.isWindows) return child;
    return Builder(
      builder: (rowContext) => Listener(
        onPointerSignal: (event) {
          if (event is! PointerScrollEvent) return;
          final delta = event.scrollDelta;
          if (delta.dy == 0 || delta.dx != 0) return;
          final position = _rowScrollable(rowContext)?.position;
          if (position == null || position.maxScrollExtent <= 0) return;
          GestureBinding.instance.pointerSignalResolver
              .register(event, (_) => position.pointerScroll(delta.dy));
        },
        child: ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(dragDevices: {
            PointerDeviceKind.touch,
            PointerDeviceKind.mouse,
            PointerDeviceKind.trackpad,
            PointerDeviceKind.stylus,
          }),
          child: child,
        ),
      ),
    );
  }
}

/// Settings › Keyboard shortcuts (Windows only): just the list, laid out
/// like the other Settings pages.
class KeyboardShortcutsPage extends StatelessWidget {
  const KeyboardShortcutsPage({super.key});

  static const List<(String, List<(IconData, String, String)>)> groups = [
    (
      'Writing',
      [
        (Icons.format_bold_rounded, 'Bold', 'Ctrl + B'),
        (Icons.format_italic_rounded, 'Italic', 'Ctrl + I'),
        (Icons.link_rounded, 'Link', 'Ctrl + K'),
        (Icons.border_color_outlined, 'Highlight', 'Ctrl + Shift + H'),
        (Icons.schedule_rounded, 'Insert a time stamp', 'Ctrl + Q'),
        (Icons.local_offer_outlined, 'Tags', 'Ctrl + T'),
        (Icons.place_outlined, 'Locations', 'Ctrl + M'),
        (Icons.undo_rounded, 'Undo / redo', 'Ctrl + Z / Ctrl + Y'),
        (Icons.check_rounded, 'Save and close the editor', 'Ctrl + S or Esc'),
        (
          Icons.mouse_outlined,
          'A toolbar button\'s hold action',
          'Right-click the button'
        ),
      ]
    ),
    (
      'Getting around',
      [
        (Icons.add_rounded, 'New entry for today', 'Ctrl + N'),
        (Icons.search_rounded, 'Search in Gallery', 'Ctrl + F'),
        (Icons.home_outlined, 'Home / Gallery', 'Ctrl + 1 / Ctrl + 2'),
        (Icons.settings_outlined, 'Settings', 'Ctrl + 3'),
        (Icons.swap_horiz_rounded, 'Previous / next entry or day', '← / →'),
        (Icons.arrow_back_rounded, 'Go back', 'Esc or Alt + ←'),
        (Icons.lock_open_rounded, 'Unlock with your password', 'Enter'),
      ]
    ),
    (
      'Mouse',
      [
        (
          Icons.check_circle_outline_rounded,
          'Select an entry',
          'Right-click it'
        ),
        (
          Icons.add_circle_outline_rounded,
          'Add to the selection',
          'Ctrl + click'
        ),
        (
          Icons.calendar_month_outlined,
          'A calendar day\'s menu',
          'Right-click the day'
        ),
        (
          Icons.date_range_outlined,
          'Pick days or a range (filter)',
          'Right-click a month or year'
        ),
        (
          Icons.swipe_outlined,
          'Scroll a row of chips or pills',
          'Mouse wheel or drag'
        ),
      ]
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Keyboard shortcuts'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.only(top: 8, bottom: 8),
        children: [
          for (final (title, rows) in groups)
            SettingsGroup(title: title, children: [
              for (final (icon, does, keys) in rows)
                Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  child: Row(
                    children: [
                      Icon(icon, color: cs.onSurfaceVariant),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(does,
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.w500)),
                            Text(keys, style: const TextStyle(fontSize: 14)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ]),
        ],
      ),
    );
  }
}
