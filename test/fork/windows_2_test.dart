// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

// Windows 2: Enter unlocks, Ctrl+T / Ctrl+M / Ctrl+Q in the editor.

import 'package:daily_you/config_provider.dart';
import 'package:daily_you/custom_locale_delegates.dart';
import 'package:daily_you/fork/windows_input.dart';
import 'package:daily_you/fork/windows_shell.dart';
import 'package:daily_you/l10n/generated/app_localizations.dart';
import 'package:daily_you/widgets/auth_popup.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../support/config_provider_harness.dart';

Widget _app(Widget home) => ChangeNotifierProvider.value(
      value: ConfigProvider.instance,
      child: MaterialApp(
        localizationsDelegates: <LocalizationsDelegate<dynamic>>[
          AppLocalizations.delegate,
          ...appLocalizationsDelegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: home),
      ),
    );

void main() {
  useTemporaryConfig();
  tearDown(() => WinShell.debugOverride = null);

  Future<void> pressEnterOnUnlock(WidgetTester tester) async {
    await tester.pumpWidget(_app(const AuthPopup(
      mode: AuthPopupMode.unlock,
      title: 'Unlock the app',
      showBiometrics: false,
      dismissable: true,
    )));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextFormField).first);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
  }

  testWidgets('Enter tries the password on Windows', (tester) async {
    WinShell.debugOverride = true;
    await pressEnterOnUnlock(tester);
    // An empty password is checked, so it asks for one
    expect(find.text('Required'), findsOneWidget);
  });

  testWidgets('elsewhere Enter does nothing new', (tester) async {
    WinShell.debugOverride = false;
    await pressEnterOnUnlock(tester);
    expect(find.text('Required'), findsNothing);
  });

  testWidgets('Ctrl+T, Ctrl+M and Ctrl+Q in the editor', (tester) async {
    WinShell.debugOverride = true;
    final controller = TextEditingController();
    var tags = 0, places = 0;
    await tester.pumpWidget(_app(WinEditorKeys(
      controller: controller,
      onClose: () {},
      onTags: () => tags++,
      onLocations: () => places++,
      entryDate: () => DateTime.now(),
      child: TextField(controller: controller, autofocus: true),
    )));
    await tester.pumpAndSettle();

    Future<void> ctrl(LogicalKeyboardKey key) async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(key);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
    }

    await ctrl(LogicalKeyboardKey.keyT);
    expect(tags, 1);
    await ctrl(LogicalKeyboardKey.keyM);
    expect(places, 1);
    await ctrl(LogicalKeyboardKey.keyQ);
    expect(controller.text, contains(RegExp(r'\d')));
  });

  testWidgets('the shortcuts list has the new keys', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: KeyboardShortcutsPage()));
    expect(find.text('Ctrl + T'), findsOneWidget);
    expect(find.text('Ctrl + M'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Ctrl + Q'), 100);
    expect(find.text('Insert a time stamp'), findsOneWidget);
  });
}
