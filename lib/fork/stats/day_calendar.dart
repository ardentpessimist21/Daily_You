// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

// A square per day, a column per week, newest on the right and swipeable
// back through the range. Ported from upstream Daily You 3.11.1's
// DayCalendar / DayGridLayout for the Writing page and label tag pages.

import 'dart:math' as math;

import 'package:daily_you/fork/stats/stats_insights.dart';
import 'package:daily_you/fork/stats/stats_scope.dart';
import 'package:daily_you/time_manager.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

class DayGridLayout {
  DayGridLayout({
    required this.start,
    required this.dayCount,
    required this.firstWeekday,
    this.minimumWeekCount = 0,
  });

  static const List<int> labeledWeekdays = [
    DateTime.monday,
    DateTime.wednesday,
    DateTime.friday,
  ];

  static const double cellSize = 24;

  static int weekCountFor(double availableWidth) =>
      (availableWidth / cellSize).floor();

  final DateTime start;
  final int dayCount;
  final int firstWeekday;
  final int minimumWeekCount;

  late final List<DateTime> dates = [
    for (var dayIndex = 0; dayIndex < dayCount; dayIndex++) dateOf(dayIndex),
  ];

  late final int _startWeekdayOffset = (start.weekday - firstWeekday + 7) % 7;
  late final int _rangeWeekCount = (_startWeekdayOffset + dayCount + 6) ~/ 7;
  late final int weekCount = math.max(minimumWeekCount, _rangeWeekCount);
  late final int leadingDayCount = _startWeekdayOffset +
      (weekCount - _rangeWeekCount) * DateTime.daysPerWeek;

  int dayIndexOf(int column, int row) =>
      column * DateTime.daysPerWeek + row - leadingDayCount;

  bool isInRange(int dayIndex) => dayIndex >= 0 && dayIndex < dayCount;

  int columnOf(int dayIndex) =>
      (leadingDayCount + dayIndex) ~/ DateTime.daysPerWeek;

  DateTime dateOf(int dayIndex) =>
      DateTime(start.year, start.month, start.day + dayIndex);

  int weekdayOfRow(int row) => (firstWeekday - 1 + row) % 7 + 1;

  List<int> get labeledRows => [
        for (var row = 0; row < 7; row++)
          if (labeledWeekdays.contains(weekdayOfRow(row))) row,
      ];

  List<({int column, DateTime date})> monthLabels() {
    final labels = <({int column, DateTime date})>[];
    var previousLabeledColumn = -1;
    for (var dayIndex = 0; dayIndex < dayCount; dayIndex++) {
      final date = dates[dayIndex];
      final column = columnOf(dayIndex);
      if (column != previousLabeledColumn && (date.day == 1 || dayIndex == 0)) {
        labels.add((column: column, date: date));
        previousLabeledColumn = column;
      }
    }
    return labels;
  }
}

class DayCalendar extends StatelessWidget {
  const DayCalendar({
    super.key,
    required this.days,
    required this.filledDays,
    this.filledColor,
  });

  static const double _monthLabelHeight = 18;
  static const double _rowLabelWidth = 22;
  static const double _labelFontSize = 12;

  final StatsDays days;
  final Set<DateTime> filledDays;
  final Color? filledColor;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final firstWeekday = StatsScope.firstWeekday(context);
    final locale = TimeManager.currentLocale(context);
    final labelStyle = DefaultTextStyle.of(context).style.copyWith(
        fontSize: _labelFontSize, color: colorScheme.onSurfaceVariant);

