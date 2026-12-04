// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

// The numbers behind the 3.7.0.76 Statistics cards: Mood By Day,
// Influences, the tag tiles and the Writing page. Ideas from upstream
// Daily You 3.11.1, written for the fork's own models.

import 'dart:math' as math;

import 'package:daily_you/fork/favourites.dart';
import 'package:daily_you/fork/locations.dart';
import 'package:daily_you/models/entry.dart';
import 'package:daily_you/models/tag.dart';
import 'package:daily_you/stats/entry_stats.dart';
import 'package:daily_you/stats/stats_range.dart';
import 'package:word_count/word_count.dart';

DateTime _day(DateTime t) => DateTime(t.year, t.month, t.day);

/// The days a range covers, first to last (inclusive).
class StatsDays {
  const StatsDays(this.first, this.last);
  final DateTime first;
  final DateTime last;

  int get dayCount => last.difference(first).inDays + 1;

  static StatsDays of(List<Entry> allPast, StatsRange range, int? year,
      {DateTime? now}) {
    final today = _day(now ?? DateTime.now());
    if (range == StatsRange.allTime && year != null) {
      final end = DateTime(year, 12, 31);
      return StatsDays(DateTime(year), end.isAfter(today) ? today : end);
    }
    final months = switch (range) {
      StatsRange.month => 1,
      StatsRange.sixMonths => 6,
      StatsRange.year => 12,
      StatsRange.allTime => 0,
    };
    if (months == 0) {
      if (allPast.isEmpty) return StatsDays(today, today);
      final first = allPast
          .map((e) => e.timeCreate)
          .reduce((a, b) => a.isBefore(b) ? a : b);
      return StatsDays(_day(first), today);
    }
    final start = DateTime(today.year, today.month - months, today.day + 1);
    return StatsDays(start, today);
  }
}

// ------------------------------------------------------------- Mood By Day

class WeekdayMoods {
  WeekdayMoods(this.weekday, this.counts);

  /// DateTime.monday … DateTime.sunday
  final int weekday;

  /// mood (-2…2) → logs
  final Map<int, int> counts;

  int get total => counts.values.fold(0, (a, b) => a + b);

  double? get average {
    if (total == 0) return null;
    var sum = 0;
    counts.forEach((mood, n) => sum += mood * n);
    return sum / total;
  }
}

/// One column per weekday, starting on [firstWeekday] like the calendar.
List<WeekdayMoods> moodByWeekday(List<Entry> entries,
    {int firstWeekday = DateTime.monday}) {
  final byDay = {
    for (var d = 1; d <= 7; d++)
      d: <int, int>{for (var m = -2; m <= 2; m++) m: 0}
  };
  for (final entry in entries) {
    final mood = entry.mood;
    if (mood == null) continue;
    byDay[entry.timeCreate.weekday]![mood.clamp(-2, 2)] =
        byDay[entry.timeCreate.weekday]![mood.clamp(-2, 2)]! + 1;
  }
  return [
    for (var i = 0; i < 7; i++)
      WeekdayMoods(((firstWeekday - 1 + i) % 7) + 1,
          byDay[((firstWeekday - 1 + i) % 7) + 1]!),
  ];
}

// --------------------------------------------------------------- Influences

class Influence {
  const Influence({
    required this.tag,
    required this.without,
    required this.withTag,
    required this.daysWith,
  });

  final Tag tag;

  /// Average mood (-2…2) on days without / with the tag
  final double without;
  final double withTag;
  final int daysWith;

  double get swing => withTag - without;
}

/// One log for Influences: its mood (0…4, lowest first, as upstream),
/// its label tags and its tracker values.
typedef InfluenceSample = ({
  double? mood,
  Set<int> labelTagIds,
  Map<int, double> trackerValues,
});

typedef SampleMeasure = double? Function(InfluenceSample sample);

/// Logs that have at least one tag, as Influences samples.
List<InfluenceSample> influenceSamples(
    List<Entry> entries, List<EntryTag> entryTags, List<Tag> tags) {
  final tagById = {for (final t in tags) t.id: t};
  final usesByEntry = <int, List<EntryTag>>{};
  for (final use in entryTags) {
    (usesByEntry[use.entryId] ??= []).add(use);
  }
  return [
    for (final entry in entries)
      if (usesByEntry[entry.id]?.isNotEmpty ?? false)
        _sampleOf(entry, usesByEntry[entry.id]!, tagById),
  ];
}

InfluenceSample _sampleOf(
    Entry entry, List<EntryTag> uses, Map<int?, Tag> tagById) {
  final labels = <int>{};
  final values = <int, double>{};
  for (final use in uses) {
    final tag = tagById[use.tagId];
    if (tag == null) continue;
    if (tag.tagType == TagType.label) {
      labels.add(tag.id!);
    } else if (double.tryParse(use.value ?? '') case final value?) {
      values[tag.id!] = value;
    }
  }
  return (
    mood: entry.mood == null ? null : (entry.mood! + 2).toDouble(),
    labelTagIds: labels,
    trackerValues: values,
  );
}

