// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

// Sync copies (3.7.0.76): the safety net for writing on both devices
// before Syncthing caught up. The copies are this app's
// daily_you.conflict-*.db and Syncthing's daily_you.sync-conflict-*.db in
// the sync folder. Review one to bring back logs that are only in the copy
// and settle logs that differ. Nothing is ever deleted unless you say so.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:daily_you/config_provider.dart';
import 'package:daily_you/database/app_database.dart';
import 'package:daily_you/database/entry_attachment_dao.dart';
import 'package:daily_you/database/entry_dao.dart';
import 'package:daily_you/database/entry_store.dart';
import 'package:daily_you/database/entry_tag_dao.dart';
import 'package:daily_you/database/tag_dao.dart';
import 'package:daily_you/fork/syncthing/auto_merge.dart';
import 'package:daily_you/fork/syncthing/syncthing_sync.dart';
import 'package:daily_you/models/attachment.dart';
import 'package:daily_you/models/entry.dart';
import 'package:daily_you/models/tag.dart';
import 'package:daily_you/providers/entries_provider.dart';
import 'package:daily_you/providers/entry_attachments_provider.dart';
import 'package:daily_you/providers/tags_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

enum CopyDevice { pc, phone, other }

/// What this device is called in copy names.
CopyDevice get thisDevice =>
    Platform.isAndroid || Platform.isIOS ? CopyDevice.phone : CopyDevice.pc;

CopyDevice get otherDevice =>
    thisDevice == CopyDevice.phone ? CopyDevice.pc : CopyDevice.phone;

class SyncCopy {
  const SyncCopy(this.name, this.device, this.time);

  final String name;

  /// Which device's journal it holds, from the name (-pc / -phone).
  final CopyDevice device;
  final DateTime? time;

  static final _ours =
      RegExp(r'^daily_you\.conflict-(\d{8})-(\d{6})(?:-(pc|phone))?\.db$');
  static final _syncthing =
      RegExp(r'^daily_you\.sync-conflict-(\d{8})-(\d{6})-[A-Z0-9]+\.db$');

  /// A copy, or null for any other file.
  static SyncCopy? parse(String name) {
    final ours = _ours.firstMatch(name);
    final match = ours ?? _syncthing.firstMatch(name);
    if (match == null) return null;
    final device = switch (ours?.group(3)) {
      'pc' => CopyDevice.pc,
      'phone' => CopyDevice.phone,
      _ => CopyDevice.other,
    };
    return SyncCopy(name, device, _time(match.group(1)!, match.group(2)!));
  }

  static DateTime? _time(String date, String time) => DateTime.tryParse(
      '${date.substring(0, 4)}-${date.substring(4, 6)}-${date.substring(6)}'
      'T${time.substring(0, 2)}:${time.substring(2, 4)}:${time.substring(4)}');
}

/// This app's name for a new copy holding [device]'s journal.
String copyName(CopyDevice device, {DateTime? now}) {
  final t = now ?? DateTime.now();
  String two(int n) => n.toString().padLeft(2, '0');
  final suffix = device == CopyDevice.other ? '' : '-${device.name}';
  return 'daily_you.conflict-${t.year}${two(t.month)}${two(t.day)}'
      '-${two(t.hour)}${two(t.minute)}${two(t.second)}$suffix.db';
}

// ------------------------------------------------------------- Comparing

/// A log in a copy, with its tags (by name) and attachments.
class CopyEntry {
  const CopyEntry(this.entry, this.tags, this.attachments);

  final Entry entry;

  /// (tag, tracker value)
  final List<(Tag, String?)> tags;
  final List<EntryAttachment> attachments;
}

enum DiffChoice { keepMine, useTheirs, keepBoth }

class EntryDiff {
  EntryDiff(this.mine, this.theirs);

  final Entry mine;
  final CopyEntry theirs;
  DiffChoice choice = DiffChoice.keepBoth;
}

class CopyReview {
  CopyReview(this.missing, this.different);

  /// Only in the copy (matched by time created)
  final List<CopyEntry> missing;

  /// In both, but the text or mood differs
  final List<EntryDiff> different;

  bool get isEmpty => missing.isEmpty && different.isEmpty;
}

String _norm(String text) => text.replaceAll('\r\n', '\n').trim();

