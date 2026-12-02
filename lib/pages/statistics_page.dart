// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

import 'dart:math' as math;

import 'package:daily_you/config_provider.dart';
import 'package:daily_you/fork/future_entries.dart';
import 'package:daily_you/fork/stats/customize_tags_page.dart';
import 'package:daily_you/fork/stats/my_tags.dart';
import 'package:daily_you/fork/stats/stats_cards.dart';
import 'package:daily_you/fork/stats/stats_insights.dart';
import 'package:daily_you/fork/stats/stats_scope.dart';
import 'package:daily_you/fork/stats/subject_page.dart';
import 'package:daily_you/fork/stats/writing_page.dart';
import 'package:daily_you/providers/entry_attachments_provider.dart';
import 'package:daily_you/layouts/mobile_scaffold.dart';
import 'package:daily_you/fork/locations.dart';
import 'package:daily_you/fork/stats/stats_counts.dart';
import 'package:daily_you/fork/stats/explore_pages.dart';
import 'package:daily_you/fork/stats/stats_year.dart';
import 'package:daily_you/time_manager.dart';
import 'package:daily_you/models/entry.dart';
import 'package:daily_you/models/tag.dart';
import 'package:daily_you/providers/entries_provider.dart';
import 'package:daily_you/providers/tags_provider.dart';
import 'package:daily_you/stats/entry_stats.dart';
import 'package:daily_you/stats/streaks.dart';
import 'package:daily_you/widgets/stats_overview_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:daily_you/l10n/generated/app_localizations.dart';
import 'package:provider/provider.dart';

