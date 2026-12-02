// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

import 'package:daily_you/fork/windows_input.dart';
import 'dart:ui' show PlatformDispatcher;

import 'package:daily_you/config_provider.dart';
import 'package:daily_you/fork/gallery_filters.dart' show dateRangeLabel;

import 'package:daily_you/fork/date_template_box.dart';
import 'package:daily_you/l10n/generated/app_localizations.dart';
import 'package:daily_you/time_manager.dart';
import 'package:daily_you/widgets/app_dialog.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Jump to month (3.7.0.49): one picker for the Home calendar, the Gallery
/// and the share screen.
///
/// - Months: a 3×4 grid with each month's entry count. Swipe sideways (or
///   tap a faint neighbouring year) to change year.
/// - Years: tap the year for a scrolling grid of years with their counts.
/// - Date: the ✏️ in the header swaps the grid for a date box; 📅 goes back.
///
/// The title follows the view: Jump to month / year / date.

/// What the picker returned: a month, a typed [day] inside [month], a
/// range of months ([month] to [endMonth], 3.7.0.59) or Show all.
class JumpTarget {
  JumpTarget.month(int year, int month)
      : month = DateTime(year, month),
        endMonth = null,
        showAll = false,
        day = null,
        fromDay = null,
        toDay = null;

  JumpTarget.day(DateTime date)
      : month = DateTime(date.year, date.month),
        endMonth = null,
        showAll = false,
        day = DateTime(date.year, date.month, date.day),
        fromDay = null,
        toDay = null;

  /// Gallery Date filter (3.7.0.64): a run of days, picked in a month's
  /// day calendar (it can cross into the next month).
  JumpTarget.days(DateTime a, DateTime b)
      : month = DateTime(a.year, a.month),
        endMonth = null,
        showAll = false,
        day = null,
        fromDay = DateTime(a.isBefore(b) ? a.year : b.year,
            a.isBefore(b) ? a.month : b.month, a.isBefore(b) ? a.day : b.day),
        toDay = DateTime(a.isBefore(b) ? b.year : a.year,
            a.isBefore(b) ? b.month : a.month, a.isBefore(b) ? b.day : a.day);

  /// Gallery Date filter (3.7.0.64): whole years, from a long-pressed year
  /// (and a second one with Range on).
  JumpTarget.years(int a, int b)
      : month = DateTime(a < b ? a : b),
        endMonth = null,
        showAll = false,
        day = null,
        fromDay = DateTime(a < b ? a : b),
        toDay = DateTime(a < b ? b : a, 12, 31);

  /// From the earlier of [a] and [b] to the later; the same month twice is
  /// just that month.
  JumpTarget.range(DateTime a, DateTime b)
      : month = DateTime(
            a.isBefore(b) ? a.year : b.year, a.isBefore(b) ? a.month : b.month),
        endMonth = a.year == b.year && a.month == b.month
            ? null
            : DateTime(a.isBefore(b) ? b.year : a.year,
                a.isBefore(b) ? b.month : a.month),
        showAll = false,
        day = null,
        fromDay = null,
        toDay = null;

  /// Show all: the Gallery's month filter is cleared.
  JumpTarget.all()
      : month = DateTime(0),
        endMonth = null,
        showAll = true,
        day = null,
        fromDay = null,
        toDay = null;

  final DateTime month;

  /// The last month of a range, or null for a single month.
  final DateTime? endMonth;

  /// Show all was tapped.
  final bool showAll;

  /// Set only when a date was typed.
  final DateTime? day;

  /// Set for picked days or whole years: the first and last day shown.
  final DateTime? fromDay;
  final DateTime? toDay;
}

/// The order a typed date is read in, taken from a locale's short date
/// pattern ("M/d/y", "dd/MM/y", "y-MM-dd"...).
class JumpDateFormat {
  JumpDateFormat(String pattern)
      : _order = _orderOf(pattern),
        hint = _hintOf(pattern),
        separator = _separatorOf(pattern);

