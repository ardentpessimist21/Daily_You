// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

// Automatic merge (3.7.0.86): when a sync copy turns up, take in what only
// it has and the edits only the other side made, judged against the
// journal as the sync folder last had it (the merge base). Only a log
// edited on both devices is left in Sync copies to review.

import 'dart:async';
import 'dart:io';

import 'package:daily_you/database/app_database.dart';
import 'package:daily_you/fork/sync_copies.dart';
import 'package:daily_you/fork/syncthing/syncthing_sync.dart';
import 'package:daily_you/models/entry.dart';
import 'package:daily_you/providers/entries_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';
import 'package:sqflite/sqflite.dart';

@immutable
class MergeResult {
  const MergeResult(this.device, this.added, this.updated, this.toReview);

  final CopyDevice device;
  final int added;
  final int updated;
  final int toReview;

  bool get changedSomething => added + updated + toReview > 0;

  String get message {
    final parts = <String>[
      if (added > 0) '$added ${added == 1 ? 'entry' : 'entries'} added',
      if (updated > 0) '$updated updated',
      if (toReview > 0) '$toReview to review',
    ];
    return 'Merged ${copyOwner(device)} · ${parts.join(', ')}';
  }
}

/// What to do with one copy, worked out without touching the journal.
@immutable
class MergePlan {
  const MergePlan(this.bringBack, this.useTheirs, this.unresolved);

  final List<CopyEntry> bringBack;
  final List<EntryDiff> useTheirs;
  final int unresolved;
}

String _norm(String text) => text.replaceAll('\r\n', '\n').trim();

bool _same(Entry a, Entry b) => _norm(a.text) == _norm(b.text) && a.mood == b.mood;

/// Three-way plan. [base] is keyed by time created (ms); null when there is
/// no merge base yet, which brings back missing logs and leaves every
/// difference for review.
MergePlan planMerge(
    List<Entry> mine, List<CopyEntry> theirs, Map<int, Entry>? base) {
  final review = compareCopy(mine, theirs);
  final bringBack = <CopyEntry>[];
  for (final copy in review.missing) {
    final key = copy.entry.timeCreate.millisecondsSinceEpoch;
    // In the base but not here: deleted on this device, so stays deleted
    if (base != null && base.containsKey(key)) continue;
    bringBack.add(copy);
  }
  final useTheirs = <EntryDiff>[];
  var unresolved = 0;
  for (final diff in review.different) {
    final b = base?[diff.mine.timeCreate.millisecondsSinceEpoch];
    if (b != null && _same(b, diff.mine)) {
      // Only the other side changed it
      diff.choice = DiffChoice.useTheirs;
      useTheirs.add(diff);
    } else if (b != null && _same(b, diff.theirs.entry)) {
      // Only this side changed it: nothing to do
    } else {
      unresolved++;
    }
  }
  return MergePlan(bringBack, useTheirs, unresolved);
}

class AutoMerge {
  AutoMerge._();

  static final _logger = Logger('AutoMerge');

  /// The last merge that changed something, for the Home message
  static final ValueNotifier<MergeResult?> last = ValueNotifier(null);

  static final Set<String> _tried = {};
  static bool _running = false;

  static Future<Map<int, Entry>?> _readBase() async {
    final path = AppDatabase.instance.basePath;
    if (path == null || !await File(path).exists()) return null;
    try {
      final db = await openDatabase(path, readOnly: true);
      try {
        final entries = await SyncCopies.readCopyDatabase(db);
        return {
          for (final e in entries)
            e.entry.timeCreate.millisecondsSinceEpoch: e.entry
        };
      } finally {
        await db.close();
      }
    } catch (error) {
      _logger.warning('Could not read the merge base: $error');
      return null;
    }
  }

  static Future<void> run() async {
    if (_running || !SyncthingSync.instance.autoMerge) return;
    if (AppDatabase.editorsOpen > 0) return;
    final copies = SyncCopies.toReview.value
        .where((c) => !_tried.contains(c.name))
        .toList()
      ..sort((a, b) => (a.time ?? DateTime(0)).compareTo(b.time ?? DateTime(0)));
    if (copies.isEmpty) return;
    _running = true;
    try {
      for (final copy in copies) {
        _tried.add(copy.name);
        final result = await _merge(copy);
        if (result != null && result.changedSomething) last.value = result;
      }
    } finally {
      _running = false;
    }
  }

  static Future<MergeResult?> _merge(SyncCopy copy) async {
    try {
      final theirs = await SyncCopies.read(copy);
      if (theirs == null) return null;
      final plan = planMerge(
          EntriesProvider.instance.entries, theirs, await _readBase());
      if (plan.bringBack.isNotEmpty || plan.useTheirs.isNotEmpty) {
        await SyncCopies.apply(plan.bringBack, plan.useTheirs);
      }
      if (plan.unresolved == 0) {
        // Everything in it is in the journal now
        await SyncCopies.markReviewed(copy.name);
        await SyncCopies.delete(copy);
      }
      return MergeResult(copy.device, plan.bringBack.length,
          plan.useTheirs.length, plan.unresolved);
    } catch (error, stackTrace) {
      _logger.warning('Merging ${copy.name} failed', error, stackTrace);
      return null;
    }
  }
}