class StatsPage extends StatefulWidget {
  const StatsPage({super.key});

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage>
    with AutomaticKeepAliveClientMixin {
  List<Entry>? _countedEntries;
  int _wordCount = 0;

  @override
  void initState() {
    super.initState();
    MobileScaffold.tab.addListener(_onTabShown);
    MyTags.pull();
  }

  @override
  void dispose() {
    MobileScaffold.tab.removeListener(_onTabShown);
    super.dispose();
  }

  // "Tap a count to explore" (3.7.0.48): the first 3 times Statistics is
  // opened, until a count is tapped or the hint is closed
  bool _hintCounted = false;
  bool _showHint = false;

  void _onTabShown() {
    if (MobileScaffold.tab.value != 2 || !mounted) return;
    MyTags.pull();
    if (_hintCounted) return;
    _hintCounted = true;
    final shown = ConfigProvider.instance.get(Settings.statsTapHintShown);
    if (shown >= 3) return;
    ConfigProvider.instance.set(Settings.statsTapHintShown, shown + 1);
    setState(() => _showHint = true);
  }

  void _hideHintForGood() {
    if (ConfigProvider.instance.get(Settings.statsTapHintShown) < 3) {
      ConfigProvider.instance.set(Settings.statsTapHintShown, 3);
    }
    if (_showHint) setState(() => _showHint = false);
  }

  void _explore(Widget page) {
    _hideHintForGood();
    Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => page, allowSnapshotting: false));
  }

  @override
  bool get wantKeepAlive => true;

  int _wordCountOf(List<Entry> entries) {
    if (!identical(entries, _countedEntries)) {
      _countedEntries = entries;
      _wordCount = totalWordCount(entries);
    }
    return _wordCount;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final entriesProvider = Provider.of<EntriesProvider>(context);
    final tagsProvider = Provider.of<TagsProvider>(context);
    final l10n = AppLocalizations.of(context)!;

    // Upcoming entries count once their day arrives
    final pastEntries = FutureEntries.past(entriesProvider.entries);
    final yearCounts = entryCountsByYear(pastEntries);
    final streaks = calculateStreaks(pastEntries);
    final daysSinceBadDay = streaks.daysSinceBadDay;

    final logCount = pastEntries.length;
    final entryDayCount = identical(pastEntries, entriesProvider.entries)
        ? entriesProvider.getEntryDayCount()
        : pastEntries
            .map((entry) => TimeManager.startOfDay(entry.timeCreate))
            .toSet()
            .length;
    final wordCount = _wordCountOf(pastEntries);
    void openWriting() => _explore(const WritingPage());

    final primaryStreakItem = logCount > 0
        ? StatItem(
            icon: Icons.bolt,
            title: l10n.streakCurrent(streaks.current),
          )
        : null;

    final streakSideItems = <StatItem>[
      if (streaks.longest > 0)
        StatItem(
          icon: Icons.history_rounded,
          title: l10n.streakLongest(streaks.longest),
        ),
      if (logCount > 0)
        StatItem(
          icon: Icons.mood_rounded,
          title: l10n.streakGreatDays(greatDayCount(pastEntries)),
        ),
      if (daysSinceBadDay != null && daysSinceBadDay > 3)
        StatItem(
          icon: Icons.timeline_rounded,
          title: l10n.streakSinceBadDay(daysSinceBadDay),
        ),
    ];

    final counts = StatsCounts.of(pastEntries, tagsProvider.entryTags,
        EntryAttachmentsProvider.instance.attachments);
    // logs · days · words open Writing (3.7.0.76); its tiles lead on to
    // the logs, days and words pages
    final writingItems = <StatItem>[
      if (logCount > 0)
        StatItem(
          icon: Icons.description_outlined,
          title: l10n.logCount(logCount),
          onTap: openWriting,
        ),
      if (entryDayCount > 0)
        StatItem(
          icon: Icons.today_rounded,
          title: l10n.dayCount(entryDayCount),
          onTap: openWriting,
        ),
      if (wordCount > 0)
        StatItem(
          icon: Icons.sort_rounded,
          title: l10n.wordCount(wordCount),
          onTap: openWriting,
        ),
      if (counts.tags > 0)
        StatItem(
          icon: Icons.local_offer_outlined,
          title: l10n.tagCount(counts.tags),
          onTap: () => _explore(const TopTagsPage()),
        ),
      if (counts.places > 0 && EntryLocations.showButtons)
        StatItem(
          icon: Icons.place_outlined,
          title: l10n.placeCount(counts.places),
          onTap: () => _explore(const TopPlacesPage()),
        ),
      if (counts.media > 0)
        StatItem(
          icon: Icons.perm_media_outlined,
          title: l10n.photoCount(counts.media),
          onTap: () => _explore(const PhotosPage()),
        ),
    ];

    return ValueListenableBuilder<StatsWindow>(
      valueListenable: StatsScope.window,
      builder: (context, window, _) {
        final entries = entriesForStats(pastEntries, window.range, window.year);
        final days = StatsDays.of(pastEntries, window.range, window.year);
        return ListView(
          padding: const EdgeInsets.fromLTRB(2, 0, 2, 12),
          children: [
            if (primaryStreakItem != null || writingItems.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2.0),
                child: StatsOverviewCard(
                  primary: primaryStreakItem,
                  sideItems: streakSideItems,
                  writingItems: writingItems,
                  onStreakTap: logCount > 0 ? openWriting : null,
                ),
              ),
            if (_showHint && writingItems.isNotEmpty)
              _TapHint(onClose: _hideHintForGood),
            StatsRangeControls(yearCounts: yearCounts),
            _MoodCard(
              entries: entries,
              days: days,
              onOpen: () => _explore(const SubjectStatsPage()),
            ),
            _TagTilesSection(
              entries: entries,
              days: days,
              tagsProvider: tagsProvider,
              onOpen: (tag) {
                _hideHintForGood();
                openSubjectPage(context, tag);
              },
            ),
          ],
        );
      },
    );
  }
}

/// Mood: the line over the range and the share bar; › opens the Mood page.
class _MoodCard extends StatelessWidget {
  const _MoodCard(
      {required this.entries, required this.days, required this.onOpen});

  final List<Entry> entries;
  final StatsDays days;
  final VoidCallback onOpen;

