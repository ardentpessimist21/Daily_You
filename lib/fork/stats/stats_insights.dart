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

/// The fewest days on each side before a tag is shown (as upstream)
const int minimumInfluenceDays = 8;
const int maximumInfluences = 10;

/// How each tag goes with mood: average mood on days with it against days
/// without. Only tags with enough days on both sides and a clear
/// difference (Welch t ≥ 2) are shown, strongest first.
List<Influence> moodInfluences(
  List<Entry> entries,
  List<EntryTag> entryTags,
  List<Tag> tags,
) {
  // One mood per day: the average of that day's logs
  final dayMoods = <DateTime, List<int>>{};
  final dayOfEntry = <int, DateTime>{};
  for (final entry in entries) {
    final day = _day(entry.timeCreate);
    if (entry.id != null) dayOfEntry[entry.id!] = day;
    if (entry.mood != null) (dayMoods[day] ??= []).add(entry.mood!);
  }
  if (dayMoods.length < minimumInfluenceDays * 2) return const [];
  final moodOfDay = {
    for (final MapEntry(key: day, value: moods) in dayMoods.entries)
      day: moods.reduce((a, b) => a + b) / moods.length,
  };

  final daysByTag = <int, Set<DateTime>>{};
  for (final entryTag in entryTags) {
    final day = dayOfEntry[entryTag.entryId];
    if (day == null) continue;
    (daysByTag[entryTag.tagId] ??= {}).add(day);
  }

  final results = <Influence>[];
  for (final tag in tags) {
    if (tag.id == null || Favourites.isFavouriteTag(tag)) continue;
    final days = daysByTag[tag.id];
    if (days == null) continue;
    final withMoods = <double>[], withoutMoods = <double>[];
    moodOfDay.forEach((day, mood) =>
        (days.contains(day) ? withMoods : withoutMoods).add(mood));
    if (withMoods.length < minimumInfluenceDays ||
        withoutMoods.length < minimumInfluenceDays) {
      continue;
    }
    final a = _meanVar(withMoods), b = _meanVar(withoutMoods);
    final se = math.sqrt(a.$2 / withMoods.length + b.$2 / withoutMoods.length);
    final diff = a.$1 - b.$1;
    final t = se == 0 ? (diff == 0 ? 0 : double.infinity) : diff.abs() / se;
    if (t < 2 || diff.abs() < 0.1) continue;
    results.add(Influence(
        tag: tag, without: b.$1, withTag: a.$1, daysWith: withMoods.length));
  }
  results.sort((x, y) => y.swing.abs().compareTo(x.swing.abs()));
  return results.take(maximumInfluences).toList();
}

/// Mood on days with and without one tag, whether or not it's clear-cut
/// (for that tag's own page). Null without enough days on both sides.
Influence? moodWithTag(List<Entry> entries, List<EntryTag> entryTags, Tag tag) {
  final ids = entryIdsWithTag(entryTags, tag.id!);
  final withMoods = <double>[], withoutMoods = <double>[];
  final dayMoods = <DateTime, (List<int>, bool)>{};
  for (final entry in entries) {
    if (entry.mood == null) continue;
    final day = _day(entry.timeCreate);
    final slot = dayMoods[day] ?? (<int>[], false);
    slot.$1.add(entry.mood!);
    dayMoods[day] = (slot.$1, slot.$2 || ids.contains(entry.id));
  }
  for (final (moods, tagged) in dayMoods.values) {
    final mood = moods.reduce((a, b) => a + b) / moods.length;
    (tagged ? withMoods : withoutMoods).add(mood);
  }
  if (withMoods.length < 2 || withoutMoods.length < 2) return null;
  return Influence(
    tag: tag,
    without: _meanVar(withoutMoods).$1,
    withTag: _meanVar(withMoods).$1,
    daysWith: withMoods.length,
  );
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
