// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

import 'package:daily_you/database/app_database.dart';
import 'package:daily_you/database/entry_dao.dart';
import 'package:daily_you/database/entry_store.dart';
import 'package:daily_you/database/entry_tag_dao.dart';
import 'package:daily_you/database/tag_dao.dart';
import 'package:daily_you/fork/sync_copies.dart';
import 'package:daily_you/models/entry.dart';
import 'package:daily_you/models/tag.dart';
import 'package:daily_you/providers/entries_provider.dart';
import 'package:daily_you/providers/entry_attachments_provider.dart';
import 'package:daily_you/providers/tags_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Entry _e(int? id, DateTime t, String text, {int? mood}) =>
    Entry(id: id, text: text, mood: mood, timeCreate: t, timeModified: t);

void main() {
  final monday = DateTime(2026, 11, 30, 9, 15, 3, 120);
  final tuesday = DateTime(2026, 12, 1, 20, 2, 9, 41);

  group('names', () {
    test('reads this app\'s and Syncthing\'s copies', () {
      final pc = SyncCopy.parse('daily_you.conflict-20261202-101500-pc.db')!;
      expect(pc.device, CopyDevice.pc);
      expect(pc.time, DateTime(2026, 12, 2, 10, 15));
      expect(SyncCopy.parse('daily_you.conflict-20261202-101500.db')!.device,
          CopyDevice.other);
      final st = SyncCopy.parse(
          'daily_you.sync-conflict-20261202-101500-ABC1234.db')!;
      expect(st.device, CopyDevice.other);
      expect(SyncCopy.parse('daily_you.db'), isNull);
      expect(SyncCopy.parse('daily_you.db.external_seen'), isNull);
      expect(SyncCopy.parse('backup-2026.zip'), isNull);
    });

    test('new copies carry the device name', () {
      final t = DateTime(2026, 12, 2, 7, 4, 5);
      expect(copyName(CopyDevice.phone, now: t),
          'daily_you.conflict-20261202-070405-phone.db');
      expect(SyncCopy.parse(copyName(CopyDevice.pc, now: t))!.device,
          CopyDevice.pc);
    });
  });

  group('compare', () {
    test('missing and different, matched by time created', () {
      final mine = [_e(1, monday, 'Walked the dog', mood: 1)];
      final theirs = [
        CopyEntry(_e(7, monday, 'Walked the dog\nand fed the cat', mood: 1),
            const [], const []),
        CopyEntry(_e(8, tuesday, 'Wrote on the PC'), const [], const []),
      ];
      final review = compareCopy(mine, theirs);
      expect(review.missing.single.entry.text, 'Wrote on the PC');
      expect(review.different.single.mine.id, 1);
      expect(review.different.single.choice, DiffChoice.keepBoth);
    });

    test('same text (line endings aside) is not a difference', () {
      final review = compareCopy([
        _e(1, monday, 'a\nb')
      ], [
        CopyEntry(_e(2, monday, 'a\r\nb\n'), const [], const [])
      ]);
      expect(review.isEmpty, isTrue);
    });

    test('keep both puts theirs under yours after a line', () {
      expect(keepBothText('Mine\n', 'Theirs'), 'Mine\n\n---\n\nTheirs');
    });
  });

  group('apply', () {
    late Database database;

    setUpAll(sqfliteFfiInit);

    setUp(() async {
      databaseFactory = databaseFactoryFfi;
      database = await databaseFactory.openDatabase(inMemoryDatabasePath);
      AppDatabase.instance.database = database;
      await AppDatabase.instance.createSchema(database);
      await EntryStore.instance.load();
      await TagsProvider.instance.load();
      await EntryAttachmentsProvider.instance.load();
    });

    tearDown(() async {
      AppDatabase.instance.database = null;
      await database.close();
    });

    test('brings back a log with its tags, settles a diff, undoes',
        () async {
      await EntryDao.add(_e(null, monday, 'Mine', mood: 1));
      await EntryStore.instance.load();
      final mine = EntriesProvider.instance.entries.single;

      final gym = Tag(
          id: 50,
          name: 'Gym',
          tagType: TagType.label,
          timeCreate: monday,
          timeModified: monday);
      final review = compareCopy(EntriesProvider.instance.entries, [
        CopyEntry(_e(3, monday, 'Theirs', mood: 2), const [], const []),
        CopyEntry(_e(4, tuesday, 'Only on the PC', mood: -1),
            [(gym, null)], const []),
      ]);

      final undo = await SyncCopies.apply(review.missing, review.different);
      expect(undo.count, 2);
      final now = EntriesProvider.instance.entries;
      expect(now.length, 2);
      final back = now.firstWhere((e) => e.text == 'Only on the PC');
      expect(back.timeCreate, tuesday);
      expect(back.mood, -1);
      final tags = await TagDao.getAll();
      expect(tags.single.name, 'Gym');
      final uses = await EntryTagDao.getAll();
      expect(uses.single.entryId, back.id);
      expect(now.firstWhere((e) => e.id == mine.id).text,
          'Mine\n\n---\n\nTheirs');

      await undo.run();
      final after = EntriesProvider.instance.entries;
      expect(after.length, 1);
      expect(after.single.text, 'Mine');
      expect(after.single.mood, 1);
    });

    test('keep mine changes nothing', () async {
      await EntryDao.add(_e(null, monday, 'Mine'));
      await EntryStore.instance.load();
      final review = compareCopy(EntriesProvider.instance.entries,
          [CopyEntry(_e(3, monday, 'Theirs'), const [], const [])]);
      review.different.single.choice = DiffChoice.keepMine;
      final undo = await SyncCopies.apply(const [], review.different);
      expect(undo.count, 0);
      expect(EntriesProvider.instance.entries.single.text, 'Mine');
    });

    test('reads a copy database', () async {
      await EntryDao.add(_e(null, monday, 'In the copy'));
      final read = await SyncCopies.readCopyDatabase(database);
      expect(read.single.entry.text, 'In the copy');
    });
  });
}
