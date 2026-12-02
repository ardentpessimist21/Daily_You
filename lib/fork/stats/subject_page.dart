// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

// The Mood page (3.7.0.76), opened from the Mood card's ›. Its Mood ▾
// picks a label or tracker instead, and a tag tile opens it already set to
// that tag. Charts from the old Statistics page plus upstream 3.11.1's
// Mood Summary, Mood By Day and Influences Mood.

import 'package:daily_you/config_provider.dart';
import 'package:daily_you/fork/future_entries.dart';
import 'package:daily_you/fork/stats/mood_cleanup.dart';
import 'package:daily_you/fork/stats/stats_cards.dart';
import 'package:daily_you/fork/stats/stats_insights.dart';
import 'package:daily_you/fork/stats/stats_scope.dart';
import 'package:daily_you/fork/stats/stats_year.dart';
import 'package:daily_you/l10n/generated/app_localizations.dart';
import 'package:daily_you/models/entry.dart';
import 'package:daily_you/models/stats_subject.dart';
import 'package:daily_you/models/tag.dart';
import 'package:daily_you/models/tag_icon_type.dart';
import 'package:daily_you/providers/entries_provider.dart';
import 'package:daily_you/providers/tags_provider.dart';
import 'package:daily_you/stats/entry_stats.dart';
import 'package:daily_you/utils/bucket_combiner.dart';
import 'package:daily_you/utils/chart_y_range.dart';
import 'package:daily_you/utils/tag_visuals.dart';
import 'package:daily_you/widgets/app_dialog.dart';
import 'package:daily_you/widgets/distribution_chart.dart';
import 'package:daily_you/widgets/label_summary_card.dart';
import 'package:daily_you/widgets/mood_icon.dart';
import 'package:daily_you/widgets/tag_icon_glyph.dart';
import 'package:daily_you/widgets/tag_picker_dialog.dart';
import 'package:daily_you/widgets/value_by_day_chart.dart';
import 'package:daily_you/widgets/value_over_time_chart.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Opens the Mood page, or a tag's own page.
void openSubjectPage(BuildContext context, [Tag? tag]) {
  final subject = tag == null
      ? null
      : tag.tagType == TagType.tracker
          ? TrackerSubject(tag)
          : LabelSubject(tag);
  Navigator.of(context).push(MaterialPageRoute(
    builder: (_) => SubjectStatsPage(subject: subject),
    allowSnapshotting: false,
  ));
}

class SubjectStatsPage extends StatefulWidget {
  const SubjectStatsPage({super.key, this.subject});

  /// A tag picked from a tile; null opens Mood (or what Mood ▾ last picked).
  final StatsSubject? subject;

  @override
  State<SubjectStatsPage> createState() => _SubjectStatsPageState();
}

class _SubjectStatsPageState extends State<SubjectStatsPage> {
  late String _subjectConfig;

  @override
  void initState() {
    super.initState();
    _subjectConfig = widget.subject?.toConfigString() ?? 'mood';
  }

