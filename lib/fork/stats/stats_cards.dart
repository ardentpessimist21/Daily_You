// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

// Cards for the 3.7.0.76 Statistics pages. Colours come from
// Settings › Appearance › Moods and each tag's own colour.

import 'dart:math' as math;

import 'package:daily_you/fork/moods.dart';
import 'package:daily_you/fork/stats/stats_insights.dart';
import 'package:daily_you/l10n/generated/app_localizations.dart';
import 'package:daily_you/models/tag.dart';
import 'package:daily_you/utils/tag_visuals.dart';
import 'package:daily_you/widgets/mood_icon.dart';
import 'package:daily_you/widgets/tag_icon_glyph.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// A Statistics card with a centred bold title, like the charts.
class StatsCard extends StatelessWidget {
  const StatsCard({
    super.key,
    this.title,
    this.onOpen,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(12, 4, 12, 12),
  });

  final String? title;

  /// Shows a › after the title; the whole card opens it.
  final VoidCallback? onOpen;
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(title!,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold)),
                ),
                if (onOpen != null)
                  Icon(Icons.chevron_right_rounded,
                      color: theme.colorScheme.onSurfaceVariant),
              ],
            ),
          ),
        child,
      ],
    );
    return Card.filled(
      color: theme.colorScheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      child: onOpen == null
          ? Padding(padding: padding, child: content)
          : InkWell(
              onTap: onOpen,
              child: Padding(padding: padding, child: content),
            ),
    );
  }
}

/// Mood shares as one bar in the mood colours, best mood on the right
/// (like upstream 3.11.1), with thin gaps between moods.
class MoodShareBar extends StatelessWidget {
  const MoodShareBar({super.key, required this.counts, this.height = 10});

  final Map<int, int> counts;
  final double height;

  @override
  Widget build(BuildContext context) {
    final total = counts.values.fold(0, (a, b) => a + b);
    return ClipRRect(
      borderRadius: BorderRadius.circular(height / 2),
      child: SizedBox(
        height: height,
        child: ColoredBox(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: total == 0
              ? const SizedBox.expand()
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final mood in Moods.values.reversed)
                      if ((counts[mood] ?? 0) > 0)
                        Expanded(
                          flex: counts[mood]!,
                          child: Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 0.75),
                            child: ColoredBox(color: Moods.colorOf(mood)),
                          ),
                        ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// A mood's emoji in a ring of its colour, for chart axes.
class MoodRing extends StatelessWidget {
  const MoodRing({super.key, required this.mood, this.size = defaultSize});

  static const double defaultSize = 30;
  static const double axisSpace = 8;
  static const double axisWidth = defaultSize + axisSpace;

  /// For a chart's left axis (−2…2).
  static Widget axisTitle(double value, TitleMeta meta) => SideTitleWidget(
        meta: meta,
        space: axisSpace,
        child: MoodRing(mood: value.round().clamp(-2, 2)),
      );

  final int mood;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          border: Border.all(color: Moods.colorOf(mood), width: size / 10),
        ),
        child: MoodIcon(moodValue: mood, size: size * 0.5, allowScaling: false),
      );
}

/// Mood Summary: the share bar, then each mood's name and count.
class MoodSummaryCard extends StatelessWidget {
  const MoodSummaryCard({super.key, required this.counts, this.title});