/// Influences (upstream 3.11.1's rules): label tags whose logs differ
/// clearly in [measureOf] from logs without them. At least 8 logs each
/// side, Welch t >= 2, and a big enough swing for how consistent it is.
/// Strongest first, at most 10.
const int minimumInfluenceSamples = 8;
const int maximumInfluences = 10;
const List<({double swing, double correlation})> _thresholds = [
  (swing: 0.3, correlation: 0),
  (swing: 0.2, correlation: 0.5),
  (swing: 0.1, correlation: 0.7),
];

List<Influence> tagInfluences(
  List<InfluenceSample> samples,
  List<Tag> tags,
  SampleMeasure measureOf, {
  int? excludedTagId,
  double? scaleRange,
  bool requireDistinctLevels = false,
}) {
  final measured = [for (final s in samples) measureOf(s)].nonNulls.toList();
  if (measured.isEmpty) return const [];
  final range =
      scaleRange ?? measured.reduce(math.max) - measured.reduce(math.min);
  if (range <= 0) return const [];
  final results = <Influence>[];
  for (final tag in tags) {
    // ⭐ Favourite counts too, as in upstream
    if (tag.id == null ||
        tag.id == excludedTagId ||
        tag.tagType != TagType.label) {
      continue;
    }
    final present = <double>[], absent = <double>[];
    for (final s in samples) {
      final value = measureOf(s);
      if (value == null) continue;
      (s.labelTagIds.contains(tag.id) ? present : absent).add(value);
    }
    if (present.length < minimumInfluenceSamples ||
        absent.length < minimumInfluenceSamples) {
      continue;
    }
    final p = _meanVar(present), a = _meanVar(absent);
    final swing = (p.$1 - a.$1).abs() / range;
    if (swing < _thresholds.last.swing) continue;
    if (requireDistinctLevels && p.$1.round() == a.$1.round()) continue;
    final se = math.sqrt(p.$2 / present.length + a.$2 / absent.length);
    final t = se == 0 ? double.infinity : (p.$1 - a.$1).abs() / se;
    if (t < 2) continue;
    final all = [...present, ...absent];
    final mean = all.reduce((x, y) => x + y) / all.length;
    final spread = math.sqrt(
        all.fold(0.0, (sum, v) => sum + (v - mean) * (v - mean)) / all.length);
    final correlation = spread == 0
        ? 0.0
        : (p.$1 - a.$1).abs() *
            math.sqrt(present.length * absent.length) /
            (all.length * spread);
    if (!_thresholds
        .any((th) => swing >= th.swing && correlation >= th.correlation)) {
      continue;
    }
    results.add(Influence(
        tag: tag, without: a.$1, withTag: p.$1, daysWith: present.length));
  }
  results.sort((x, y) => y.swing.abs().compareTo(x.swing.abs()));
  return results.take(maximumInfluences).toList();
}

/// Influences Mood. Values are mood positions 0…4 (lowest first).
List<Influence> moodInfluences(
        List<Entry> entries, List<EntryTag> entryTags, List<Tag> tags) =>
    tagInfluences(
      influenceSamples(entries, entryTags, tags),
      tags,
      (s) => s.mood,
      scaleRange: 4,
      requireDistinctLevels: true,
    );

// ------------------------------------------------------- Tag page headline

/// A label tag over a range (upstream 3.11.1's LabelSummary): days with a
/// log that have the tag, days with a log that don't, longest run.
class LabelSummary {
  const LabelSummary({
    required this.daysPresent,
    required this.daysAbsent,
    required this.bestStreak,
    required this.trendPoints,
    required this.presentDays,
  });

  final int daysPresent;
  final int daysAbsent;
  final int bestStreak;

  /// Change in % of days against the range before, or null
  final int? trendPoints;
  final Set<DateTime> presentDays;

  double get presentFraction => daysPresent + daysAbsent == 0
      ? 0
      : daysPresent / (daysPresent + daysAbsent);
}

class TrackerSummary {
  const TrackerSummary({
    required this.average,
    required this.highest,
    required this.lowest,
    required this.daysLogged,
    required this.trend,
  });

  final double? average;
  final double? highest;
  final double? lowest;
  final int daysLogged;
  final double? trend;
}

