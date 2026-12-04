// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

import 'package:daily_you/config_provider.dart';
import 'package:daily_you/custom_locale_delegates.dart';
import 'package:daily_you/database/entry_store.dart';
import 'package:daily_you/fork/stats/customize_tags_page.dart';
import 'package:daily_you/fork/sync_copies.dart';
import 'package:daily_you/fork/sync_copies_page.dart';
import 'package:daily_you/fork/stats/explore_pages.dart';
import 'package:daily_you/fork/stats/mood_cleanup.dart';
import 'package:daily_you/fork/stats/my_tags.dart';
import 'package:daily_you/fork/stats/stats_insights.dart';
import 'package:daily_you/fork/stats/stats_scope.dart';
import 'package:daily_you/fork/stats/subject_page.dart';
import 'package:daily_you/fork/stats/writing_page.dart';
import 'package:daily_you/l10n/generated/app_localizations.dart';
import 'package:daily_you/models/entry.dart';
import 'package:daily_you/models/tag.dart';
import 'package:daily_you/pages/statistics_page.dart';
import 'package:daily_you/providers/entries_provider.dart';
import 'package:daily_you/providers/entry_attachments_provider.dart';
import 'package:daily_you/providers/tags_provider.dart';
import 'package:daily_you/stats/stats_range.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../support/config_provider_harness.dart';

final _t0 = DateTime(2026, 1, 1);

Entry _entry(int id, DateTime time, {int? mood, String text = 'a b c'}) =>
    Entry(id: id, text: text, timeCreate: time, timeModified: time, mood: mood);

Tag _tag(int id, String name) => Tag(
    id: id,
    name: name,
    tagType: TagType.label,
    timeCreate: _t0,
    timeModified: _t0);

EntryTag _use(int tagId, int entryId) =>
    EntryTag(entryId: entryId, tagId: tagId, timeCreate: _t0);

Widget _app(Widget home) => MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: ConfigProvider.instance),
        ChangeNotifierProvider.value(value: EntriesProvider.instance),
        ChangeNotifierProvider.value(value: EntryAttachmentsProvider.instance),
        ChangeNotifierProvider.value(value: TagsProvider.instance),
      ],
      child: MaterialApp(
        localizationsDelegates: <LocalizationsDelegate<dynamic>>[
          AppLocalizations.delegate,
          ...appLocalizationsDelegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    );

/// 60 days up to yesterday: "Gym" on even days (mood 2), the rest mood -1.
/// "Work" every third day.
void _fill() {
  final today = DateUtils.dateOnly(DateTime.now());
  final entries = <Entry>[];
  final uses = <EntryTag>[];
  for (var i = 1; i <= 60; i++) {
    final day = today.subtract(Duration(days: i));
    final gym = i.isEven;
    entries.add(_entry(i, day.add(const Duration(hours: 9, milliseconds: 5)),
        mood: gym ? 2 : -1, text: 'word ' * (i % 7 + 1)));
    if (gym) uses.add(_use(1, i));
    if (i % 3 == 0) uses.add(_use(2, i));
  }
  EntryStore.instance.entries = entries;
  TagsProvider.instance.tags = [_tag(1, 'Gym'), _tag(2, 'Work')];
  TagsProvider.instance.debugSetEntryTags(uses);
  EntriesProvider.instance.searchText = 'x';
  EntriesProvider.instance.searchText = '';
}

Future<void> _pump(WidgetTester tester, Widget page) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 2.6;
  addTearDown(tester.view.reset);
  StatsScope.reset();
  MyTags.reset();
  _fill();
  await tester.pumpWidget(_app(page));
  await tester.pumpAndSettle();
}

/// testWidgets, then lets settings writes (1 s debounce) finish.
void _page(String name, Future<void> Function(WidgetTester) body) =>
    testWidgets(name, (tester) async {
      await body(tester);
      await tester.pump(const Duration(seconds: 2));
    });