  /// The phone's regional format when it is in the app's language (so an
  /// Australian phone reads dd/mm/yyyy), else the app language's own.
  factory JumpDateFormat.of(BuildContext context) {
    final app = TimeManager.currentLocale(context);
    var tag = app;
    final device = PlatformDispatcher.instance.locale;
    final country = device.countryCode;
    if (country != null &&
        country.isNotEmpty &&
        device.languageCode == Localizations.localeOf(context).languageCode) {
      final regional = '${device.languageCode}_$country';
      if (DateFormat.localeExists(regional)) tag = regional;
    }
    try {
      return JumpDateFormat(DateFormat.yMd(tag).pattern ?? 'M/d/y');
    } catch (_) {
      return JumpDateFormat('M/d/y');
    }
  }

  /// 'd', 'M' and 'y' in the order they are typed.
  final List<String> _order;

  /// The same order, for the date template box (3.7.0.50).
  List<String> get order => List.unmodifiable(_order);

  /// What goes between the parts: '/', '-', '.'...
  final String separator;

  static String _separatorOf(String pattern) {
    final match = RegExp(r'[^dMy\s]').firstMatch(pattern);
    return match?.group(0) ?? '/';
  }

  /// The parts typed into the template box, in [order], as text [parse]
  /// reads.
  String join(Map<String, String> parts) =>
      _order.map((part) => parts[part] ?? '').join(separator);

  /// Shown in the box and in the "Enter a date like…" message.
  final String hint;

  static List<String> _orderOf(String pattern) {
    final order = <String>[];
    for (final char in pattern.split('')) {
      if ((char == 'd' || char == 'M' || char == 'y') &&
          !order.contains(char)) {
        order.add(char);
      }
    }
    for (final part in const ['M', 'd', 'y']) {
      if (!order.contains(part)) order.add(part);
    }
    return order;
  }

  static String _hintOf(String pattern) => pattern
      .replaceAll(RegExp('d+'), 'dd')
      .replaceAll(RegExp('M+'), 'mm')
      .replaceAll(RegExp('y+'), 'yyyy');

  /// The date typed as three numbers with anything between them, or null
  /// when it isn't a real date (31/02, a two-digit year...).
  DateTime? parse(String text) {
    final numbers = RegExp(r'\d+')
        .allMatches(text)
        .map((match) => int.tryParse(match.group(0)!))
        .toList();
    if (numbers.length != 3 || numbers.contains(null)) return null;
    final year = numbers[_order.indexOf('y')]!;
    final month = numbers[_order.indexOf('M')]!;
    final day = numbers[_order.indexOf('d')]!;
    if (year < 1000 || year > 9999 || month < 1 || month > 12 || day < 1) {
      return null;
    }
    final date = DateTime(year, month, day);
    // DateTime rolls 31 Feb over into March
    if (date.month != month || date.day != day) return null;
    return date;
  }
}

class JumpPicker {
  JumpPicker._();

  /// Opens the picker over [entryDates].
  ///
  /// [selected] is the month being looked at, shown highlighted. Years run
  /// from the first entry's year to the last one's, stretched by [firstYear]
  /// and [lastYear] when given.
  ///
  /// With [allowEmpty] (the share screen, where any day can take a new
  /// entry) months and years without entries can be picked too, and a typed
  /// date only has to fall between [firstDate] and [lastDate].
  static Future<JumpTarget?> show(
    BuildContext context, {
    required Iterable<DateTime> entryDates,
    required DateTime selected,
    int? firstYear,
    int? lastYear,
    bool allowEmpty = false,
    DateTime? firstDate,
    DateTime? lastDate,
    JumpDateFormat? dateFormat,
    bool allowRange = false,
    DateTime? selectedEnd,
    bool showAllButton = false,
    bool filterMode = false,
  }) {
    final months = <(int, int), int>{};
    final years = <int, int>{};
    final days = <(int, int, int)>{};
    for (final date in entryDates) {
      months.update((date.year, date.month), (count) => count + 1,
          ifAbsent: () => 1);
      years.update(date.year, (count) => count + 1, ifAbsent: () => 1);
      days.add((date.year, date.month, date.day));
    }
    int? entryFirst;
    int? entryLast;
    for (final year in years.keys) {
      if (entryFirst == null || year < entryFirst) entryFirst = year;
      if (entryLast == null || year > entryLast) entryLast = year;
    }
    var first = firstYear ?? entryFirst ?? selected.year;
    var last = lastYear ?? entryLast ?? selected.year;
    if (entryLast != null && entryLast > last) last = entryLast;
    if (first > last) first = last;
    return showAppDialog<JumpTarget>(
      context: context,
      builder: (context) => JumpPickerDialog(
        monthCounts: months,
        yearCounts: years,
        entryDays: days,
        firstYear: first,
        lastYear: last,
        selected: selected,
        allowEmpty: allowEmpty,
        firstDate: firstDate,
        lastDate: lastDate,
        dateFormat: dateFormat,
        allowRange: allowRange,
        selectedEnd: selectedEnd,
        showAllButton: showAllButton,
        filterMode: filterMode,
      ),
    );
  }
}

