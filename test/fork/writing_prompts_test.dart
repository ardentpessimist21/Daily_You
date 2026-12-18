import 'package:daily_you/config_provider.dart';
import 'package:daily_you/fork/writing_prompts.dart';
import 'package:daily_you/models/entry.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Entry _on(DateTime time) =>
    Entry(text: 'x', timeCreate: time, timeModified: time);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  // A Tuesday evening mid-month with an entry yesterday: the plain pool
  final tue = DateTime(2026, 12, 15, 19);
  final yesterday = [_on(DateTime(2026, 12, 14, 20))];

  test('time of day picks the slot, with packs that are on', () {
    final pool = WritingPrompts.poolFor(tue, entries: yesterday);
    expect(pool, containsAll(WritingPrompts.evening));
    expect(pool, containsAll(WritingPrompts.gratitude));
    expect(pool, isNot(contains(WritingPrompts.work.first)));
    expect(pool, isNot(contains(WritingPrompts.morning.first)));
  });

  test('a mood comes first', () {
    expect(WritingPrompts.poolFor(tue, mood: -1, entries: yesterday),
        WritingPrompts.moodFollowUp[-1]);
  });

  test('New Year, first of the month, break and monthly review', () {
    expect(WritingPrompts.poolFor(DateTime(2027, 1, 1, 9), entries: yesterday),
        WritingPrompts.newYear);
    expect(WritingPrompts.poolFor(DateTime(2027, 2, 3, 9), entries: yesterday),
        WritingPrompts.newMonth);
    final gap = WritingPrompts.poolFor(DateTime(2026, 12, 19, 9),
        entries: yesterday);
    expect(gap.first, "It's been 5 days. What's happened since?");
    expect(
        WritingPrompts.poolFor(DateTime(2026, 12, 31, 9),
            entries: [_on(DateTime(2026, 12, 30, 9))]),
        WritingPrompts.monthlyReview);
  });

  test('Monday mixes in the week prompts', () {
    final pool = WritingPrompts.poolFor(DateTime(2026, 12, 14, 9),
        entries: [_on(DateTime(2026, 12, 13, 9))]);
    expect(pool, containsAll(WritingPrompts.dayOfWeek[DateTime.monday]!));
  });

  test('every pack off falls back to any-time prompts', () async {
    for (final pack in WritingPrompts.packs) {
      await ConfigProvider.instance.set(pack.setting, false);
    }
    expect(WritingPrompts.poolFor(tue, entries: yesterday),
        WritingPrompts.anyTime);
    for (final pack in WritingPrompts.packs) {
      await ConfigProvider.instance.set(pack.setting, pack.setting.defaultValue);
    }
  });

  test('shuffle never repeats the current prompt', () {
    final first = WritingPrompts.pick('en', at: tue, entries: yesterday)!;
    for (var i = 0; i < 20; i++) {
      final next =
          WritingPrompts.pick('en', at: tue, entries: yesterday, except: first);
      expect(next, isNot(first));
    }
  });
}
