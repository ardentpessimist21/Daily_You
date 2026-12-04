// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

// Cards for the 3.7.0.76 Statistics pages. Colours come from
// Settings › Appearance › Moods and each tag's own colour.

import 'dart:math' as math;

import 'package:daily_you/fork/moods.dart';
import 'package:daily_you/fork/stats/day_calendar.dart';
import 'package:daily_you/fork/stats/stats_insights.dart';
import 'package:daily_you/l10n/generated/app_localizations.dart';
import 'package:daily_you/models/tag.dart';
import 'package:daily_you/utils/tag_visuals.dart';
import 'package:daily_you/widgets/mood_icon.dart';
import 'package:daily_you/widgets/tag_icon_glyph.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart' hide TextDirection;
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

Widget _cardTitle(String title) => Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Center(
        child: Text(title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ),
    );

/// Moods lowest first, like upstream 3.11.1's charts.
const List<int> _lowToHigh = [-2, -1, 0, 1, 2];

/// Mood Summary (from upstream 3.11.1): the share bar, then a ring and
/// count per mood, the most common in bold.
class MoodSummaryCard extends StatelessWidget {
  const MoodSummaryCard({super.key, required this.counts, required this.title});

  static const double _markSize = 34;

  final Map<int, int> counts;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final number = NumberFormat.decimalPattern();
    final highest = counts.values.fold(0, math.max);
    final muted =
        TextStyle(fontSize: 14, color: theme.colorScheme.onSurfaceVariant);
    return Card.filled(
      color: theme.colorScheme.surfaceContainerLow,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        _cardTitle(title),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Column(children: [
            MoodShareBar(counts: counts),
            const SizedBox(height: 14),
            Row(children: [
              for (final mood in _lowToHigh)
                Expanded(
                  child: Column(children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: MoodRing(mood: mood, size: _markSize),
                    ),
                    const SizedBox(height: 6),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        number.format(counts[mood] ?? 0),
                        style:
                            (counts[mood] ?? 0) > 0 && counts[mood] == highest
                                ? muted.copyWith(
                                    color: theme.colorScheme.onSurface,
                                    fontWeight: FontWeight.bold)
                                : muted,
                      ),
                    ),
                  ]),
                ),
            ]),
          ]),
        ),
      ]),
    );
  }
}

/// Mood By Day (from upstream 3.11.1): a full-height bar per weekday split
/// by mood share, mood rings up the side and a line through each day's
/// average mood.
class MoodByDayCard extends StatelessWidget {
  const MoodByDayCard({super.key, required this.days, required this.title});

  static const double _plotHeight = 200;
  static const double _markSize = 30;
  static const double _axisWidth = 40;

  final List<WeekdayMoods> days;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toString();
    return Card.filled(
      color: scheme.surfaceContainerLow,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        _cardTitle(title),
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 12, 12, 8),
          child: Column(children: [
            SizedBox(
              height: _plotHeight,
              child: Row(children: [
                SizedBox(
                  width: _axisWidth,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (final mood in _lowToHigh.reversed)
                        MoodRing(mood: mood, size: _markSize),
                    ],
                  ),
                ),
                Expanded(
                  child: CustomPaint(
                    size: const Size.fromHeight(_plotHeight),
                    painter: _MoodByDayPainter(
                      days: days,
                      emptyColor: scheme.surfaceContainerHighest,
                      separatorColor: scheme.surfaceContainerLow,
                      gridColor: scheme.onSurface.withValues(alpha: 0.12),
                      lineColor: scheme.onSurface,
                      markSize: _markSize,
                      isRtl: Directionality.of(context) == TextDirection.rtl,
                    ),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 6),
            Row(children: [
              const SizedBox(width: _axisWidth),
              for (final day in days)
                Expanded(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        DateFormat.E(locale)
                            .format(DateTime(2024, 1, day.weekday)),
                        style: TextStyle(color: scheme.onSurfaceVariant),
                      ),
                    ),
                  ),
                ),
            ]),
          ]),
        ),
      ]),
    );
  }
}

class _MoodByDayPainter extends CustomPainter {
  _MoodByDayPainter({
    required this.days,
    required this.emptyColor,
    required this.separatorColor,
    required this.gridColor,
    required this.lineColor,
    required this.markSize,
    required this.isRtl,
  });

  static const double _maximumBarWidth = 36;
  static const double _barRadius = 10;
  static const double _separatorHeight = 1.5;

  final List<WeekdayMoods> days;
  final Color emptyColor;
  final Color separatorColor;
  final Color gridColor;
  final Color lineColor;
  final double markSize;
  final bool isRtl;