enum _JumpView { months, years, date, days }

class JumpPickerDialog extends StatefulWidget {
  const JumpPickerDialog({
    super.key,
    required this.monthCounts,
    required this.yearCounts,
    required this.entryDays,
    required this.firstYear,
    required this.lastYear,
    required this.selected,
    this.allowEmpty = false,
    this.firstDate,
    this.lastDate,
    this.dateFormat,
    this.allowRange = false,
    this.selectedEnd,
    this.showAllButton = false,
    this.filterMode = false,
  });

  /// Gallery Date filter (3.7.0.64): "Filter by …" titles, long-press a
  /// month (Range on) to pick days, long-press a year for all of it.
  final bool filterMode;

  /// Gallery month filter (3.7.0.59): a Range switch for picking a first
  /// and last month, and Show all.
  final bool allowRange;
  final DateTime? selectedEnd;
  final bool showAllButton;

  final Map<(int, int), int> monthCounts;
  final Map<int, int> yearCounts;
  final Set<(int, int, int)> entryDays;
  final int firstYear;
  final int lastYear;
  final DateTime selected;
  final bool allowEmpty;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final JumpDateFormat? dateFormat;

  @override
  State<JumpPickerDialog> createState() => _JumpPickerDialogState();
}

class _JumpPickerDialogState extends State<JumpPickerDialog> {
  static const double _gap = 8;
  static const double _tileAspect = 1.5;

  late int _year =
      widget.selected.year.clamp(widget.firstYear, widget.lastYear);
  late PageController _pages =
      PageController(initialPage: _year - widget.firstYear);
  final ScrollController _yearScroll = ScrollController();

  /// The typed date, as text [JumpDateFormat.parse] reads.
  String _dateText = '';

  _JumpView _view = _JumpView.months;
  String? _dateError;

  /// Range mode: on when the filter already holds a range. The first tap
  /// sets [_rangeStart], the second [_rangeEnd]; a third starts over.
  late bool _range = widget.allowRange && widget.selectedEnd != null;
  late DateTime? _rangeStart = _range ? widget.selected : null;
  late DateTime? _rangeEnd = _range ? widget.selectedEnd : null;

  /// Pick days: the month shown, and the first and last day tapped.
  DateTime _daysMonth = DateTime(2000);
  DateTime? _dayStart;
  DateTime? _dayEnd;

  /// A year range being picked by long-press (Range on).
  int? _yearRangeStart;

  /// One-time tips (3.7.0.64).
  bool _showYearTip = false;
  bool _showMonthTip = false;

  static int _key(DateTime month) => month.year * 12 + month.month;

  void _tapMonth(int year, int month) {
    if (!_range) {
      Navigator.pop(context, JumpTarget.month(year, month));
      return;
    }
    final picked = DateTime(year, month);
    setState(() {
      if (_rangeStart == null || _rangeEnd != null) {
        _rangeStart = picked;
        _rangeEnd = null;
      } else {
        _rangeEnd = picked;
      }
    });
  }

  void _setRange(bool on) {
    setState(() {
      _range = on;
      _rangeStart = null;
      _rangeEnd = null;
      _yearRangeStart = null;
    });
    if (on &&
        widget.filterMode &&
        !ConfigProvider.instance.get(Settings.filterMonthTipSeen)) {
      setState(() => _showMonthTip = true);
      ConfigProvider.instance.set(Settings.filterMonthTipSeen, true);
    }
  }