/// The same length of time just before [days], for trends. Null for All
/// Time; the year before for a picked year.
StatsDays? priorDays(StatsDays days, StatsRange range, int? year) {
  if (range == StatsRange.allTime && year == null) return null;
  if (year != null) {
    return StatsDays(DateTime(year - 1), DateTime(year - 1, 12, 31));
  }
  final count = days.dayCount;
  return StatsDays(
    DateTime(days.first.year, days.first.month, days.first.day - count),
    DateTime(days.first.year, days.first.month, days.first.day - 1),
  );
}

const int _minimumPriorDaysForTrend = 5;

bool _within(DateTime day, StatsDays days) =>
    !day.isBefore(days.first) && !day.isAfter(days.last);

/// Logged days in [days]: day → that day's entries.
Map<DateTime, List<Entry>> _loggedDays(List<Entry> all, StatsDays days) {
  final byDay = <DateTime, List<Entry>>{};
  for (final entry in all) {
    final day = _day(entry.timeCreate);
    if (_within(day, days)) (byDay[day] ??= []).add(entry);
  }
  return byDay;
}

LabelSummary labelSummary(List<Entry> allPast, List<EntryTag> entryTags,
    int tagId, StatsDays days, StatsDays? prior) {
  final ids = entryIdsWithTag(entryTags, tagId);
  ({int present, int logged, List<DateTime> presentDays}) count(StatsDays d) {
    final logged = _loggedDays(allPast, d);
    final present = [
      for (final MapEntry(key: day, value: list) in logged.entries)
        if (list.any((e) => ids.contains(e.id))) day
    ]..sort();
    return (
      present: present.length,
      logged: logged.length,
      presentDays: present
    );
  }

  final now = count(days);
  int? trend;
  if (prior != null && now.logged > 0) {
    final before = count(prior);
    if (before.logged >= _minimumPriorDaysForTrend) {
      final points =
          ((now.present / now.logged - before.present / before.logged) * 100)
              .round();
      trend = points == 0 ? null : points;
    }
  }
  return LabelSummary(
    daysPresent: now.present,
    daysAbsent: now.logged - now.present,
    bestStreak: _longestRun(now.presentDays),
    trendPoints: trend,
    presentDays: now.presentDays.toSet(),
  );
}

TrackerSummary trackerSummary(List<Entry> allPast, List<EntryTag> entryTags,
    int tagId, StatsDays days, StatsDays? prior) {
  List<double> dayValues(StatsDays d) {
    final byEntry = trackerValuesByEntry(allPast, entryTags, tagId);
    final perDay = <DateTime, List<double>>{};
    for (final entry in allPast) {
      final day = _day(entry.timeCreate);
      final value = byEntry[entry.id];
      if (value != null && _within(day, d)) (perDay[day] ??= []).add(value);
    }
    return [
      for (final list in perDay.values)
        list.reduce((a, b) => a + b) / list.length
    ];
  }

  double mean(List<double> xs) => xs.reduce((a, b) => a + b) / xs.length;
  final values = dayValues(days);
  double? trend;
  if (prior != null && values.isNotEmpty) {
    final before = dayValues(prior);
    if (before.length >= _minimumPriorDaysForTrend) {
      final change = ((mean(values) - mean(before)) * 10).round() / 10;
      trend = change == 0 ? null : change;
    }
  }
  return TrackerSummary(
    average: values.isEmpty ? null : mean(values),
    highest: values.isEmpty ? null : values.reduce(math.max),
    lowest: values.isEmpty ? null : values.reduce(math.min),
    daysLogged: values.length,
    trend: trend,
  );
}

int _longestRun(List<DateTime> sortedDays) {
  var longest = 0, run = 0;
  DateTime? previous;
  for (final day in sortedDays) {
    run = previous != null &&
            DateTime(previous.year, previous.month, previous.day + 1) == day
        ? run + 1
        : 1;
    longest = math.max(longest, run);
    previous = day;
  }
  return longest;
}

(double, double) _meanVar(List<double> xs) {
  final mean = xs.reduce((a, b) => a + b) / xs.length;
  if (xs.length < 2) return (mean, 0);
  var sum = 0.0;
  for (final x in xs) {
    sum += (x - mean) * (x - mean);
  }
  return (mean, sum / (xs.length - 1));
}

// ---------------------------------------------------------------- Tag tiles

class TagTileData {
  const TagTileData({
    required this.tag,
    required this.daysUsed,
    required this.share,
    required this.buckets,
  });

  final Tag tag;
  final int daysUsed;

  /// Share of the range's days with this tag, 0…1
  final double share;

  /// Days used in 12 equal slices of the range, oldest first
  final List<int> buckets;
}

const int tagTileCount = 6;
const int tileBucketCount = 12;