  @override
  Widget build(BuildContext context) {
    final entriesProvider = Provider.of<EntriesProvider>(context);
    final tagsProvider = Provider.of<TagsProvider>(context);
    final subject =
        StatsSubject.fromConfigString(_subjectConfig, tagsProvider.tags);
    final past = FutureEntries.past(entriesProvider.entries);
    final yearCounts = entryCountsByYear(past);

    return Scaffold(
      appBar: AppBar(
        title: _SubjectButton(
          subject: subject,
          onSelected: (type) => _onSubjectTypeSelected(context, type),
        ),
        centerTitle: true,
        actions: [
          if (subject is MoodSubject)
            IconButton(
              key: const ValueKey('mood-cleanup-open'),
              tooltip: AppLocalizations.of(context)!.statsMoodCleanupTitle,
              icon: const Icon(Icons.fact_check_outlined),
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  allowSnapshotting: false,
                  builder: (_) => const MoodCleanupPage())),
            ),
        ],
      ),
      body: ValueListenableBuilder<StatsWindow>(
        valueListenable: StatsScope.window,
        builder: (context, window, _) {
          final entries = entriesForStats(past, window.range, window.year);
          final yearStart = window.year == null ? null : DateTime(window.year!);
          final yearEnd = window.year == null
              ? null
              : DateTime(window.year!, 12, 31, 23, 59, 59);
          return ListView(
            padding: const EdgeInsets.fromLTRB(2, 0, 2, 16),
            children: [
              StatsRangeControls(yearCounts: yearCounts),
              ...switch (subject) {
                MoodSubject() => _moodCharts(
                    context, entries, tagsProvider, yearStart, yearEnd),
                TrackerSubject(tag: final tag) => _trackerCharts(
                    context, entries, tagsProvider, tag, yearStart, yearEnd),
                LabelSubject(tag: final tag) => _labelCharts(
                    context, entries, tagsProvider, tag, yearStart, yearEnd),
              },
            ],
          );
        },
      ),
    );
  }

  Future<void> _onSubjectTypeSelected(BuildContext context, String type) async {
    if (type == 'mood') {
      _apply(const MoodSubject());
      return;
    }
    final tag = await showAppDialog<Tag>(
      context: context,
      builder: (_) => TagPickerDialog(
        mode: TagPickerMode.selectSingle,
        tagTypeFilter: type == 'label' ? TagType.label : TagType.tracker,
      ),
    );
    if (tag == null) return;
    _apply(type == 'label' ? LabelSubject(tag) : TrackerSubject(tag));
  }

  void _apply(StatsSubject subject) {
    setState(() => _subjectConfig = subject.toConfigString());
    ConfigProvider.instance.set(Settings.statsSubject, _subjectConfig);
  }

  static const _moodRange = FixedYRange(minY: -2, maxY: 2, interval: 1);

  List<Widget> _moodCharts(BuildContext context, List<Entry> entries,
      TagsProvider tagsProvider, DateTime? start, DateTime? end) {
    final l10n = AppLocalizations.of(context)!;
    final moodPoints = entries
        .where((entry) => entry.mood != null)
        .map((entry) => (date: entry.timeCreate, value: entry.mood!.toDouble()))
        .toList();
    return [
      ValueOverTimeChart(
        fixedStart: start,
        fixedEnd: end,
        dataPoints: moodPoints,
        hasData: moodPoints.length > 1,
        yRange: _moodRange,
        combine: combineByAverage,
        title: l10n.chartOverTimeTitle(l10n.tagMoodTitle),
        buildLeftTitle: (value, meta) => SideTitleWidget(
          meta: meta,
          child: MoodIcon(moodValue: value.toInt(), allowScaling: false),
        ),
      ),
      MoodSummaryCard(
        title: l10n.chartSummaryTitle(l10n.tagMoodTitle),
        counts: moodTotals(entries),
      ),
      MoodByDayCard(
        title: l10n.chartByDayTitle(l10n.tagMoodTitle),
        days: moodByWeekday(entries,
            firstWeekday: StatsScope.firstWeekday(context)),
      ),
      InfluencesCard(
        influences:
            moodInfluences(entries, tagsProvider.entryTags, tagsProvider.tags),
        onOpenTag: (tag) => openSubjectPage(context, tag),
      ),
    ];
  }

  List<Widget> _trackerCharts(BuildContext context, List<Entry> entries,
      TagsProvider tagsProvider, Tag tag, DateTime? start, DateTime? end) {
    final l10n = AppLocalizations.of(context)!;
    final tagColor = tag.resolvedColor(context);
    final valueByEntryId =
        trackerValuesByEntry(entries, tagsProvider.entryTags, tag.id!);
    final dataPoints = [
      for (final entry in entries)
        if (valueByEntryId[entry.id] case final value?)
          (date: entry.timeCreate, value: value),
    ];
    final rawValues = dataPoints.map((point) => point.value).toList();
    final hasData = dataPoints.length > 1;
    final (minY, maxY) = trackerYRange(rawValues);
    final trackerRange = FixedYRange(minY: minY, maxY: maxY);
    return [
      ValueOverTimeChart(
        fixedStart: start,
        fixedEnd: end,
        dataPoints: dataPoints,
        hasData: hasData,
        yRange: trackerRange,
        combine: combineByAverage,
        title: l10n.chartOverTimeTitle(tag.name),
        color: tagColor,
        anchorAtZero: true,
      ),
      DistributionChart(
        values: rawValues,
        title: l10n.chartDistributionTitle(tag.name),
        color: tagColor,
      ),
      ValueByDayChart(
        averageValues:
            averageByDayOfWeek(entries, (entry) => valueByEntryId[entry.id]),
        hasData: hasData,
        yRange: trackerRange,
        title: l10n.chartByDayTitle(tag.name),
        color: tagColor,
        anchorAtZero: true,
      ),
      ..._moodWith(context, entries, tagsProvider, tag),
    ];
  }

  List<Widget> _labelCharts(BuildContext context, List<Entry> entries,
      TagsProvider tagsProvider, Tag tag, DateTime? start, DateTime? end) {
    final l10n = AppLocalizations.of(context)!;
    final tagColor = tag.resolvedColor(context);
    final presentIds = entryIdsWithTag(tagsProvider.entryTags, tag.id!);
    final presentCount =
        entries.where((entry) => presentIds.contains(entry.id)).length;
    final coveragePoints = entries
        .map((entry) => (
              date: entry.timeCreate,
              value: presentIds.contains(entry.id) ? 1.0 : 0.0,
            ))
        .toList();
    return [
      ValueOverTimeChart(
        fixedStart: start,
        fixedEnd: end,
        dataPoints: coveragePoints,
        hasData: entries.isNotEmpty,
        yRange: const DynamicYRange(),
        combine: combineBySum,
        title: l10n.chartOverTimeTitle(tag.name),
        color: tagColor,
      ),
      LabelSummaryCard(
        tag: tag,
        presentCount: presentCount,
        totalCount: entries.length,
      ),
      ValueByDayChart(
        averageValues:
            countByDayOfWeek(entries, (entry) => presentIds.contains(entry.id)),
        hasData: entries.isNotEmpty,
        yRange: const DynamicYRange(),
        title: l10n.chartByDayTitle(tag.name),
        color: tagColor,
      ),
      ..._moodWith(context, entries, tagsProvider, tag),
    ];
  }

  /// Mood on days with and without this tag.
  List<Widget> _moodWith(BuildContext context, List<Entry> entries,
      TagsProvider tagsProvider, Tag tag) {
    final influence = moodWithTag(entries, tagsProvider.entryTags, tag);
    if (influence == null) return const [];
    return [
      StatsCard(
        title: AppLocalizations.of(context)!.statsMoodOnTagDays(tag.name),
        child: InfluenceRow(influence: influence),
      ),
    ];
  }
}