  static const _buckets = 24;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sums = List<double>.filled(_buckets, 0);
    final counts = List<int>.filled(_buckets, 0);
    final span = math.max(1, days.dayCount);
    for (final entry in entries) {
      if (entry.mood == null) continue;
      final day = DateUtils.dateOnly(entry.timeCreate);
      final offset = day.difference(days.first).inDays.clamp(0, span - 1);
      final b = (offset * _buckets ~/ span).clamp(0, _buckets - 1);
      sums[b] += entry.mood! + 2;
      counts[b]++;
    }
    // Empty slices carry the last mood on, so the line doesn't dip to the
    // bottom where nothing was logged
    final points = <double>[];
    double? last;
    for (var i = 0; i < _buckets; i++) {
      if (counts[i] > 0) last = sums[i] / counts[i];
      if (last != null) points.add(last);
    }
    final totals = moodTotals(entries);
    return StatsCard(
      key: const ValueKey('stats-mood-card'),
      title: l10n.tagMoodTitle,
      onOpen: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SparkLine(
            values: points,
            color: Theme.of(context).colorScheme.secondary,
            height: 70,
            max: 4,
          ),
          const SizedBox(height: 10),
          MoodShareBar(counts: totals),
        ],
      ),
    );
  }
}

/// Most used | My tags, then the tiles.
class _TagTilesSection extends StatelessWidget {
  const _TagTilesSection({
    required this.entries,
    required this.days,
    required this.tagsProvider,
    required this.onOpen,
  });

  final List<Entry> entries;
  final StatsDays days;
  final TagsProvider tagsProvider;
  final ValueChanged<Tag> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ValueListenableBuilder<String>(
      valueListenable: MyTags.mode,
      builder: (context, mode, _) => ValueListenableBuilder<List<int>?>(
        valueListenable: MyTags.tags,
        builder: (context, myIds, _) {
          final mostUsed =
              mostUsedTags(entries, tagsProvider.entryTags, tagsProvider.tags);
          if (mostUsed.isEmpty && myIds == null) return const SizedBox();
          final byId = {
            for (final tag in tagsProvider.tags)
              if (tag.id != null) tag.id!: tag
          };
          final mine = mode == 'mine';
          final shown = mine
              ? [
                  for (final id in myIds ?? [for (final t in mostUsed) t.id!])
                    if (byId[id] != null) byId[id]!
                ]
              : mostUsed;
          return Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: SegmentedButton<String>(
                    key: const ValueKey('tag-tiles-switch'),
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(
                          value: 'mostUsed',
                          label: Text(l10n.statsMostUsedTags)),
                      ButtonSegment(
                          value: 'mine', label: Text(l10n.statsMyTags)),
                    ],
                    selected: {mode},
                    onSelectionChanged: (picked) async {
                      // My tags starts as a copy of Most used
                      if (picked.first == 'mine' && myIds == null) {
                        await MyTags.save([for (final t in mostUsed) t.id!]);
                      }
                      await MyTags.setMode(picked.first);
                    },
                  ),
                ),
                const SizedBox(height: 8),
                if (shown.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(l10n.statsMyTagsEmpty,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant)),
                  )
                else
                  TagTileGrid(
                    tiles: [
                      for (final tag in shown)
                        tagTile(tag, entries, tagsProvider.entryTags, days)
                    ],
                    onOpen: onOpen,
                  ),
                if (mine)
                  Center(
                    child: TextButton.icon(
                      key: const ValueKey('customize-my-tags'),
                      icon: const Icon(Icons.tune_rounded),
                      label: Text(l10n.statsCustomizeMyTags),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          allowSnapshotting: false,
                          builder: (_) => CustomizeTagsPage(
                              startWith: [for (final t in shown) t.id!]),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// "Tap a count to explore", small and muted under the counts card.
class _TapHint extends StatelessWidget {
  const _TapHint({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(top: 2, bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.touch_app_outlined, size: 15, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(l10n.statsTapHint,
                style: TextStyle(fontSize: 12.5, color: color)),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            iconSize: 14,
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            icon: Icon(Icons.close_rounded, color: color),
            onPressed: onClose,
          ),
        ],
      ),
    );
  }
}