    return LayoutBuilder(builder: (context, constraints) {
      final availableWidth = constraints.maxWidth - _rowLabelWidth;
      const cellSize = DayGridLayout.cellSize;
      final layout = DayGridLayout(
        start: days.first,
        dayCount: days.dayCount,
        firstWeekday: firstWeekday,
        minimumWeekCount: DayGridLayout.weekCountFor(availableWidth),
      );
      final grid = CustomPaint(
        size:
            Size(cellSize * layout.weekCount, _monthLabelHeight + 7 * cellSize),
        painter: _DayCalendarPainter(
          layout: layout,
          filledDays: filledDays,
          cellSize: cellSize,
          monthLabelHeight: _monthLabelHeight,
          isRtl: Directionality.of(context) == TextDirection.rtl,
          monthLabels: [
            for (final label in layout.monthLabels())
              (
                column: label.column,
                text: DateFormat.MMM(locale).format(label.date),
              ),
          ],
          filledColor: filledColor ?? colorScheme.primary,
          emptyColor: colorScheme.surfaceContainerHighest,
          disabledColor:
              colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
          labelStyle: labelStyle,
        ),
      );

      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: _rowLabelWidth,
            height: _monthLabelHeight + 7 * cellSize,
            child: Stack(children: [
              for (final row in layout.labeledRows)
                PositionedDirectional(
                  start: 0,
                  top: _monthLabelHeight + row * cellSize,
                  height: cellSize,
                  child: Center(
                    child: Text(
                      DateFormat.EEEEE(locale)
                          .format(DateTime(2024, 1, layout.weekdayOfRow(row))),
                      style: labelStyle,
                      textScaler: TextScaler.noScaling,
                    ),
                  ),
                ),
            ]),
          ),
          Expanded(
            child: cellSize * layout.weekCount <= availableWidth
                ? Align(
                    alignment: AlignmentDirectional.centerStart, child: grid)
                : SingleChildScrollView(
                    key: const ValueKey('day-calendar-scroll'),
                    scrollDirection: Axis.horizontal,
                    reverse: true,
                    child: grid,
                  ),
          ),
        ],
      );
    });
  }
}

class _DayCalendarPainter extends CustomPainter {
  _DayCalendarPainter({
    required this.layout,
    required this.filledDays,
    required this.cellSize,
    required this.monthLabelHeight,
    required this.isRtl,
    required this.monthLabels,
    required this.filledColor,
    required this.emptyColor,
    required this.disabledColor,
    required this.labelStyle,
  });

  final DayGridLayout layout;
  final Set<DateTime> filledDays;
  final double cellSize;
  final double monthLabelHeight;
  final bool isRtl;
  final List<({int column, String text})> monthLabels;
  final Color filledColor;
  final Color emptyColor;
  final Color disabledColor;
  final TextStyle labelStyle;

  @override
  void paint(Canvas canvas, Size size) {
    _paintCells(canvas, size);
    _paintMonthLabels(canvas, size);
  }

  double _columnStart(Size size, int column) =>
      isRtl ? size.width - (column + 1) * cellSize : column * cellSize;

  void _paintCells(Canvas canvas, Size size) {
    final inset = math.max(0.75, cellSize * 0.06);
    final radius = Radius.circular(cellSize / 4);
    final filledPaint = Paint()..color = filledColor;
    final emptyPaint = Paint()..color = emptyColor;
    final disabledPaint = Paint()..color = disabledColor;
    Paint paintOf(int dayIndex) {
      if (!layout.isInRange(dayIndex)) return disabledPaint;
      return filledDays.contains(layout.dates[dayIndex])
          ? filledPaint
          : emptyPaint;
    }

    for (var column = 0; column < layout.weekCount; column++) {
      for (var row = 0; row < DateTime.daysPerWeek; row++) {
        final rect = Rect.fromLTWH(
          _columnStart(size, column) + inset,
          monthLabelHeight + row * cellSize + inset,
          cellSize - 2 * inset,
          cellSize - 2 * inset,
        );
        canvas.drawRRect(RRect.fromRectAndRadius(rect, radius),
            paintOf(layout.dayIndexOf(column, row)));
      }
    }
  }

  void _paintMonthLabels(Canvas canvas, Size size) {
    final painters = [
      for (final label in monthLabels)
        (
          column: label.column,
          painter: TextPainter(
            text: TextSpan(text: label.text, style: labelStyle),
            textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
          )..layout(),
        ),
    ];
    var nextLabelStart = double.infinity;
    for (final label in painters.reversed) {
      final labelStart = math.max(
        0.0,
        math.min(label.column * cellSize, size.width - label.painter.width),
      );
      if (labelStart + label.painter.width + 2 > nextLabelStart) continue;
      nextLabelStart = labelStart;
      final x =
          isRtl ? size.width - labelStart - label.painter.width : labelStart;
      label.painter.paint(canvas, Offset(x, 0));
    }
  }

  @override
  bool shouldRepaint(_DayCalendarPainter old) =>
      old.layout.start != layout.start ||
      old.layout.firstWeekday != layout.firstWeekday ||
      old.layout.dayCount != layout.dayCount ||
      old.layout.weekCount != layout.weekCount ||
      old.filledDays != filledDays ||
      old.isRtl != isRtl ||
      old.filledColor != filledColor ||
      old.emptyColor != emptyColor;
}