/// Compares a copy's logs with this journal's, matched by time created.
CopyReview compareCopy(List<Entry> mine, List<CopyEntry> theirs) {
  final byTime = {for (final e in mine) e.timeCreate.millisecondsSinceEpoch: e};
  final missing = <CopyEntry>[];
  final different = <EntryDiff>[];
  for (final copy in theirs) {
    final match = byTime[copy.entry.timeCreate.millisecondsSinceEpoch];
    if (match == null) {
      missing.add(copy);
    } else if (_norm(match.text) != _norm(copy.entry.text) ||
        match.mood != copy.entry.mood) {
      different.add(EntryDiff(match, copy));
    }
  }
  missing.sort((a, b) => b.entry.timeCreate.compareTo(a.entry.timeCreate));
  different.sort((a, b) => b.mine.timeCreate.compareTo(a.mine.timeCreate));
  return CopyReview(missing, different);
}

/// Keep both: yours, a line, then theirs.
String keepBothText(String mine, String theirs) =>
    '${mine.trimRight()}\n\n---\n\n${theirs.trim()}';

// ------------------------------------------------------------ The service

class SyncCopies {
  SyncCopies._();

  static final _logger = Logger('SyncCopies');

  /// Copies in the sync folder not yet reviewed, newest first.
  static final ValueNotifier<List<SyncCopy>> toReview = ValueNotifier([]);

  /// Every copy in the sync folder, newest first.
  static final ValueNotifier<List<SyncCopy>> all = ValueNotifier([]);

  static bool _listening = false;

  /// Looks again whenever this app saves a copy.
  static void watch() {
    if (_listening) return;
    _listening = true;
    AppDatabase.instance.conflictBackups.addListener(scan);
    scan();
  }

  static Set<String> get _reviewed {
    try {
      final text = ConfigProvider.instance.get(Settings.syncCopiesReviewed);
      if (text.isEmpty) return {};
      return {for (final n in jsonDecode(text) as List) n as String};
    } catch (_) {
      return {};
    }
  }

  static Future<void> markReviewed(String name) async {
    final names = _reviewed..add(name);
    await ConfigProvider.instance
        .set(Settings.syncCopiesReviewed, jsonEncode(names.toList()));
    _publish(all.value);
  }

  static void _publish(List<SyncCopy> copies) {
    final reviewed = _reviewed;
    all.value = copies;
    toReview.value = [
      for (final c in copies)
        if (!reviewed.contains(c.name)) c
    ];
  }

  static Future<void> scan() async {
    final store = AppDatabase.instance.externalStore;
    if (store == null) {
      _publish(const []);
      return;
    }
    try {
      if (!await store.isAvailable()) return;
      final names = await store.list();
      final copies = [
        for (final name in names)
          if (SyncCopy.parse(name) case final copy?) copy
      ]..sort(
          (a, b) => (b.time ?? DateTime(0)).compareTo(a.time ?? DateTime(0)));
      _publish(copies);
      // Editing-lock files Syncthing kept twice (3.7.0.86)
      for (final name in names.where(SyncthingSync.isLockClash)) {
        await store.delete(name);
      }
      unawaited(AutoMerge.run());
    } catch (error, stackTrace) {
      _logger.warning('Could not look for sync copies', error, stackTrace);
    }
  }

  /// Reads a copy's logs. Null when it can't be opened.
  static Future<List<CopyEntry>?> read(SyncCopy copy) async {
    final store = AppDatabase.instance.externalStore;
    if (store == null) return null;
    final dir = await getTemporaryDirectory();
    final file = File(p.join(dir.path, 'review-${copy.name}'));
    try {
      if (!await store.copyToFile(copy.name, file)) return null;
      final db = await openDatabase(file.path, readOnly: true);
      try {
        return await readCopyDatabase(db);
      } finally {
        await db.close();
      }
    } catch (error, stackTrace) {
      _logger.warning('Could not open ${copy.name}', error, stackTrace);
      return null;
    } finally {
      if (await file.exists()) await file.delete();
    }
  }

