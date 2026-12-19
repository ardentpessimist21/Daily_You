// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

import 'dart:convert';
import 'dart:io';

import 'package:daily_you/fork/sync_copies.dart';
import 'package:daily_you/fork/syncthing/auto_merge.dart';
import 'package:daily_you/fork/syncthing/syncthing_client.dart';
import 'package:daily_you/fork/syncthing/syncthing_sync.dart';
import 'package:daily_you/models/entry.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

Entry _e(int id, DateTime t, String text, {int? mood}) =>
    Entry(id: id, text: text, mood: mood, timeCreate: t, timeModified: t);

CopyEntry _c(Entry e) => CopyEntry(e, const [], const []);

void main() {
  final mon = DateTime(2026, 12, 14, 9);
  final tue = DateTime(2026, 12, 15, 9);
  final wed = DateTime(2026, 12, 16, 9);

  group('sync folder path', () {
    test('Android storage address becomes a path', () {
      expect(
          syncFolderPath('content://com.android.externalstorage.documents/'
              'tree/primary%3ADocuments%2FDaily%20You'),
          '/storage/emulated/0/Documents/Daily You');
      expect(
          syncFolderPath('content://com.android.externalstorage.documents/'
              'tree/1A2B-3C4D%3AJournal'),
          '/storage/1A2B-3C4D/Journal');
    });

    test('a Windows path stays as it is', () {
      expect(syncFolderPath(r'D:\Sync\Daily You'), r'D:\Sync\Daily You');
      expect(syncFolderPath(null), isNull);
    });
  });

  group('matching the Syncthing folder', () {
    const folders = [
      SyncthingFolder('abc', 'Daily You', '/storage/emulated/0/Documents/Daily You', ['ME', 'PC']),
      SyncthingFolder('dcim', 'DCIM', '/storage/emulated/0/DCIM/Camera', ['ME']),
    ];

    test('by the same path', () {
      expect(matchFolder(folders, '/storage/emulated/0/Documents/Daily You/')!.id,
          'abc');
      expect(matchFolder(folders, '/sdcard/Documents/Daily You')!.id, 'abc');
    });

    test('Windows path, any letter case and slashes', () {
      const pc = [SyncthingFolder('x', 'Daily You', r'C:\Users\user\Documents\Daily You', [])];
      expect(matchFolder(pc, r'c:\users\user\documents\daily you\')!.id, 'x');
    });

    test('by the last two folder names when mounted elsewhere', () {
      expect(matchFolder(folders, '/mnt/user/0/primary/Documents/Daily You')!.id,
          'abc');
      expect(matchFolder(folders, '/somewhere/Other'), isNull);
    });
  });

  group('editing lock', () {
    test('round trip and expiry', () {
      final lock = LockInfo('pc', 'PC', DateTime.now(), 's1');
      final back = LockInfo.parse(
          Uint8List.fromList(utf8.encode(jsonEncode(lock.toJson()))))!;
      expect(back.device, 'pc');
      expect(back.session, 's1');
      expect(back.fresh, isTrue);
      final old = LockInfo('pc', 'PC',
          DateTime.now().subtract(const Duration(minutes: 4)), 's1');
      expect(old.fresh, isFalse);
      expect(LockInfo.parse(Uint8List.fromList(utf8.encode('nonsense'))), isNull);
    });

    test('lock clashes are recognised and are not sync copies', () {
      const name = 'daily_you.editing.sync-conflict-20261219-101500-ABCDEFG.json';
      expect(SyncthingSync.isLockClash(name), isTrue);
      expect(SyncCopy.parse(name), isNull);
      expect(SyncCopy.parse(LockInfo.fileName), isNull);
    });
  });

  group('three-way merge', () {
    test('new on their side comes in; deleted here stays deleted', () {
      final base = {
        mon.millisecondsSinceEpoch: _e(1, mon, 'Monday'),
        tue.millisecondsSinceEpoch: _e(2, tue, 'Tuesday'),
      };
      final mine = [_e(1, mon, 'Monday')]; // Tuesday deleted here
      final theirs = [
        _c(_e(1, mon, 'Monday')),
        _c(_e(2, tue, 'Tuesday')),
        _c(_e(3, wed, 'Wednesday on the PC')),
      ];
      final plan = planMerge(mine, theirs, base);
      expect(plan.bringBack.map((c) => c.entry.text), ['Wednesday on the PC']);
      expect(plan.useTheirs, isEmpty);
      expect(plan.unresolved, 0);
    });

    test('edited only there: theirs; only here: mine; both: review', () {
      final base = {
        mon.millisecondsSinceEpoch: _e(1, mon, 'a'),
        tue.millisecondsSinceEpoch: _e(2, tue, 'b'),
        wed.millisecondsSinceEpoch: _e(3, wed, 'c'),
      };
      final mine = [
        _e(1, mon, 'a'), // they edited Monday
        _e(2, tue, 'b mine'), // I edited Tuesday
        _e(3, wed, 'c mine'), // both edited Wednesday
      ];
      final theirs = [
        _c(_e(1, mon, 'a theirs')),
        _c(_e(2, tue, 'b')),
        _c(_e(3, wed, 'c theirs')),
      ];
      final plan = planMerge(mine, theirs, base);
      expect(plan.useTheirs.single.theirs.entry.text, 'a theirs');
      expect(plan.useTheirs.single.choice, DiffChoice.useTheirs);
      expect(plan.unresolved, 1);
    });

    test('a mood change counts as an edit', () {
      final base = {mon.millisecondsSinceEpoch: _e(1, mon, 'a', mood: 0)};
      final plan = planMerge([_e(1, mon, 'a', mood: 0)],
          [_c(_e(1, mon, 'a', mood: 2))], base);
      expect(plan.useTheirs.single.theirs.entry.mood, 2);
    });

    test('no base: bring back missing, leave differences for review', () {
      final plan = planMerge([_e(1, mon, 'a')],
          [_c(_e(1, mon, 'a2')), _c(_e(2, tue, 'new'))], null);
      expect(plan.bringBack.single.entry.text, 'new');
      expect(plan.useTheirs, isEmpty);
      expect(plan.unresolved, 1);
    });

    test('merge message', () {
      expect(const MergeResult(CopyDevice.pc, 3, 0, 1).message,
          'Merged your PC’s copy · 3 entries added, 1 to review');
      expect(const MergeResult(CopyDevice.phone, 1, 2, 0).message,
          'Merged your phone’s copy · 1 entry added, 2 updated');
    });
  });

  group('client', () {
    test('only talks to this device', () async {
      final c = SyncthingClient('192.168.1.5:8384', 'k');
      expect(c.myId(), throwsA(isA<SyncthingException>()));
      expect(SyncthingClient.isLoopback('127.0.0.1'), isTrue);
      expect(SyncthingClient.isLoopback('example.com'), isFalse);
    });

    test('reads status from a local server and sends the key', () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final seenKeys = <String?>[];
      server.listen((req) {
        seenKeys.add(req.headers.value('X-API-Key'));
        final path = req.uri.path;
        Object body = {};
        if (path == '/rest/system/status') body = {'myID': 'ME'};
        if (path == '/rest/config/folders') {
          body = [
            {
              'id': 'dy',
              'label': 'Daily You',
              'path': '/x/Daily You',
              'devices': [
                {'deviceID': 'ME'},
                {'deviceID': 'PC'}
              ]
            }
          ];
        }
        if (path == '/rest/system/connections') {
          body = {
            'connections': {
              'PC': {'connected': true}
            }
          };
        }
        if (path == '/rest/db/status') {
          body = {'state': 'idle', 'needFiles': 0, 'needBytes': 0, 'globalFiles': 822};
        }
        if (path == '/rest/db/completion') body = {'completion': 100};
        if (path == '/rest/db/scan') {
          expect(req.method, 'POST');
          expect(req.uri.queryParameters['folder'], 'dy');
          body = '';
        }
        req.response
          ..headers.contentType = ContentType.json
          ..write(body is String ? body : jsonEncode(body))
          ..close();
      });
      final c = SyncthingClient('http://127.0.0.1:${server.port}', 'secret');
      expect(await c.myId(), 'ME');
      final folders = await c.folders();
      expect(folders.single.deviceIds, ['ME', 'PC']);
      expect(await c.connected(), {'PC'});
      final status = await c.folderStatus('dy');
      expect(status.upToDate, isTrue);
      expect(status.globalFiles, 822);
      expect(await c.completion('dy', 'PC'), 100);
      await c.rescan('dy');
      expect(seenKeys.every((k) => k == 'secret'), isTrue);
      await server.close(force: true);
    });

    test('a refused key is reported as such', () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((req) {
        req.response
          ..statusCode = 403
          ..close();
      });
      final c = SyncthingClient('http://127.0.0.1:${server.port}', 'wrong');
      await expectLater(c.myId(), throwsA(isA<SyncthingUnauthorized>()));
      await server.close(force: true);
    });
  });
}