  /// Long-press a month (Range on): its days as a small calendar.
  void _openDays(int year, int month) {
    setState(() {
      _daysMonth = DateTime(year, month);
      _dayStart = null;
      _dayEnd = null;
      _view = _JumpView.days;
    });
  }

  void _tapDay(DateTime day) {
    setState(() {
      if (_dayStart == null || _dayEnd != null) {
        _dayStart = day;
        _dayEnd = null;
      } else {
        _dayEnd = day;
      }
    });
  }

  void _finishDays() {
    final start = _dayStart;
    if (start == null) {
      Navigator.pop(context);
      return;
    }
    Navigator.pop(context, JumpTarget.days(start, _dayEnd ?? start));
  }

  void _stepDaysMonth(int delta) {
    final next = DateTime(_daysMonth.year, _daysMonth.month + delta);
    if (next.year < widget.firstYear || next.year > widget.lastYear) return;
    setState(() => _daysMonth = next);
  }

  /// Long-press a year: all of it; with Range on, a first and last year.
  void _longPressYear(int year) {
    if (!_range) {
      Navigator.pop(context, JumpTarget.years(year, year));
      return;
    }
    final start = _yearRangeStart;
    if (start == null) {
      setState(() => _yearRangeStart = year);
      return;
    }
    Navigator.pop(context, JumpTarget.years(start, year));
  }

  void _finishRange() {
    final start = _rangeStart;
    if (start == null) {
      Navigator.pop(context);
      return;
    }
    Navigator.pop(context, JumpTarget.range(start, _rangeEnd ?? start));
  }

  @override
  void dispose() {
    _pages.dispose();
    _yearScroll.dispose();
    super.dispose();
  }