void main() {
  useTemporaryConfig();

  group('numbers', () {
    test('Mood By Day starts the week on the calendar\'s first day', () {
      final days = moodByWeekday([
        _entry(1, DateTime(2026, 11, 29, 9), mood: 2), // Sunday
        _entry(2, DateTime(2026, 11, 30, 9), mood: -2), // Monday
      ], firstWeekday: DateTime.sunday);
      expect(days.first.weekday, DateTime.sunday);
      expect(days.first.average, 2);
      expect(days[1].weekday, DateTime.monday);
      expect(days[1].average, -2);
      expect(days.length, 7);
    });

    test('Influences follow upstream: tagged logs, strongest first', () {
      _fill();
      final found = moodInfluences(EntriesProvider.instance.entries,
          TagsProvider.instance.entryTags, TagsProvider.instance.tags);
      expect(found.map((i) => i.tag.name), ['Gym', 'Work']);
      expect(found.first.swing, 3);
      expect(found.last.swing, lessThan(0));
    });

    test('Influences need 8 logs each side', () {
      final today = DateTime(2026, 11, 1);
      final entries = [
        for (var i = 1; i <= 10; i++)
          _entry(i, today.add(Duration(days: i)), mood: i <= 5 ? 2 : -2)
      ];
      final uses = [for (var i = 1; i <= 10; i++) _use(i <= 5 ? 1 : 2, i)];
      expect(
          moodInfluences(entries, uses, [_tag(1, 'Gym'), _tag(2, 'Work')]),
          isEmpty);
    });

    test('Most used ranks by days used', () {
      _fill();
      final ranked = mostUsedTags(EntriesProvider.instance.entries,
          TagsProvider.instance.entryTags, TagsProvider.instance.tags);
      expect(ranked.map((t) => t.name), ['Gym', 'Work']);
    });

    test('a picked year covers that year up to today', () {
      final days = StatsDays.of(const [], StatsRange.allTime, 2025,
          now: DateTime(2026, 3, 1));
      expect(days.first, DateTime(2025));
      expect(days.last, DateTime(2025, 12, 31));
      expect(days.dayCount, 365);
    });

    test('Writing: longest log, busiest weekday and days logged', () {
      final entries = [
        _entry(1, DateTime(2026, 11, 30, 9), text: 'one two three'),
        _entry(2, DateTime(2026, 11, 30, 20), text: 'one'),
        _entry(3, DateTime(2026, 11, 24, 9), text: 'one two'),
      ];
      final s = writingSummary(
          entries, StatsDays(DateTime(2026, 11, 21), DateTime(2026, 11, 30)));
      expect(s.longest!.id, 1);
      expect(s.words, 6);
      expect(s.daysWritten, 2);
      expect(s.dayShare, 0.2);
      expect(s.busiestWeekdays, [DateTime.monday]);
    });

    test('mood check only finds unedited whole-second lowest moods', () {
      final imported = DateTime(2020, 5, 1, 10, 30);
      final found = unratedLookingEntries([
        _entry(1, imported, mood: -2),
        Entry(
            id: 2,
            text: '',
            mood: -2,
            timeCreate: imported,
            timeModified: imported.add(const Duration(minutes: 1))),
        _entry(3, DateTime(2026, 1, 1, 9, 0, 0, 123), mood: -2),
        _entry(4, imported, mood: -1),
      ]);
      expect(found.map((e) => e.id), [1]);
    });
  });

  group('pages', () {
    _page('main page: Mood card, tiles, media count', (tester) async {
      await _pump(tester, const Scaffold(body: StatsPage()));
      expect(find.byKey(const ValueKey('stats-mood-card')), findsOneWidget);
      expect(find.byKey(const ValueKey('tag-tile-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('tag-tile-2')), findsOneWidget);
      expect(find.textContaining('of days'), findsWidgets);
    });

    _page('streak area opens Writing', (tester) async {
      await _pump(tester, const Scaffold(body: StatsPage()));
      await tester.tap(find.byKey(const ValueKey('stats-streak-area')));
      await tester.pumpAndSettle();
      expect(find.byType(WritingPage), findsOneWidget);
      expect(find.text('Day Streak'), findsOneWidget);
      expect(find.byKey(const ValueKey('writing-days-card')), findsOneWidget);
      expect(find.byKey(const ValueKey('writing-tile-longest')), findsOneWidget);
    });

    _page('Mood card opens the Mood page with Influences',
        (tester) async {
      await _pump(tester, const Scaffold(body: StatsPage()));
      await tester.tap(find.byKey(const ValueKey('stats-mood-card')));
      await tester.pumpAndSettle();
      expect(find.byType(SubjectStatsPage), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Influences Mood'), 300,
          scrollable: find.byType(Scrollable).last);
      expect(find.text('Present'), findsOneWidget);
      expect(find.byKey(const ValueKey('influence-1')), findsOneWidget);
    });

    _page('a tile opens that tag\'s page', (tester) async {
      await _pump(tester, const Scaffold(body: StatsPage()));
      await tester.ensureVisible(find.byKey(const ValueKey('tag-tile-2')));
      await tester.tap(find.byKey(const ValueKey('tag-tile-2')));
      await tester.pumpAndSettle();
      expect(find.byType(SubjectStatsPage), findsOneWidget);
      expect(find.text('Work'), findsWidgets);
      expect(find.byKey(const ValueKey('stat-headline')), findsOneWidget);
      expect(find.text('of Days'), findsOneWidget);
      expect(find.text('Longest Streak'), findsOneWidget);
      expect(find.byKey(const ValueKey('label-calendar')), findsOneWidget);
    });

    _page('a year picked on one page holds on the others',
        (tester) async {
      await _pump(tester, const Scaffold(body: StatsPage()));
      StatsScope.setYear(DateTime.now().year);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('stats-streak-area')));
      await tester.pumpAndSettle();
      expect(StatsScope.window.value.year, DateTime.now().year);
      StatsScope.setRange(StatsRange.month);
      expect(StatsScope.window.value.year, isNull);
    });

    _page('My tags starts as Most used, then is your own list',
        (tester) async {
      await _pump(tester, const Scaffold(body: StatsPage()));
      await tester.ensureVisible(find.text('My tags'));
      await tester.tap(find.text('My tags'));
      await tester.pumpAndSettle();
      expect(MyTags.tags.value, [1, 2]);
      expect(find.byKey(const ValueKey('customize-my-tags')), findsOneWidget);

      await tester.pumpWidget(
          _app(const CustomizeTagsPage(startWith: [1, 2])));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.close_rounded).first);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('my-tags-done')));
      await tester.pumpAndSettle();
      expect(MyTags.tags.value, [2]);
      expect(MyTags.mode.value, 'mine');
    });

    _page('Media page: pills filter by kind', (tester) async {
      await _pump(tester, const PhotosPage());
      expect(find.text('Media'), findsOneWidget);
      expect(find.byKey(const ValueKey('media-pill-image')), findsOneWidget);
      expect(find.byKey(const ValueKey('media-pill-video')), findsOneWidget);
      expect(find.byKey(const ValueKey('media-pill-audio')), findsOneWidget);
    });

    _page('Sync copy review: missing, side by side, choices', (tester) async {
      final mine = DateUtils.dateOnly(DateTime.now())
          .subtract(const Duration(days: 1))
          .add(const Duration(hours: 9, milliseconds: 5));
      final copy = SyncCopy.parse('daily_you.conflict-20261202-101500-pc.db')!;
      await _pump(
          tester,
          CopyReviewPage(
            copy: copy,
            loader: (_) async => [
              CopyEntry(_entry(900, mine, text: 'Edited on PC'), const [],
                  const []),
              CopyEntry(_entry(901, DateTime(2020, 1, 1, 8), text: 'Only PC'),
                  const [], const []),
            ],
          ));
      expect(find.text('Copy from your PC'), findsOneWidget);
      expect(find.text('Missing here'), findsOneWidget);
      expect(find.text('Bring back all'), findsOneWidget);
      expect(find.text('Different on your PC'), findsOneWidget);
      expect(find.text('Yours'), findsOneWidget);
      expect(find.text("PC's"), findsOneWidget);
      expect(find.text('Keep both'), findsOneWidget);
      expect(find.text('Use PC\'s'), findsOneWidget);
    });
  });
}

