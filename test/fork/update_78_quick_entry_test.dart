// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

import 'dart:io';

import 'package:daily_you/fork/quick_entry/quick_entry_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory support;

  setUp(() {
    support = Directory.systemTemp.createTempSync('qe-revision');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (call) async => support.path);
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() => support.deleteSync(recursive: true));

  test('a quick-entry save is seen through the file (78)', () async {
    expect(await QuickEntryService.readRevision(), isNull);
    await QuickEntryService.markChanged();
    final first = await QuickEntryService.readRevision();
    expect(first, isNotNull);
    expect(File('${support.path}/quick_entry_revision').existsSync(), isTrue);

    // The other process's shared preferences never see the change; the
    // file still tells the main app
    SharedPreferences.setMockInitialValues({});
    expect(await QuickEntryService.readRevision(), first);

    await Future<void>.delayed(const Duration(milliseconds: 2));
    await QuickEntryService.markChanged();
    expect(await QuickEntryService.readRevision(), isNot(first));
  });
}
