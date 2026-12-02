// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

// 3.7.0.74: picking up a journal another device changed, and never writing
// over it.

import 'dart:io';

import 'package:daily_you/database/app_database.dart';
import 'package:daily_you/storage/external_sync_settings.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' show join;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../support/config_provider_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  useTemporaryConfig();

  late Directory root;
  late Directory supportDirectory;
  late Directory externalDirectory;

  File externalFile() =>
      File(join(externalDirectory.path, AppDatabase.databaseFileName));

  /// Another device saving: the synced file gets that device's time.
  Future<void> otherDeviceSaves() async {
    final file = externalFile();
    final time = (await file.lastModified()).add(const Duration(minutes: 5));
    await file.setLastModified(time);
  }

  List<String> conflictCopies() => externalDirectory
      .listSync()
      .map((e) => e.uri.pathSegments.last)
      .where((name) => name.startsWith('daily_you.conflict-'))
      .toList();

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    databaseFactory = databaseFactoryFfi;
    root = await Directory.systemTemp.createTemp('sync_guard');
    supportDirectory = await Directory(join(root.path, 'support')).create();
    externalDirectory = await Directory(join(root.path, 'external')).create();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (call) async => switch (call.method) {
                  'getApplicationSupportDirectory' => supportDirectory.path,
                  _ => null,
                });
    await ExternalSyncSettings.withDefaults(externalDirectory.path).save();
    AppDatabase.editorsOpen = 0;
    await AppDatabase.instance.init();
    // First save puts the journal in the sync folder
    await AppDatabase.instance.writeExternalDatabaseNow();
    expect(externalFile().existsSync(), isTrue);
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'), null);
    if (AppDatabase.instance.database != null) {
      await AppDatabase.instance.close();
    }
    await root.delete(recursive: true);
  });

  test('nothing is loaded when no other device changed the journal',
      () async {
    expect(await AppDatabase.instance.pullIfExternalChanged(), isFalse);
  });

  test('a change from another device is loaded once', () async {
    await otherDeviceSaves();

    expect(await AppDatabase.instance.pullIfExternalChanged(), isTrue);
    expect(AppDatabase.instance.pullingExternal.value, isFalse);
    expect(await AppDatabase.instance.pullIfExternalChanged(), isFalse);
  });

  test('a save never writes over another device\'s change', () async {
    final before = AppDatabase.instance.conflictBackups.value;
    await otherDeviceSaves();
    final theirTime = await externalFile().lastModified();

    await AppDatabase.instance.writeExternalDatabaseNow();

    expect(conflictCopies(), hasLength(1));
    expect(AppDatabase.instance.conflictBackups.value, before + 1);
    // Theirs was loaded, not overwritten
    expect(await externalFile().lastModified(), theirTime);
    expect(await AppDatabase.instance.pullIfExternalChanged(), isFalse);
  });

  test('with an editor open, theirs is backed up and this one written',
      () async {
    await otherDeviceSaves();
    final theirTime = await externalFile().lastModified();
    AppDatabase.editorsOpen = 1;

    await AppDatabase.instance.writeExternalDatabaseNow();

    expect(conflictCopies(), hasLength(1));
    expect(await externalFile().lastModified(), isNot(theirTime));
    expect(await AppDatabase.instance.pullIfExternalChanged(), isFalse);
  });

  test('an ordinary save is not a clash', () async {
    await AppDatabase.instance.writeExternalDatabaseNow();
    await AppDatabase.instance.writeExternalDatabaseNow();

    expect(conflictCopies(), isEmpty);
    expect(await AppDatabase.instance.pullIfExternalChanged(), isFalse);
  });
}