TagTileData tagTile(
    Tag tag, List<Entry> entries, List<EntryTag> entryTags, StatsDays days) {
  final ids = entryIdsWithTag(entryTags, tag.id!);
  final used = <DateTime>{};
  for (final entry in entries) {
    if (ids.contains(entry.id)) used.add(_day(entry.timeCreate));
  }
  final buckets = List.filled(tileBucketCount, 0);
  final span = math.max(1, days.dayCount);
  for (final day in used) {
    final offset = day.difference(days.first).inDays.clamp(0, span - 1);
    buckets[(offset * tileBucketCount ~/ span).clamp(0, tileBucketCount - 1)]++;
  }
  return TagTileData(
    tag: tag,
    daysUsed: used.length,
    share: used.length / span,
    buckets: buckets,
  );
}

/// The tags used on the most days in the range (⭐ Favourite left out).
List<Tag> mostUsedTags(
    List<Entry> entries, List<EntryTag> entryTags, List<Tag> tags,
    {int count = tagTileCount}) {
  final dayOfEntry = {
    for (final e in entries)
      if (e.id != null) e.id!: _day(e.timeCreate)
  };
  final daysByTag = <int, Set<DateTime>>{};
  for (final entryTag in entryTags) {
    final day = dayOfEntry[entryTag.entryId];
    if (day != null) (daysByTag[entryTag.tagId] ??= {}).add(day);
  }
  final ranked = tags
      .where((t) =>
          t.id != null &&
          !Favourites.isFavouriteTag(t) &&
          (daysByTag[t.id]?.isNotEmpty ?? false))
      .toList()
    ..sort((a, b) {
      final byDays = daysByTag[b.id]!.length.compareTo(daysByTag[a.id]!.length);
      return byDays != 0 ? byDays : a.name.compareTo(b.name);
    });
  return ranked.take(count).toList();
}

// ------------------------------------------------------------------ Writing

class WritingSummary {
  const WritingSummary({
    required this.words,
    required this.logs,
    required this.daysWritten,
    required this.days,
    required this.writtenDays,
    required this.longest,
    required this.longestWords,
    required this.weekdayLogs,
    required this.wordBuckets,
    required this.logBuckets,
    required this.wordsPerLogBuckets,
  });

  final int words;
  final int logs;
  final int daysWritten;
  final StatsDays days;
  final Set<DateTime> writtenDays;
  final Entry? longest;
  final int longestWords;

  /// Logs per weekday, DateTime.monday … DateTime.sunday
  final Map<int, int> weekdayLogs;
  final List<double> wordBuckets;
  final List<double> logBuckets;
  final List<double> wordsPerLogBuckets;

  int get wordsPerLog => logs == 0 ? 0 : (words / logs).round();
  double get dayShare => days.dayCount == 0 ? 0 : daysWritten / days.dayCount;

  /// The weekdays with the most logs (ties all count)
  List<int> get busiestWeekdays {
    if (logs == 0) return const [];
    final most = weekdayLogs.values.reduce(math.max);
    return [
      for (var d = 1; d <= 7; d++)
        if (weekdayLogs[d] == most) d
    ];
  }
}

const int writingBucketCount = 24;

WritingSummary writingSummary(List<Entry> entries, StatsDays days) {
  var words = 0;
  Entry? longest;
  var longestWords = 0;
  final written = <DateTime>{};
  final weekday = {for (var d = 1; d <= 7; d++) d: 0};
  final wordB = List<double>.filled(writingBucketCount, 0);
  final logB = List<double>.filled(writingBucketCount, 0);
  final span = math.max(1, days.dayCount);
  for (final entry in entries) {
    final int count = wordsCount(entry.body).toInt();
    words += count;
    if (count > longestWords) {
      longestWords = count;
      longest = entry;
    }
    final day = _day(entry.timeCreate);
    written.add(day);
    weekday[day.weekday] = weekday[day.weekday]! + 1;
    final offset = day.difference(days.first).inDays.clamp(0, span - 1);
    final b =
        (offset * writingBucketCount ~/ span).clamp(0, writingBucketCount - 1);
    wordB[b] += count;
    logB[b] += 1;
  }
  return WritingSummary(
    words: words,
    logs: entries.length,
    daysWritten: written.length,
    days: days,
    writtenDays: written,
    longest: longest,
    longestWords: longestWords,
    weekdayLogs: weekday,
    wordBuckets: wordB,
    logBuckets: logB,
    wordsPerLogBuckets: [
      for (var i = 0; i < writingBucketCount; i++)
        logB[i] == 0 ? 0 : wordB[i] / logB[i]
    ],
  );
}

/// The last [count] days, oldest first, today last: was there a log?
List<bool> recentDaysWritten(List<Entry> entries,
    {int count = 14, DateTime? now}) {
  final today = _day(now ?? DateTime.now());
  final written = {for (final e in entries) _day(e.timeCreate)};
  return [
    for (var i = count - 1; i >= 0; i--)
      written.contains(DateTime(today.year, today.month, today.day - i))
  ];
}
