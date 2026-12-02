// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

// One range for every Statistics page (3.7.0.76): the 1 Month … All Time
// pills and the All years button. Pick on any page, the others follow.

import 'package:daily_you/config_provider.dart';
import 'package:daily_you/fork/stats/stats_year.dart';
import 'package:daily_you/models/entry.dart';
import 'package:daily_you/stats/stats_range.dart';
import 'package:daily_you/widgets/stat_range_selector.dart';
import 'package:material_ui/material_ui.dart';

@immutable
class StatsWindow {
  const StatsWindow(this.range, this.year);

  final StatsRange range;

  /// One calendar year, picked with All years ▾ (it goes with All Time)
  final int? year;

  @override
  bool operator ==(Object other) =>
      other is StatsWindow && other.range == range && other.year == year;

  @override
  int get hashCode => Object.hash(range, year);
}

class StatsScope {
  StatsScope._();

  static const _rangeToString = {
    StatsRange.month: 'month',
    StatsRange.sixMonths: 'sixMonths',
    StatsRange.year: 'year',
    StatsRange.allTime: 'allTime',
  };

  static StatsRange _saved() {
    final saved = ConfigProvider.instance.get(Settings.statsRange);
    for (final entry in _rangeToString.entries) {
      if (entry.value == saved) return entry.key;
    }
    return StatsRange.allTime;
  }

  static ValueNotifier<StatsWindow>? _window;

  /// The range shown on every Statistics page. The range is remembered;
  /// a picked year is not (as before).
  static ValueNotifier<StatsWindow> get window =>
      _window ??= ValueNotifier(StatsWindow(_saved(), null));

  static void setRange(StatsRange range) {
    window.value = StatsWindow(range, null);
    ConfigProvider.instance.set(Settings.statsRange, _rangeToString[range]!);
  }

  /// A year goes with All Time; no year goes back to plain All Time.
  static void setYear(int? year) {
    window.value = StatsWindow(StatsRange.allTime, year);
    ConfigProvider.instance
        .set(Settings.statsRange, _rangeToString[StatsRange.allTime]!);
  }

  /// The weekday (DateTime.monday…sunday) the calendar's weeks start on.
  static int firstWeekday(BuildContext context) =>
      ConfigProvider.instance.getFirstDayOfWeekIndex(context) + 1;

  static List<Entry> entriesIn(List<Entry> past) =>
      entriesForStats(past, window.value.range, window.value.year);

  /// Tests start from a clean slate.
  @visibleForTesting
  static void reset() => _window = null;
}

/// The range pills with All years ▾ under them, for any Statistics page.
class StatsRangeControls extends StatelessWidget {
  const StatsRangeControls({
    super.key,
    required this.yearCounts,
    this.extra = const [],
  });

  final Map<int, int> yearCounts;

  /// Page's own buttons, shown beside All years
  final List<Widget> extra;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<StatsWindow>(
      valueListenable: StatsScope.window,
      builder: (context, window, _) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          StatsRangeSelector(
            key: ValueKey(window),
            statsRange: window.range,
            onSelectionChanged: StatsScope.setRange,
          ),
          if (yearCounts.length > 1 || extra.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                if (yearCounts.length > 1)
                  StatsYearButton(
                    year: window.year,
                    counts: yearCounts,
                    onChanged: StatsScope.setYear,
                  ),
                ...extra,
              ],
            ),
          ],
        ],
      ),
    );
  }
}