  /// Mood −2…2 to its height: −2 at the bottom ring, 2 at the top one
  double _markY(Size size, double mood) =>
      markSize / 2 + (2 - mood) * (size.height - markSize) / 4;

  double _centerX(Size size, int column) {
    final x = (column + 0.5) * size.width / days.length;
    return isRtl ? size.width - x : x;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (days.isEmpty) return;
    final grid = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (final mood in _lowToHigh) {
      final y = _markY(size, mood.toDouble());
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    final barWidth = math.min(_maximumBarWidth, size.width / days.length * 0.7);
    for (var column = 0; column < days.length; column++) {
      _paintBar(canvas, size, days[column], _centerX(size, column), barWidth);
    }
    _paintMeanLine(canvas, size);
  }

  void _paintBar(Canvas canvas, Size size, WeekdayMoods day, double centerX,
      double barWidth) {
    final bar = RRect.fromRectAndRadius(
      Rect.fromLTWH(centerX - barWidth / 2, 0, barWidth, size.height),
      const Radius.circular(_barRadius),
    );
    canvas.save();
    canvas.clipRRect(bar);
    canvas.drawRect(bar.outerRect, Paint()..color = emptyColor);
    final total = day.total;
    var bottom = size.height;
    final boundaries = <double>[];
    if (total > 0) {
      for (final mood in _lowToHigh) {
        final share = (day.counts[mood] ?? 0) / total;
        if (share <= 0) continue;
        final top = bottom - size.height * share;
        canvas.drawRect(Rect.fromLTRB(bar.left, top, bar.right, bottom),
            Paint()..color = Moods.colorOf(mood));
        boundaries.add(top);
        bottom = top;
      }
    }
    final separator = Paint()..color = separatorColor;
    for (final boundary
        in boundaries.take(math.max(0, boundaries.length - 1))) {
      canvas.drawRect(
          Rect.fromLTWH(bar.left, boundary - _separatorHeight / 2, barWidth,
              _separatorHeight),
          separator);
    }
    canvas.restore();
  }

  void _paintMeanLine(Canvas canvas, Size size) {
    final points = [
      for (var column = 0; column < days.length; column++)
        if (days[column].average case final mean?)
          Offset(_centerX(size, column), _markY(size, mean)),
    ];
    if (points.isEmpty) return;
    canvas.drawPath(
      Path()..addPolygon(points, false),
      Paint()
        ..color = lineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round,
    );
    for (final point in points) {
      canvas.drawCircle(point, 6, Paint()..color = separatorColor);
      canvas.drawCircle(point, 4, Paint()..color = lineColor);
    }
  }

  @override
  bool shouldRepaint(_MoodByDayPainter old) =>
      old.days != days ||
      old.emptyColor != emptyColor ||
      old.lineColor != lineColor ||
      old.isRtl != isRtl;
}

/// Influences Mood (from upstream 3.11.1): per tag, ○ mood without it and
/// ● with it on a track tinted in the mood colours, rings at both ends.
class InfluencesCard extends StatelessWidget {
  const InfluencesCard({
    super.key,
    required this.influences,
    required this.title,
    this.onOpenTag,
    this.minimum,
    this.maximum,
    this.showMoodBands = false,
    this.padAxis = true,
    this.scaleLabelBuilder,
  });

  /// Influences Mood: values are mood positions 0…4, rings at the ends.
  factory InfluencesCard.mood({
    Key? key,
    required List<Influence> influences,
    required String title,
    ValueChanged<Tag>? onOpenTag,
  }) =>
      InfluencesCard(
        key: key,
        influences: influences,
        title: title,
        onOpenTag: onOpenTag,
        minimum: -0.5,
        maximum: 4.5,
        showMoodBands: true,
        scaleLabelBuilder: (value) =>
            MoodRing(mood: (value.round() - 2).clamp(-2, 2), size: 24),
      );

  static const double _rowHeight = 36;
  static const double _minimumLabelWidth = 96;
  static const double _maximumLabelWidth = 200;
  static const double _labelWidthFraction = 0.34;
  static const double _axisPaddingFraction = 0.3;
  static const double _scaleLabelWidth = 36;