  /// Also reads the merge base (3.7.0.86).
  static Future<List<CopyEntry>> readCopyDatabase(Database db) async {
    final entries = [
      for (final row in await db.query(entriesTable)) Entry.fromJson(row)
    ];
    final tags = {
      for (final row in await db.query(tagsTable))
        (row[TagFields.id] as int): Tag.fromJson(row)
    };
    final byEntry = <int, List<(Tag, String?)>>{};
    for (final row in await db.query(entryTagsTable)) {
      final use = EntryTag.fromJson(row);
      final tag = tags[use.tagId];
      if (tag != null) (byEntry[use.entryId] ??= []).add((tag, use.value));
    }
    final files = <int, List<EntryAttachment>>{};
    try {
      for (final row in await db.query(attachmentsTable)) {
        final attachment = EntryAttachment.fromJson(row);
        final owner = attachment.entryId;
        if (owner != null) (files[owner] ??= []).add(attachment);
      }
    } catch (_) {
      // An older copy without attachments
    }
    return [
      for (final entry in entries)
        CopyEntry(
            entry, byEntry[entry.id] ?? const [], files[entry.id] ?? const [])
    ];
  }

  /// Applies the review. Returns how to undo it.
  static Future<CopyUndo> apply(
      List<CopyEntry> bringBack, List<EntryDiff> diffs) async {
    final added = <Entry>[];
    final before = <Entry>[];
    final changed = <Entry>[];
    final tagIds = <String, int>{
      for (final t in TagsProvider.instance.tags)
        if (t.id != null) '${t.tagType.index}:${t.name.toLowerCase()}': t.id!
    };

    Future<int> tagIdFor(Tag tag) async {
      final key = '${tag.tagType.index}:${tag.name.toLowerCase()}';
      final known = tagIds[key];
      if (known != null) return known;
      final created = await TagDao.add(Tag(
        name: tag.name,
        tagType: tag.tagType,
        icon: tag.icon,
        iconType: tag.iconType,
        color: tag.color,
        sortOrder: TagsProvider.instance.tags.length + tagIds.length,
        timeCreate: DateTime.now(),
        timeModified: DateTime.now(),
      ));
      return tagIds[key] = created.id!;
    }

    for (final copy in bringBack) {
      final c = copy.entry;
      final entry = await EntryDao.add(Entry(
          text: c.text,
          mood: c.mood,
          timeCreate: c.timeCreate,
          timeModified: c.timeModified));
      added.add(entry);
      for (final (tag, value) in copy.tags) {
        await EntryTagDao.add(EntryTag(
          entryId: entry.id!,
          tagId: await tagIdFor(tag),
          value: value,
          timeCreate: copy.entry.timeCreate,
        ));
      }
      for (final attachment in copy.attachments) {
        await EntryAttachmentDao.add(EntryAttachment(
          entryId: entry.id!,
          type: attachment.type,
          filePath: attachment.filePath,
          rank: attachment.rank,
          timeCreate: attachment.timeCreate,
        ));
      }
    }
    for (final diff in diffs) {
      final theirs = diff.theirs.entry;
      final Entry? next = switch (diff.choice) {
        DiffChoice.keepMine => null,
        DiffChoice.useTheirs => diff.mine.copy(
            text: theirs.text, mood: theirs.mood, timeModified: DateTime.now()),
        DiffChoice.keepBoth => diff.mine.copy(
            text: keepBothText(diff.mine.text, theirs.text),
            mood: diff.mine.mood ?? theirs.mood,
            timeModified: DateTime.now()),
      };
      if (next == null) continue;
      before.add(diff.mine);
      changed.add(next);
    }
    if (changed.isNotEmpty) await EntriesProvider.instance.replaceAll(changed);
    await _reload();
    return CopyUndo(added, before);
  }

  static Future<void> _reload() async {
    await TagsProvider.instance.load();
    await EntryAttachmentsProvider.instance.load();
    await EntriesProvider.instance.load();
    await AppDatabase.instance.updateExternalDatabase();
  }

  /// Deletes a copy from the sync folder (only when you say so).
  static Future<bool> delete(SyncCopy copy) async {
    final store = AppDatabase.instance.externalStore;
    if (store == null) return false;
    final ok = await store.delete(copy.name);
    await scan();
    return ok;
  }
}

/// How to take an applied review back.
class CopyUndo {
  CopyUndo(this.added, this.before);

  final List<Entry> added;
  final List<Entry> before;

  int get count => added.length + before.length;

  Future<void> run() async {
    for (final entry in added) {
      await EntryStore.instance.delete(entry);
    }
    if (before.isNotEmpty) await EntriesProvider.instance.replaceAll(before);
    await SyncCopies._reload();
  }
}
