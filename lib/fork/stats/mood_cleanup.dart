// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

// Check imported moods (3.7.0.76). Older imports (Diarium before
// Update D) saved "no rating" as the lowest mood, which drags Statistics
// down. This finds logs that look like that and, only when you confirm,
// sets them to no mood. Undo puts them back.

import 'package:daily_you/fork/moods.dart';
import 'package:daily_you/fork/stats/stats_counts.dart';
import 'package:daily_you/l10n/generated/app_localizations.dart';
import 'package:daily_you/models/entry.dart';
import 'package:daily_you/providers/entries_provider.dart';
import 'package:daily_you/time_manager.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Lowest-mood logs that were imported and never edited: created on a
/// whole second (imports carry the other app's time; logs written here
/// have milliseconds) and unchanged since (modified time = created time).
@visibleForTesting
List<Entry> unratedLookingEntries(List<Entry> entries) => [
      for (final entry in entries)
        if (entry.mood == -2 &&
            entry.timeModified.isAtSameMomentAs(entry.timeCreate) &&
            entry.timeCreate.millisecond == 0 &&
            entry.timeCreate.microsecond == 0)
          entry
    ]..sort((a, b) => a.timeCreate.compareTo(b.timeCreate));

class MoodCleanupPage extends StatefulWidget {
  const MoodCleanupPage({super.key});

  @override
  State<MoodCleanupPage> createState() => _MoodCleanupPageState();
}

class _MoodCleanupPageState extends State<MoodCleanupPage> {
  late List<Entry> _found;
  bool _showList = false;
  bool _working = false;

  @override
  void initState() {
    super.initState();
    _found = unratedLookingEntries(EntriesProvider.instance.entries);
  }

  Future<void> _apply() async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final before = List<Entry>.of(_found);
    setState(() => _working = true);
    await EntriesProvider.instance
        .replaceAll([for (final e in before) e.copy(mood: null)]);
    if (!mounted) return;
    setState(() {
      _working = false;
      _found = const [];
    });
    messenger.showSnackBar(SnackBar(
      content: Text(l10n.statsMoodCleanupDone(before.length)),
      duration: const Duration(seconds: 8),
      action: SnackBarAction(
        label: l10n.statsUndo,
        onPressed: () async {
          await EntriesProvider.instance.replaceAll(before);
          if (mounted) {
            setState(() => _found =
                unratedLookingEntries(EntriesProvider.instance.entries));
          }
        },
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final locale = TimeManager.currentLocale(context);
    final date = DateFormat.yMMMd(locale);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.statsMoodCleanupTitle)),
      body: _found.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(l10n.statsMoodCleanupNone,
                    textAlign: TextAlign.center,
                    style:
                        TextStyle(color: theme.colorScheme.onSurfaceVariant)),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(l10n.statsMoodCleanupIntro(Moods.nameOf(-2))),
                const SizedBox(height: 16),
                Card.filled(
                  color: theme.colorScheme.surfaceContainerLow,
                  child: ListTile(
                    leading: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                          color: Moods.colorOf(-2), shape: BoxShape.circle),
                    ),
                    title: Text(l10n.statsMoodCleanupCount(
                        _found.length,
                        date.format(_found.first.timeCreate),
                        date.format(_found.last.timeCreate))),
                    trailing: Icon(_showList
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded),
                    onTap: () => setState(() => _showList = !_showList),
                  ),
                ),
                if (_showList)
                  for (final entry in _found.take(200))
                    ListTile(
                      dense: true,
                      title: Text(date.format(entry.timeCreate)),
                      subtitle: Text(
                        entry.text.split('\n').first,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onTap: () => openEntry(context, entry),
                    ),
                const SizedBox(height: 16),
                FilledButton(
                  key: const ValueKey('mood-cleanup-apply'),
                  onPressed: _working ? null : _apply,
                  child: Text(l10n.statsMoodCleanupAction),
                ),
              ],
            ),
    );
  }
}
