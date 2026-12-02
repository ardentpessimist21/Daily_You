// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

// 3.7.0.74 (Windows 1): mouse and keyboard for the Windows app.

import 'package:daily_you/fork/windows_input.dart';
import 'package:daily_you/fork/windows_shell.dart';
import 'package:daily_you/widgets/editor_action_bar/action_bar_pill.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() => WinShell.debugOverride = null);

  test('tips say right-click on Windows only', () {
    const tip = 'Tip: long-press a month to pick days';
    WinShell.debugOverride = false;
    expect(winMouseText(tip), tip);
    WinShell.debugOverride = true;
    expect(winMouseText(tip), 'Tip: right-click a month to pick days');
  });

  testWidgets('← and → page through entries', (tester) async {
    WinShell.debugOverride = true;
    final controller = PageController();
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: WinPageKeys(
          controller: controller,
          child: PageView(
            controller: controller,
            children: const [Text('one'), Text('two'), Text('three')],
          ),
        ),
      ),
    ));
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(controller.page, 1);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    expect(controller.page, 0);
  });

  testWidgets('in a reversed page view, → still shows the page on the right',
      (tester) async {
    WinShell.debugOverride = true;
    final controller = PageController(initialPage: 1);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: WinPageKeys(
          controller: controller,
          reverse: true,
          child: PageView(
            controller: controller,
            reverse: true,
            children: const [Text('one'), Text('two'), Text('three')],
          ),
        ),
      ),
    ));
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(controller.page, 0);
  });

  testWidgets('the mouse wheel scrolls a sideways row', (tester) async {
    WinShell.debugOverride = true;
    final controller = ScrollController();
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 200,
            height: 40,
            child: WinSideways(
              child: SingleChildScrollView(
                controller: controller,
                scrollDirection: Axis.horizontal,
                child: Row(children: [
                  for (var i = 0; i < 20; i++)
                    SizedBox(width: 60, child: Text('pill $i')),
                ]),
              ),
            ),
          ),
        ),
      ),
    ));

    final pointer = TestPointer(1, PointerDeviceKind.mouse);
    await tester.sendEventToBinding(
        pointer.hover(tester.getCenter(find.byType(SingleChildScrollView))));
    await tester.sendEventToBinding(pointer.scroll(const Offset(0, 120)));
    await tester.pump();

    expect(controller.offset, greaterThan(0));
  });

  testWidgets('right-click on a toolbar button runs its hold action',
      (tester) async {
    WinShell.debugOverride = true;
    var held = 0;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Center(
          child: ToolbarIconButton(
            size: 40,
            icon: const Icon(Icons.link),
            onPressed: () {},
            onLongPress: () => held++,
            hasAlternative: true,
            label: 'Add link',
            longPressLabel: 'Paste link',
          ),
        ),
      ),
    ));

    await tester.tap(find.byIcon(Icons.link), buttons: kSecondaryButton);
    await tester.pump();
    expect(held, 1);
    expect(find.byTooltip('Click: Add link · Right-click: Paste link'),
        findsOneWidget);
  });

  testWidgets('Backspace only deletes text, it never goes back',
      (tester) async {
    WinShell.debugOverride = true;
    final text = TextEditingController(text: 'abc');
    await tester.pumpWidget(MaterialApp(
      navigatorKey: WinHooks.navigatorKey,
      builder: (context, child) => WinAppKeys(child: child!),
      home: const Scaffold(body: Text('home')),
    ));
    WinHooks.navigatorKey.currentState!.push(MaterialPageRoute(
        builder: (_) => Scaffold(body: TextField(controller: text))));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(TextField));
    await tester.pump();
    text.selection = const TextSelection.collapsed(offset: 3);
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    await tester.pump();
    expect(text.text, 'ab');

    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('Esc clears a selection before going back', (tester) async {
    WinShell.debugOverride = true;
    var selected = true;
    bool clearer() {
      if (!selected) return false;
      selected = false;
      return true;
    }

    WinHooks.selectionClearers.add(clearer);
    addTearDown(() => WinHooks.selectionClearers.remove(clearer));
    await tester.pumpWidget(MaterialApp(
      navigatorKey: WinHooks.navigatorKey,
      builder: (context, child) => WinAppKeys(child: child!),
      home: const Scaffold(body: Text('home')),
    ));
    WinHooks.navigatorKey.currentState!.push(
        MaterialPageRoute(builder: (_) => const Scaffold(body: Text('page'))));
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(selected, isFalse);
    expect(find.text('page'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('the shortcuts page lists the shortcuts', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: KeyboardShortcutsPage()));
    expect(find.text('Bold'), findsOneWidget);
    expect(find.text('Ctrl + B'), findsOneWidget);
    expect(find.text('WRITING'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Go back'), 100);
    expect(find.text('Go back'), findsOneWidget);
  });
}