  void _stepYear(int year) {
    if (year < widget.firstYear || year > widget.lastYear) return;
    _pages.animateToPage(year - widget.firstYear,
        duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
  }

  void _showYears() {
    setState(() => _view = _JumpView.years);
    if (widget.filterMode &&
        !ConfigProvider.instance.get(Settings.filterYearTipSeen)) {
      setState(() => _showYearTip = true);
      ConfigProvider.instance.set(Settings.filterYearTipSeen, true);
    }
    // Open with the year being looked at in the middle
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_yearScroll.hasClients) return;
      final position = _yearScroll.position;
      final count = widget.lastYear - widget.firstYear + 1;
      final rows = (count / 3).ceil();
      if (rows == 0) return;
      final content = position.maxScrollExtent + position.viewportDimension;
      final rowExtent = (content + _gap) / rows;
      final row = (_year - widget.firstYear) ~/ 3;
      final target = row * rowExtent -
          (position.viewportDimension - (rowExtent - _gap)) / 2;
      _yearScroll.jumpTo(target.clamp(0.0, position.maxScrollExtent));
    });
  }

  /// Back to the month grid, opened on [year].
  void _showMonths(int year) {
    final old = _pages;
    setState(() {
      // Leaving the year grid drops a half-picked year range (3.7.0.65)
      _yearRangeStart = null;
      _year = year;
      _dateError = null;
      _pages = PageController(initialPage: year - widget.firstYear);
      _view = _JumpView.months;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  void _pickYear(int year) => _showMonths(year);

  void _toggleDate() {
    if (_view == _JumpView.date || _view == _JumpView.days) {
      _showMonths(_year);
    } else {
      setState(() {
        _dateError = null;
        _dateText = '';
        _yearRangeStart = null;
        _view = _JumpView.date;
      });
    }
  }

  void _submitDate() {
    final l10n = AppLocalizations.of(context)!;
    final format = widget.dateFormat ?? JumpDateFormat.of(context);
    final date = format.parse(_dateText);
    String? error;
    if (date == null) {
      error = l10n.jumpDateInvalid(format.hint);
    } else if (_outOfRange(date)) {
      error = l10n.jumpDateOutOfRange;
    } else if (!widget.allowEmpty &&
        (widget.monthCounts[(date.year, date.month)] ?? 0) == 0) {
      error =
          l10n.jumpNoEntriesInMonth(TimeManager.formatMonthYear(date, context));
    }
    if (error != null) {
      setState(() => _dateError = error);
      return;
    }
    Navigator.pop(context, JumpTarget.day(date!));
  }

  bool _outOfRange(DateTime date) {
    final first = widget.firstDate ?? DateTime(widget.firstYear);
    final last = widget.lastDate ?? DateTime(widget.lastYear, 12, 31);
    final firstDay = DateTime(first.year, first.month, first.day);
    final lastDay = DateTime(last.year, last.month, last.day);
    return date.isBefore(firstDay) || date.isAfter(lastDay);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final typing = _view == _JumpView.date;
    final days = _view == _JumpView.days;
    final title = widget.filterMode
        ? switch (_view) {
            _JumpView.months =>
              _range ? l10n.filterByRange : l10n.filterByMonth,
            _JumpView.years => _range ? l10n.filterByRange : l10n.filterByYear,
            _JumpView.date => l10n.filterByDate,
            _JumpView.days => l10n.pickDaysTitle,
          }
        : switch (_view) {
            _JumpView.months => l10n.galleryJumpToMonth,
            _JumpView.years => l10n.jumpToYearTitle,
            _JumpView.date => l10n.jumpToDateTitle,
            _JumpView.days => l10n.pickDaysTitle,
          };

    final summary = widget.filterMode ? _summary(context) : null;

    return AlertDialog(
      titlePadding: const EdgeInsets.fromLTRB(24, 16, 12, 0),
      title: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title),
                if (summary != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      summary,
                      key: const ValueKey('jump-filter-summary'),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.primary),
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            tooltip: typing || days ? l10n.jumpBackToMonths : l10n.jumpTypeDate,
            icon: Icon(typing || days
                ? Icons.calendar_month_rounded
                : Icons.edit_outlined),
            onPressed: _toggleDate,
          ),
        ],
      ),
      contentPadding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      content: SizedBox(
        width: 320,
        child: switch (_view) {
          _JumpView.months => _buildMonths(context),
          _JumpView.years => _buildYears(context),
          _JumpView.date => _buildDate(context),
          _JumpView.days => _buildDays(context),
        },
      ),
      actions: [
        if (widget.showAllButton && !typing && !days)
          TextButton(
            key: const ValueKey('jump-show-all'),
            onPressed: () => Navigator.pop(context, JumpTarget.all()),
            child: Text(l10n.jumpShowAll),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        if (_range && _view == _JumpView.months)
          TextButton(
            key: const ValueKey('jump-range-done'),
            onPressed: _finishRange,
            child: Text(l10n.jumpDone),
          ),
        if (days)
          TextButton(
            key: const ValueKey('jump-days-done'),
            onPressed: _finishDays,
            child: Text(l10n.jumpDone),
          ),
        if (typing)
          TextButton(
            onPressed: _submitDate,
            child: Text(MaterialLocalizations.of(context).okButtonLabel),
          ),
      ],
    );
  }

  // ---- Months ----------------------------------------------------------

  Widget _buildMonths(BuildContext context) {
    final count = widget.lastYear - widget.firstYear + 1;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildYearRow(context),
        if (widget.allowRange) _buildRangeRow(context),
        if (_showMonthTip && _range)
          _tip(
              context,
              winMouseText(
                  AppLocalizations.of(context)!.filterMonthLongPressTip)),
        const SizedBox(height: 8),
        LayoutBuilder(builder: (context, constraints) {
          final tileWidth = (constraints.maxWidth - _gap * 2) / 3;
          final height = tileWidth / _tileAspect * 4 + _gap * 3;
          return SizedBox(
            height: height,
            child: WinPageKeys(
              controller: _pages,
              wheel: true,
              child: PageView.builder(
                key: const ValueKey('jump-months'),
                controller: _pages,
                // A small bounce at the first and last year
                physics: const BouncingScrollPhysics(),
                itemCount: count,
                onPageChanged: (page) =>
                    setState(() => _year = widget.firstYear + page),
                itemBuilder: (context, page) =>
                    _buildMonthGrid(context, widget.firstYear + page),
              ),
            ),
          );
        }),
      ],
    );
  }

  /// "2025 · 2026 ▾ · 2027": the year opens the year grid; the faint
  /// neighbours show there is more to swipe to and step a year when tapped.
  Widget _buildYearRow(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final faint = TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: colorScheme.onSurface.withValues(alpha: 0.38),
    );

    Widget neighbour(int year, Alignment alignment) {
      final inRange = year >= widget.firstYear && year <= widget.lastYear;
      return Expanded(
        child: Align(
          alignment: alignment,
          child: inRange
              ? InkWell(
                  key: ValueKey('jump-neighbour-$year'),
                  borderRadius: BorderRadius.circular(999),
                  onTap: () => _stepYear(year),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Text('$year', style: faint),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      );
    }

    return Row(
      children: [
        neighbour(_year - 1, Alignment.centerRight),
        InkWell(
          key: const ValueKey('jump-year'),
          borderRadius: BorderRadius.circular(999),
          onTap: _showYears,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('$_year',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w600)),
                const Icon(Icons.arrow_drop_down_rounded, size: 22),
              ],
            ),
          ),
        ),
        neighbour(_year + 1, Alignment.centerLeft),
      ],
    );
  }

  /// The Range switch, with a hint while it's on.
  Widget _buildRangeRow(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Expanded(
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 150),
              opacity: _range ? 1 : 0,
              child: Text(
                l10n.jumpRangeHint,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
          ),
          Text(l10n.jumpRange,
              style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(width: 6),
          Transform.scale(
            scale: 0.8,
            child: Switch(
              key: const ValueKey('jump-range-switch'),
              value: _range,
              onChanged: _setRange,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthGrid(BuildContext context, int year) {
    final l10n = AppLocalizations.of(context)!;
    final monthFormat = DateFormat.MMM(TimeManager.currentLocale(context));
    return GridView.count(
      crossAxisCount: 3,
      padding: EdgeInsets.zero,
      mainAxisSpacing: _gap,
      crossAxisSpacing: _gap,
      childAspectRatio: _tileAspect,
      physics: const NeverScrollableScrollPhysics(),
      children: List.generate(12, (index) {
        final month = index + 1;
        final count = widget.monthCounts[(year, month)] ?? 0;
        final name = monthFormat.format(DateTime(year, month));
        final key = year * 12 + month;
        final start = _rangeStart;
        final end = _rangeEnd;
        final bool selected;
        var inRange = false;
        if (_range) {
          selected = (start != null && _key(start) == key) ||
              (end != null && _key(end) == key);
          if (start != null && end != null) {
            final low = _key(start) < _key(end) ? _key(start) : _key(end);
            final high = _key(start) < _key(end) ? _key(end) : _key(start);
            inRange = key > low && key < high;
          }
        } else {
          selected =
              widget.selected.year == year && widget.selected.month == month;
        }
        return _tile(
          context,
          key: ValueKey('jump-month-$year-$month'),
          label: name,
          count: count,
          selected: selected,
          inRange: inRange,
          semantics: '$name, ${l10n.galleryMonthEntries(count)}',
          onTap: () => _tapMonth(year, month),
          onLongPress: widget.filterMode && _range && count > 0
              ? () => _openDays(year, month)
              : null,
        );
      }),
    );
  }

  // ---- Years -----------------------------------------------------------

  Widget _buildYears(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final years = [
      for (var year = widget.firstYear; year <= widget.lastYear; year++) year
    ];
    final grid = ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 300),
      // The edges fade to show there are more years to scroll to
      child: ShaderMask(
        shaderCallback: (rect) => const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Colors.black,
            Colors.black,
            Colors.transparent
          ],
          stops: [0, 0.06, 0.94, 1],
        ).createShader(rect),
        blendMode: BlendMode.dstIn,
        child: GridView.count(
          key: const ValueKey('jump-years'),
          controller: _yearScroll,
          crossAxisCount: 3,
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: 10),
          mainAxisSpacing: _gap,
          crossAxisSpacing: _gap,
          childAspectRatio: _tileAspect,
          children: [
            for (final year in years)
              _tile(
                context,
                key: ValueKey('jump-year-$year'),
                label: '$year',
                count: widget.yearCounts[year] ?? 0,
                selected: _yearRangeStart != null
                    ? _yearRangeStart == year
                    : widget.selected.year == year,
                semantics:
                    '$year, ${l10n.galleryMonthEntries(widget.yearCounts[year] ?? 0)}',
                onTap: () => _pickYear(year),
                onLongPress:
                    widget.filterMode && (widget.yearCounts[year] ?? 0) > 0
                        ? () => _longPressYear(year)
                        : null,
              ),
          ],
        ),
      ),
    );
    if (!_showYearTip) return grid;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _tip(context, winMouseText(l10n.filterYearLongPressTip)),
        grid
      ],
    );
  }

  Widget _tip(BuildContext context, String text) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Icon(Icons.lightbulb_outline_rounded,
              size: 16, color: theme.colorScheme.primary),
          const SizedBox(width: 6),
          Expanded(
            child: Text(text,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ),
        ],
      ),
    );
  }

  /// What's picked so far, live (3.7.0.65): "Showing Mar 2 – Mar 15,
  /// 2022", or what's needed next ("From Mar 2, 2022 · tap the last day").
  String? _summary(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = TimeManager.currentLocale(context);
    switch (_view) {
      case _JumpView.days:
        final start = _dayStart;
        if (start == null) return null;
        final end = _dayEnd;
        if (end == null) {
          return l10n.filterFromDay(DateFormat.yMMMd(locale).format(start));
        }
        final low = start.isBefore(end) ? start : end;
        final high = start.isBefore(end) ? end : start;
        return l10n.filterShowing(dateRangeLabel(context, low, high));
      case _JumpView.years:
        final start = _yearRangeStart;
        if (start == null) return null;
        return l10n.filterFromYear('$start');
      case _JumpView.months:
        if (!_range) return null;
        final start = _rangeStart;
        if (start == null) return null;
        final end = _rangeEnd;
        if (end == null) {
          return l10n.filterFromMonth(DateFormat.yMMM(locale).format(start));
        }
        final low = start.isBefore(end) ? start : end;
        final high = start.isBefore(end) ? end : start;
        return l10n.filterShowing(dateRangeLabel(
            context,
            DateTime(low.year, low.month),
            DateTime(high.year, high.month + 1, 0)));
      case _JumpView.date:
        return null;
    }
  }

  // ---- Days ------------------------------------------------------------

  /// Pick days (3.7.0.64): one month as a small calendar. Tap a first day
  /// and a last one; ‹ › change month, so a run can cross into the next.
  Widget _buildDays(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final locale = TimeManager.currentLocale(context);
    final month = _daysMonth;
    final firstWeekday =
        MaterialLocalizations.of(context).firstDayOfWeekIndex; // 0 = Sunday
    final daysInMonth = DateUtils.getDaysInMonth(month.year, month.month);
    final leading =
        (DateTime(month.year, month.month).weekday % 7 - firstWeekday + 7) % 7;
    final narrowDays = MaterialLocalizations.of(context).narrowWeekdays;
    final start = _dayStart;
    final end = _dayEnd;
    int key(DateTime day) => day.year * 10000 + day.month * 100 + day.day;
    final low = start == null
        ? null
        : end == null || key(start) <= key(end)
            ? start
            : end;
    final high = start == null
        ? null
        : end == null
            ? start
            : key(start) <= key(end)
                ? end
                : start;

    Widget cell(int dayNumber) {
      final day = DateTime(month.year, month.month, dayNumber);
      final hasEntries =
          widget.entryDays.contains((day.year, day.month, day.day));
      final isEnd = (low != null && key(day) == key(low)) ||
          (high != null && key(day) == key(high));
      final inside = low != null &&
          high != null &&
          key(day) > key(low) &&
          key(day) < key(high);
      final background = isEnd
          ? colorScheme.primary
          : inside
              ? colorScheme.primaryContainer
              : Colors.transparent;
      final foreground = isEnd
          ? colorScheme.onPrimary
          : inside
              ? colorScheme.onPrimaryContainer
              : hasEntries
                  ? colorScheme.onSurface
                  : colorScheme.onSurface.withValues(alpha: 0.38);
      return Material(
        key: ValueKey('jump-day-${day.year}-${day.month}-${day.day}'),
        color: background,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => _tapDay(day),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('$dayNumber',
                  style: TextStyle(
                      color: foreground,
                      fontWeight: hasEntries ? FontWeight.w600 : null)),
              Container(
                width: 4,
                height: 4,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: hasEntries && !isEnd
                      ? colorScheme.primary
                      : Colors.transparent,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left_rounded),
              onPressed: month.year > widget.firstYear || month.month > 1
                  ? () => _stepDaysMonth(-1)
                  : null,
            ),
            Expanded(
              child: Text(
                DateFormat.yMMMM(locale).format(month),
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right_rounded),
              onPressed: month.year < widget.lastYear || month.month < 12
                  ? () => _stepDaysMonth(1)
                  : null,
            ),
          ],
        ),
        Text(l10n.pickDaysHint,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: colorScheme.onSurfaceVariant)),
        const SizedBox(height: 8),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          mainAxisSpacing: 2,
          crossAxisSpacing: 2,
          children: [
            for (var i = 0; i < 7; i++)
              Center(
                child: Text(narrowDays[(firstWeekday + i) % 7],
                    style: theme.textTheme.labelSmall
                        ?.copyWith(color: colorScheme.onSurfaceVariant)),
              ),
            for (var i = 0; i < leading; i++) const SizedBox.shrink(),
            for (var d = 1; d <= daysInMonth; d++) cell(d),
          ],
        ),
      ],
    );
  }

  // ---- Date ------------------------------------------------------------

  Widget _buildDate(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final format = widget.dateFormat ?? JumpDateFormat.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      // A fixed template whose parts fill in place (3.7.0.50)
      child: DateTemplateBox(
        key: const ValueKey('jump-date'),
        order: format.order,
        separator: format.separator,
        label: l10n.jumpEnterDate,
        errorText: _dateError,
        onChanged: (parts) {
          _dateText = format.join(parts);
          if (_dateError != null) setState(() => _dateError = null);
        },
        onSubmitted: _submitDate,
      ),
    );
  }

  // ---- Shared tile -----------------------------------------------------

  /// A month or year tile: its name over its entry count with the small
  /// notes icon. Empty ones are dimmed and, unless [allowEmpty], can't be
  /// tapped.
  Widget _tile(
    BuildContext context, {
    required Key key,
    required String label,
    required int count,
    required bool selected,
    required String semantics,
    required VoidCallback onTap,
    bool inRange = false,
    VoidCallback? onLongPress,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasEntries = count > 0;
    final enabled = hasEntries || widget.allowEmpty;
    final background = selected
        ? colorScheme.primary
        : inRange
            ? colorScheme.primaryContainer
            : hasEntries
                ? colorScheme.secondaryContainer
                : colorScheme.surfaceContainerHighest.withValues(alpha: 0.5);
    final foreground = selected
        ? colorScheme.onPrimary
        : inRange
            ? colorScheme.onPrimaryContainer
            : hasEntries
                ? colorScheme.onSecondaryContainer
                : enabled
                    ? colorScheme.onSurfaceVariant
                    : Theme.of(context).disabledColor;
    return Material(
      key: key,
      color: background,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: enabled ? onTap : null,
        onLongPress: enabled ? onLongPress : null,
        // Windows: right-click does what long-press does
        onSecondaryTap: enabled ? onLongPress : null,
        child: Semantics(
          button: enabled,
          label: semantics,
          excludeSemantics: true,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(label,
                  style: TextStyle(
                      color: foreground, fontWeight: FontWeight.w600)),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (hasEntries) ...[
                    Icon(Icons.description_outlined,
                        size: 12, color: foreground),
                    const SizedBox(width: 3),
                  ],
                  Text(hasEntries ? '$count' : '–',
                      style: TextStyle(color: foreground, fontSize: 12)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