  final List<Influence> influences;
  final String title;
  final ValueChanged<Tag>? onOpenTag;
  final double? minimum;
  final double? maximum;
  final bool showMoodBands;
  final bool padAxis;
  final Widget Function(double value)? scaleLabelBuilder;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    if (influences.isEmpty) {
      return Card.filled(
        color: scheme.surfaceContainerLow,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          _cardTitle(title),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(l10n.statsInfluencesEmpty,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
          ),
        ]),
      );
    }
    final rowHeight = MediaQuery.textScalerOf(context).scale(_rowHeight);
    final means = [
      for (final i in influences) ...[i.withTag, i.without]
    ];
    final smallest = means.reduce(math.min);
    final largest = means.reduce(math.max);
    final padding = padAxis ? (largest - smallest) * _axisPaddingFraction : 0.0;
    final lowest = padAxis
        ? math.max(smallest - padding, minimum ?? double.negativeInfinity)
        : minimum ?? smallest;
    final highest = padAxis
        ? math.min(largest + padding, maximum ?? double.infinity)
        : maximum ?? largest;
    final span = math.max(highest - lowest, 0.001);
    final bands = [
      if (showMoodBands)
        for (var position = 0; position < 5; position++)
          (
            from: (position - 0.5 - lowest) / span,
            to: (position + 0.5 - lowest) / span,
            color: Moods.colorOf(position - 2),
          ),
    ];
    Widget ring(double value) => scaleLabelBuilder == null
        ? const SizedBox()
        : SizedBox(
            width: _scaleLabelWidth,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: DefaultTextStyle.merge(
                  style:
                      TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
                  child: scaleLabelBuilder!(value),
                ),
              ),
            ),
          );
    return Card.filled(
      color: scheme.surfaceContainerLow,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        _cardTitle(title),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: LayoutBuilder(builder: (context, constraints) {
            final labelWidth = (constraints.maxWidth * _labelWidthFraction)
                .clamp(_minimumLabelWidth, _maximumLabelWidth);
            return Column(children: [
              for (final influence in influences)
                InkWell(
                  key: ValueKey('influence-${influence.tag.id}'),
                  borderRadius: BorderRadius.circular(rowHeight / 2),
                  onTap: onOpenTag == null
                      ? null
                      : () => onOpenTag!(influence.tag),
                  child: SizedBox(
                    height: rowHeight,
                    child: Row(children: [
                      SizedBox(
                        width: labelWidth,
                        child: Row(children: [
                          TagIconGlyph(
                            icon: influence.tag.icon,
                            iconType: influence.tag.iconType,
                            fallbackIcon: influence.tag.typeIcon,
                            color: influence.tag.resolvedColor(context),
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(influence.tag.name,
                                maxLines: 1, overflow: TextOverflow.ellipsis),
                          ),
                        ]),
                      ),
                      ring(lowest),
                      Expanded(
                        child: CustomPaint(
                          size: Size.infinite,
                          painter: _DumbbellPainter(
                            present: (influence.withTag - lowest) / span,
                            absent: (influence.without - lowest) / span,
                            color: influence.tag.resolvedColor(context),
                            track: scheme.surfaceContainerHighest,
                            plate: scheme.surfaceContainerLow,
                            bands: bands,
                            isRightToLeft:
                                Directionality.of(context) == TextDirection.rtl,
                          ),
                        ),
                      ),
                      ring(highest),
                    ]),
                  ),
                ),
              _InfluenceLegend(
                  present: l10n.labelPresentLabel,
                  absent: l10n.labelAbsentLabel),
            ]);
          }),
        ),
      ]),
    );
  }
}

class _DumbbellPainter extends CustomPainter {
  const _DumbbellPainter({
    required this.present,
    required this.absent,
    required this.color,
    required this.track,
    required this.plate,
    required this.bands,
    required this.isRightToLeft,
  });

  static const double _trackHeight = 18;
  static const double _bandAlpha = 0.18;
  static const double _stemWidth = 4;
  static const double _presentRadius = 7;
  static const double _absentRadius = 6;
  static const double _absentStroke = 2.5;

  final double present;
  final double absent;
  final Color color;
  final Color track;
  final Color plate;
  final List<({double from, double to, Color color})> bands;
  final bool isRightToLeft;

