// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

// The Writing page (3.7.0.76), from Statistics' top card. Ported from
// upstream Daily You 3.11.1: streak card, day heatmap and writing tiles.

import 'package:daily_you/fork/future_entries.dart';
import 'package:daily_you/fork/stats/explore_pages.dart';
import 'package:daily_you/fork/stats/stats_cards.dart';
import 'package:daily_you/fork/stats/stats_counts.dart';
import 'package:daily_you/fork/stats/stats_insights.dart';
import 'package:daily_you/fork/stats/stats_scope.dart';
import 'package:daily_you/fork/stats/stats_year.dart';
import 'package:daily_you/l10n/generated/app_localizations.dart';
import 'package:daily_you/providers/entries_provider.dart';
import 'package:daily_you/stats/entry_stats.dart';
import 'package:daily_you/stats/streaks.dart';
import 'package:daily_you/time_manager.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class WritingPage extends StatelessWidget {
  const WritingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final entriesProvider = Provider.of<EntriesProvider>(context);
    final past = FutureEntries.past(entriesProvider.entries);
    final streaks = calculateStreaks(past);
    final yearCounts = entryCountsByYear(past);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.statsWritingTitle)),
      body: ValueListenableBuilder<StatsWindow>(
        valueListenable: StatsScope.window,
        builder: (context, window, _) {
          final entries = entriesForStats(past, window.range, window.year);
          final days = StatsDays.of(past, window.range, window.year);
          final summary = writingSummary(entries, days);
          return ListView(
            padding: const EdgeInsets.fromLTRB(6, 0, 6, 16),
            children: [
              _StreakCard(
                streak: streaks.current,
                longest: streaks.longest,
                greatDays: greatDayCount(past),
                recent: recentDaysWritten(past),
              ),
              const SizedBox(height: 4),
              StatsRangeControls(yearCounts: yearCounts),
              _DayHeatmap(
                key: ValueKey(window),
                summary: summary,
                firstWeekday: StatsScope.firstWeekday(context),
              ),
              const SizedBox(height: 4),
              _WritingTiles(summary: summary),
            ],
          );
        },
      ),
    );
  }
}

void _push(BuildContext context, Widget page) => Navigator.of(context)
    .push(MaterialPageRoute(builder: (_) => page, allowSnapshotting: false));

// ------------------------------------------------------------ Streak card

class _StreakCard extends StatelessWidget {
  const _StreakCard({
    required this.streak,
    required this.longest,
    required this.greatDays,
    required this.recent,
  });

  final int streak;
  final int longest;
  final int greatDays;
  final List<bool> recent;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final accent = theme.colorScheme.primary;
    Widget pill(IconData icon, String text) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 15, color: accent),
            const SizedBox(width: 5),
            Text(text, style: const TextStyle(fontSize: 12)),
          ]),
        );
    return StatsCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: accent.withValues(alpha: 0.16),
                ),
                child: Icon(Icons.local_fire_department_rounded,
                    size: 34, color: accent),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(NumberFormat.decimalPattern().format(streak),
                        style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: accent,
                            height: 1.1)),
                    Text(l10n.statsDayStreak,
                        style: TextStyle(
                            color: theme.colorScheme.onSurfaceVariant)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 6, children: [
            pill(Icons.history_rounded, l10n.statsLongestStreakPill(longest)),
            pill(Icons.mood_rounded, l10n.statsGreatDaysPill(greatDays)),
          ]),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 0; i < recent.length; i++)
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: recent[i]
                        ? accent
                        : theme.colorScheme.surfaceContainerHighest,
                    border: i == recent.length - 1
                        ? Border.all(
                            color: theme.colorScheme.onSurface, width: 2)
                        : null,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- Heatmap

/// "X of Y Days": a square per day, a month a page, swipe back in time.
class _DayHeatmap extends StatefulWidget {
  const _DayHeatmap(
      {super.key, required this.summary, required this.firstWeekday});

  final WritingSummary summary;
  final int firstWeekday;

  @override
  State<_DayHeatmap> createState() => _DayHeatmapState();
}