/// Mood ▾ / a tag's name ▾
class _SubjectButton extends StatelessWidget {
  const _SubjectButton({required this.subject, required this.onSelected});

  final StatsSubject subject;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final secondary = Theme.of(context).colorScheme.secondary;
    final tag = switch (subject) {
      LabelSubject(tag: final t) => t,
      TrackerSubject(tag: final t) => t,
      MoodSubject() => null,
    };
    final label = tag?.name ?? l10n.tagMoodTitle;
    final color = tag?.resolvedColor(context) ?? secondary;
    final currentType = switch (subject) {
      MoodSubject() => 'mood',
      LabelSubject() => 'label',
      TrackerSubject() => 'tracker',
    };
    PopupMenuItem<String> item(String value, IconData icon, String text) =>
        PopupMenuItem<String>(
          value: value,
          child: Row(children: [
            Icon(Icons.check_rounded,
                size: 18,
                color: currentType == value
                    ? Theme.of(context).colorScheme.primary
                    : Colors.transparent),
            const SizedBox(width: 8),
            Icon(icon, size: 18),
            const SizedBox(width: 8),
            Text(text),
          ]),
        );
    return PopupMenuButton<String>(
      key: const ValueKey('stats-subject-button'),
      padding: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      onSelected: onSelected,
      itemBuilder: (_) => [
        item('mood', Icons.mood_rounded, l10n.tagMoodTitle),
        item('label', Icons.label_rounded, l10n.tagTypeLabelTitle),
        item('tracker', Icons.timeline_rounded, l10n.tagTypeTrackerTitle),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.5), width: 1.5),
          color: color.withValues(alpha: 0.08),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TagIconGlyph(
              icon: tag?.icon,
              iconType: tag?.iconType ?? TagIconType.character,
              fallbackIcon: tag?.typeIcon ?? Icons.mood_rounded,
              color: color,
              size: 16,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(label,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.fade,
                  style: TextStyle(
                      fontSize: 15, color: color, fontWeight: FontWeight.w500)),
            ),
            const SizedBox(width: 4),
            Icon(Icons.arrow_drop_down, size: 18, color: color),
          ],
        ),
      ),
    );
  }
}