  @override
  void paint(Canvas canvas, Size size) {
    final centerY = size.height / 2;
    const markerInset = _trackHeight / 2;
    double xOf(double fraction, {double inset = markerInset}) {
      final clamped = fraction.clamp(0.0, 1.0);
      final along = isRightToLeft ? 1 - clamped : clamped;
      return inset + along * (size.width - 2 * inset);
    }

    double bandEdgeOf(double fraction) =>
        xOf(fraction, inset: fraction <= 0 || fraction >= 1 ? 0 : markerInset);

    final trackRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, centerY - _trackHeight / 2, size.width, _trackHeight),
      const Radius.circular(_trackHeight / 2),
    );
    canvas.save();
    canvas.clipRRect(trackRect);
    canvas.drawRRect(trackRect, Paint()..color = track);
    for (final band in bands) {
      final edges = [bandEdgeOf(band.from), bandEdgeOf(band.to)]..sort();
      canvas.drawRect(
        Rect.fromLTRB(edges.first, centerY - _trackHeight / 2, edges.last,
            centerY + _trackHeight / 2),
        Paint()..color = band.color.withValues(alpha: _bandAlpha),
      );
    }
    canvas.restore();

    final absentCenter = Offset(xOf(absent), centerY);
    final presentCenter = Offset(xOf(present), centerY);
    canvas.drawLine(
      absentCenter,
      presentCenter,
      Paint()
        ..color = color.withValues(alpha: 0.6)
        ..strokeWidth = _stemWidth
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(absentCenter, _absentRadius, Paint()..color = plate);
    canvas.drawCircle(
      absentCenter,
      _absentRadius,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = _absentStroke,
    );
    canvas.drawCircle(presentCenter, _presentRadius, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_DumbbellPainter old) =>
      old.present != present ||
      old.absent != absent ||
      old.color != color ||
      old.track != track ||
      old.isRightToLeft != isRightToLeft;
}

class _InfluenceLegend extends StatelessWidget {
  const _InfluenceLegend({required this.present, required this.absent});

  final String present;
  final String absent;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    Widget entry(bool filled, String label) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: filled ? color : null,
                border: filled ? null : Border.all(color: color, width: 2),
              ),
            ),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(fontSize: 12, color: color)),
          ],
        );
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 20,
        runSpacing: 4,
        children: [entry(true, present), entry(false, absent)],
      ),
    );
  }
}

// -------------------------------------------------------- Tag page headline

class StatHeadlineItem {
  const StatHeadlineItem({required this.label, required this.text, this.trend});

  final String label;
  final String text;
  final TrendChip? trend;
}

/// The row of headline numbers at the top of a tag's page (upstream
/// 3.11.1), the first one in the tag's colour.
class StatHeadlineCard extends StatelessWidget {
  const StatHeadlineCard(
      {super.key, required this.items, required this.accentColor});

  final List<StatHeadlineItem> items;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card.filled(
      key: const ValueKey('stat-headline'),
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (index, item) in items.indexed)
              Expanded(
                child: Column(children: [
                  SizedBox(
                    height: 34,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Text(item.text,
                            style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: index == 0
                                    ? accentColor
                                    : scheme.onSurface)),
                        if (item.trend != null) ...[
                          const SizedBox(width: 6),
                          item.trend!,
                        ],
                      ]),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(item.label,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 13, color: scheme.onSurfaceVariant)),
                ]),
              ),
          ],
        ),
      ),
    );
  }
}

class TrendChip extends StatelessWidget {
  const TrendChip({super.key, required this.isIncrease, required this.text});

  final bool isIncrease;
  final String text;

  static TrendChip? fromChange(num? change, String Function(num) format) =>
      change == null
          ? null
          : TrendChip(isIncrease: change > 0, text: format(change.abs()));

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final background =
        isIncrease ? scheme.secondaryContainer : scheme.tertiaryContainer;
    final foreground =
        isIncrease ? scheme.onSecondaryContainer : scheme.onTertiaryContainer;
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(5, 2, 8, 2),
      decoration:
          ShapeDecoration(color: background, shape: const StadiumBorder()),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(
            isIncrease
                ? Icons.arrow_upward_rounded
                : Icons.arrow_downward_rounded,
            size: 14,
            color: foreground),
        const SizedBox(width: 2),
        Text(text,
            style: TextStyle(
                fontSize: 13, fontWeight: FontWeight.w700, color: foreground)),
      ]),
    );
  }
}

/// "Tag Over Time" for a label tag: a square per day in the tag's colour.
class LabelCalendarCard extends StatelessWidget {
  const LabelCalendarCard({
    super.key,
    required this.title,
    required this.days,
    required this.presentDays,
    required this.color,
  });

  final String title;
  final StatsDays days;
  final Set<DateTime> presentDays;
  final Color color;

  @override
  Widget build(BuildContext context) => Card.filled(
        key: const ValueKey('label-calendar'),
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Text(title,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 12),
              DayCalendar(
                  days: days, filledDays: presentDays, filledColor: color),
            ],
          ),
        ),
      );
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