class _DayHeatmapState extends State<_DayHeatmap> {
  late final List<DateTime> _months;
  late final PageController _controller;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    final days = widget.summary.days;
    _months = [
      for (var m = DateTime(days.last.year, days.last.month);
          !m.isBefore(DateTime(days.first.year, days.first.month));
          m = DateTime(m.year, m.month - 1))
        m
    ];
    _controller = PageController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final summary = widget.summary;
    final locale = TimeManager.currentLocale(context);
    final month = _months[_page];
    return StatsCard(
      title: l10n.statsDaysOfDays(summary.daysWritten, summary.days.dayCount),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left_rounded),
                onPressed: _page < _months.length - 1
                    ? () => _controller.nextPage(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOut)
                    : null,
              ),
              Expanded(
                child: Text(DateFormat.yMMMM(locale).format(month),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right_rounded),
                onPressed: _page > 0
                    ? () => _controller.previousPage(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOut)
                    : null,
              ),
            ],
          ),
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Text(
                    DateFormat.E(locale)
                        .format(DateTime(
                            2024, 1, ((widget.firstWeekday - 1 + i) % 7) + 1))
                        .characters
                        .first,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 11,
                        color: theme.colorScheme.onSurfaceVariant),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 6 * 34,
            child: PageView.builder(
              controller: _controller,
              reverse: true,
              itemCount: _months.length,
              onPageChanged: (page) => setState(() => _page = page),
              itemBuilder: (context, index) => _MonthGrid(
                month: _months[index],
                firstWeekday: widget.firstWeekday,
                summary: summary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid(
      {required this.month, required this.firstWeekday, required this.summary});

  final DateTime month;
  final int firstWeekday;
  final WritingSummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = theme.colorScheme.primary;
    final lead = (month.weekday - firstWeekday + 7) % 7;
    final length = DateUtils.getDaysInMonth(month.year, month.month);
    final today = DateUtils.dateOnly(DateTime.now());
    return Column(
      children: [
        for (var week = 0; week < 6; week++)
          Expanded(
            child: Row(
              children: [
                for (var col = 0; col < 7; col++)
                  Expanded(
                    child: Builder(builder: (context) {
                      final n = week * 7 + col - lead + 1;
                      if (n < 1 || n > length) return const SizedBox();
                      final day = DateTime(month.year, month.month, n);
                      final inRange = !day.isBefore(summary.days.first) &&
                          !day.isAfter(summary.days.last);
                      final written = summary.writtenDays.contains(day);
                      return Padding(
                        padding: const EdgeInsets.all(2.5),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(6),
                          onTap: written ? () => openDay(context, day) : null,
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(6),
                              color: written
                                  ? accent
                                  : theme.colorScheme.surfaceContainerHighest
                                      .withValues(alpha: inRange ? 1 : 0.35),
                              border: day == today
                                  ? Border.all(
                                      color: theme.colorScheme.onSurface,
                                      width: 2)
                                  : null,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

// ------------------------------------------------------------------ Tiles

class _WritingTiles extends StatelessWidget {
  const _WritingTiles({required this.summary});

  final WritingSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final accent = theme.colorScheme.primary;
    final number = NumberFormat.decimalPattern();
    final locale = TimeManager.currentLocale(context);
    final muted =
        TextStyle(fontSize: 12, color: theme.colorScheme.onSurfaceVariant);

    Widget tile(String key, String title, String value, Widget chart,
            {VoidCallback? onTap, String? note}) =>
        Card.filled(
          key: ValueKey('writing-tile-$key'),
          margin: EdgeInsets.zero,
          color: theme.colorScheme.surfaceContainerLow,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Expanded(child: Text(title, style: muted)),
                    if (onTap != null)
                      Icon(Icons.chevron_right_rounded,
                          size: 16, color: theme.colorScheme.onSurfaceVariant),
                  ]),
                  const SizedBox(height: 2),
                  Text(value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold)),
                  if (note != null)
                    Text(note,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: muted),
                  const SizedBox(height: 8),
                  chart,
                ],
              ),
            ),
          ),
        );

    final busiest = summary.busiestWeekdays;
    final weekdays = [
      for (var i = 0; i < 7; i++)
        ((StatsScope.firstWeekday(context) - 1 + i) % 7) + 1
    ];
    final tiles = <Widget>[
      tile(
        'words',
        l10n.statsWordsTile,
        number.format(summary.words),
        SparkLine(values: summary.wordBuckets, color: accent),
        onTap: () => _push(context, const MostUsedWordsPage()),
      ),
      tile(
        'logs',
        l10n.statsLogsTile,
        number.format(summary.logs),
        SparkBars(values: summary.logBuckets, color: accent),
        onTap: () => _push(context, const StatsGalleryPage()),
      ),
      tile(
        'words-per-log',
        l10n.statsWordsPerLogTile,
        number.format(summary.wordsPerLog),
        SparkLine(values: summary.wordsPerLogBuckets, color: accent),
      ),
      tile(
        'days-logged',
        l10n.statsDaysLoggedTile,
        '${(summary.dayShare * 100).round()}%',
        Padding(
          padding: const EdgeInsets.only(top: 18, bottom: 14),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: summary.dayShare.clamp(0, 1).toDouble(),
              minHeight: 10,
              color: accent,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
            ),
          ),
        ),
        note: l10n.statsDaysOfDays(summary.daysWritten, summary.days.dayCount),
        onTap: () => _push(context, const YourDaysPage()),
      ),
      tile(
        'longest',
        l10n.statsLongestLogTile,
        l10n.statsLongestLogWords(summary.longestWords),
        const SizedBox(height: 26),
        note: summary.longest == null
            ? null
            : DateFormat.yMMMd(locale).format(summary.longest!.timeCreate),
        onTap: summary.longest == null
            ? null
            : () => openEntry(context, summary.longest!),
      ),
      tile(
        'active-day',
        l10n.statsMostActiveDayTile(busiest.length),
        busiest.isEmpty
            ? '–'
            : busiest
                .map((d) => DateFormat.E(locale).format(DateTime(2024, 1, d)))
                .join(', '),
        SparkBars(
          values: [
            for (final d in weekdays) (summary.weekdayLogs[d] ?? 0).toDouble()
          ],
          color: accent,
        ),
      ),
    ];
    return LayoutBuilder(builder: (context, size) {
      final width = (size.maxWidth - 8) / 2;
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [for (final t in tiles) SizedBox(width: width, child: t)],
      );
    });
  }
}