  final Map<int, int> counts;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final number = NumberFormat.decimalPattern();
    final total = counts.values.fold(0, (a, b) => a + b);
    return StatsCard(
      title: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MoodShareBar(counts: counts),
          const SizedBox(height: 10),
          for (final mood in Moods.values)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                        color: Moods.colorOf(mood), shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 8),
                  MoodIcon(moodValue: mood, size: 18, allowScaling: false),
                  const SizedBox(width: 8),
                  Expanded(child: Text(Moods.nameOf(mood))),
                  Text(number.format(counts[mood] ?? 0),
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(
                    width: 48,
                    child: Text(
                      total == 0
                          ? ''
                          : '${((counts[mood] ?? 0) * 100 / total).round()}%',
                      textAlign: TextAlign.end,
                      style: TextStyle(
                          color:
                              Theme.of(context).colorScheme.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Mood By Day: a stacked column of mood colours for each weekday, with a
/// dot at that day's average mood.
class MoodByDayCard extends StatelessWidget {
  const MoodByDayCard({super.key, required this.days, required this.title});

  final List<WeekdayMoods> days;
  final String title;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final most = days.map((d) => d.total).fold(0, math.max);
    final theme = Theme.of(context);
    return StatsCard(
      title: title,
      child: SizedBox(
        height: 170,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final day in days)
              Expanded(
                child: Column(
                  children: [
                    Expanded(
                      child: LayoutBuilder(builder: (context, size) {
                        final height =
                            most == 0 ? 0.0 : size.maxHeight * day.total / most;
                        final average = day.average;
                        return Stack(
                          alignment: Alignment.bottomCenter,
                          children: [
                            Container(
                              width: 22,
                              height: height,
                              clipBehavior: Clip.antiAlias,
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(6)),
                              child: Column(
                                children: [
                                  for (final mood in Moods.values)
                                    if ((day.counts[mood] ?? 0) > 0)
                                      Expanded(
                                        flex: day.counts[mood]!,
                                        child: ColoredBox(
                                            color: Moods.colorOf(mood)),
                                      ),
                                ],
                              ),
                            ),
                            if (average != null)
                              Positioned(
                                bottom:
                                    (size.maxHeight - 12) * (average + 2) / 4,
                                child: Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Moods.colorOf(average.round()),
                                    border: Border.all(
                                        color: theme.colorScheme.onSurface,
                                        width: 2),
                                  ),
                                ),
                              ),
                          ],
                        );
                      }),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      DateFormat.E(locale)
                          .format(DateTime(2024, 1, day.weekday)),
                      style: TextStyle(
                          fontSize: 12,
                          color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// One tag's ○ without / ● with on a −2…2 mood line.
class InfluenceRow extends StatelessWidget {
  const InfluenceRow({super.key, required this.influence, this.onTap});

  final Influence influence;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tag = influence.tag;
    final color = tag.resolvedColor(context);
    final up = influence.swing >= 0;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                TagIconGlyph(
                  icon: tag.icon,
                  iconType: tag.iconType,
                  fallbackIcon: tag.typeIcon,
                  color: color,
                  size: 18,
                ),
                const SizedBox(width: 6),
                Expanded(
                    child: Text(tag.name, overflow: TextOverflow.ellipsis)),
                Icon(up ? Icons.north_east_rounded : Icons.south_east_rounded,
                    size: 16, color: Moods.colorOf(up ? 2 : -2)),
                const SizedBox(width: 4),
                Text(
                  up ? l10n.statsInfluenceLifts : l10n.statsInfluenceLowers,
                  style: TextStyle(
                      fontSize: 12, color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 16,
              child: LayoutBuilder(builder: (context, size) {
                double x(double mood) => (size.maxWidth - 14) * (mood + 2) / 4;
                final lo = math.min(influence.without, influence.withTag);
                final hi = math.max(influence.without, influence.withTag);
                return Stack(
                  children: [
                    Positioned(
                      left: 7,
                      right: 7,
                      top: 7,
                      child: Container(
                          height: 2,
                          color: theme.colorScheme.surfaceContainerHighest),
                    ),
                    Positioned(
                      left: x(lo) + 7,
                      width: x(hi) - x(lo),
                      top: 6,
                      child: Container(height: 4, color: color),
                    ),
                    Positioned(
                      left: x(influence.without),
                      top: 1,
                      child: Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: theme.colorScheme.surfaceContainerLow,
                          border: Border.all(color: color, width: 2),
                        ),
                      ),
                    ),
                    Positioned(
                      left: x(influence.withTag),
                      top: 1,
                      child: Container(
                        width: 14,
                        height: 14,
                        decoration:
                            BoxDecoration(shape: BoxShape.circle, color: color),
                      ),
                    ),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class InfluencesCard extends StatelessWidget {
  const InfluencesCard({super.key, required this.influences, this.onOpenTag});

  final List<Influence> influences;
  final ValueChanged<Tag>? onOpenTag;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final muted = TextStyle(
        fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant);
    return StatsCard(
      title: l10n.statsInfluencesTitle,
      child: influences.isEmpty
          ? Padding(
              padding: const EdgeInsets.all(8),
              child: Text(l10n.statsInfluencesEmpty,
                  textAlign: TextAlign.center, style: muted),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('○ ${l10n.statsInfluenceWithout}', style: muted),
                    const SizedBox(width: 16),
                    Text('● ${l10n.statsInfluenceWith}', style: muted),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
                  child: Row(
                    children: [
                      MoodIcon(moodValue: -2, size: 16, allowScaling: false),
                      const Spacer(),
                      MoodIcon(moodValue: 0, size: 16, allowScaling: false),
                      const Spacer(),
                      MoodIcon(moodValue: 2, size: 16, allowScaling: false),
                    ],
                  ),
                ),
                for (final influence in influences)
                  InfluenceRow(
                    influence: influence,
                    onTap: onOpenTag == null
                        ? null
                        : () => onOpenTag!(influence.tag),
                  ),
              ],
            ),
    );
  }
}

// ------------------------------------------------------------ Small charts

/// A tiny line through [values], filled underneath.
class SparkLine extends StatelessWidget {
  const SparkLine(
      {super.key,
      required this.values,
      required this.color,
      this.height = 44,
      this.max});

  final List<double> values;
  final Color color;
  final double height;

  /// The top of the line's scale; the largest value when null.
  final double? max;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: height,
        child: CustomPaint(
            painter: _SparkPainter(values, color, bars: false, max: max),
            size: Size.infinite),
      );
}

/// Tiny bars for [values].
class SparkBars extends StatelessWidget {
  const SparkBars(
      {super.key, required this.values, required this.color, this.height = 44});

  final List<double> values;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: height,
        child: CustomPaint(
            painter: _SparkPainter(values, color, bars: true),
            size: Size.infinite),
      );
}

class _SparkPainter extends CustomPainter {
  _SparkPainter(this.values, this.color, {required this.bars, this.max});

  final List<double> values;
  final Color color;
  final bool bars;
  final double? max;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final most = max ?? values.fold<double>(0, math.max);
    double y(double v) =>
        size.height - (most == 0 ? 0 : (size.height - 2) * v / most);
    if (bars) {
      final slot = size.width / values.length;
      final paint = Paint()..color = color;
      for (var i = 0; i < values.length; i++) {
        final top = y(values[i]);
        final rect = Rect.fromLTRB(
            i * slot + slot * 0.18,
            math.min(top, size.height - (values[i] > 0 ? 2 : 0)),
            (i + 1) * slot - slot * 0.18,
            size.height);
        canvas.drawRRect(
            RRect.fromRectAndRadius(rect, const Radius.circular(2)), paint);
      }
      return;
    }
    final step = values.length == 1 ? 0.0 : size.width / (values.length - 1);
    final line = Path()..moveTo(0, y(values.first));
    for (var i = 1; i < values.length; i++) {
      line.lineTo(i * step, y(values[i]));
    }
    final fill = Path.from(line)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(fill, Paint()..color = color.withValues(alpha: 0.18));
    canvas.drawPath(
        line,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round);
  }

  @override
  bool shouldRepaint(covariant _SparkPainter old) =>
      old.values != values || old.color != color;
}

// -------------------------------------------------------------- Tag tiles

/// A tag tile: icon, name, "% of days" and bars over the range.
class TagTile extends StatelessWidget {
  const TagTile({super.key, required this.data, this.onTap});

  final TagTileData data;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tag = data.tag;
    final color = tag.resolvedColor(context);
    return Card.filled(
      margin: EdgeInsets.zero,
      color: theme.colorScheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  TagIconGlyph(
                    icon: tag.icon,
                    iconType: tag.iconType,
                    fallbackIcon: tag.typeIcon,
                    color: color,
                    size: 18,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(tag.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                l10n.statsShareOfDays((data.share * 100).round()),
                style: TextStyle(
                    fontSize: 12, color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 6),
              SparkBars(
                values: [for (final n in data.buckets) n.toDouble()],
                color: color,
                height: 30,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tiles two to a row.
class TagTileGrid extends StatelessWidget {
  const TagTileGrid({super.key, required this.tiles, required this.onOpen});

  final List<TagTileData> tiles;
  final ValueChanged<Tag> onOpen;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, size) {
      final columns = size.maxWidth > 560 ? 3 : 2;
      final width = (size.maxWidth - 8 * (columns - 1)) / columns;
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final tile in tiles)
            SizedBox(
              width: width,
              child: TagTile(
                key: ValueKey('tag-tile-${tile.tag.id}'),
                data: tile,
                onTap: () => onOpen(tile.tag),
              ),
            ),
        ],
      );
    });
  }
}
