// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

import 'dart:math';

import 'package:daily_you/config_provider.dart';
import 'package:daily_you/fork/profile.dart';
import 'package:daily_you/models/entry.dart';

/// A prompt pack that can be switched on or off in Settings › Writing
/// prompts (3.7.0.85).
class PromptPack {
  const PromptPack(this.setting, this.name, this.hint);

  final Setting<bool> setting;
  final String name;
  final String hint;

  bool get on => ConfigProvider.instance.get(setting);
}

/// Gentle questions shown as the placeholder of a new, empty entry. They're
/// only hint text: never saved, gone as soon as you type.
///
/// Which pool a prompt comes from, first match wins (3.7.0.85): a mood
/// follow-up once a mood is picked, special days (birthday, New Year, the
/// first entry of a month), back after a break (3+ days), the monthly review
/// (last day of the month), then the time-of-day slot with the day-of-week
/// prompts and any packs that are on. The last 10 prompts shown are skipped.
class WritingPrompts {
  // Time of day; the entry's own time decides, so a backdated entry at
  // 11 pm gets a night prompt (3.7.0.84)
  static const List<String> earlyMorning = [
    // 4–8 am
    'What are your plans today?',
    'Did you dream last night?',
    'How did you sleep?',
    "What's one thing you want to get done today?",
    "What's your intention for today?",
    'What would make today feel worth it?',
    'How does your body feel this morning?',
    "What's the first thing on your mind?",
    "What's one kind thing you can do today?",
    'What are you nervous about today?',
  ];
  static const List<String> morning = [
    // 8 am–12 pm
    "How's your day starting?",
    'What are you looking forward to today?',
    "What's on your mind this morning?",
    "What's your main focus this morning?",
    'What did you have for breakfast?',
    'Who do you hope to see today?',
    "What's one thing you'd like to learn today?",
    'What can you let slide today?',
    "How's your energy right now?",
    "How's the weather affecting your mood?",
  ];
  static const List<String> afternoon = [
    // 12–5 pm
    "How's your day going so far?",
    "What's happened since this morning?",
    "What's taking up your energy today?",
    'What was harder than expected today?',
    "What's gone well so far today?",
    'Have you taken a break today?',
    "What's the most interesting thing you've heard today?",
    "What's still on your to-do list?",
    'What would you redo from this morning?',
    'How are you really doing right now?',
  ];
  static const List<String> evening = [
    // 5–9 pm
    'What was the best part of your day?',
    'What made you smile today?',
    'Who made a difference to your day?',
    'What did you learn today?',
    'What happened today that you want to remember?',
    'What did you do just for yourself today?',
    'What small win can you celebrate today?',
    'What surprised you today?',
    'What did you eat today that you enjoyed?',
    'What conversation stuck with you today?',
  ];
  static const List<String> beforeMidnight = [
    // 9 pm–12 am
    'What tasks did you skip today?',
    'What would make tomorrow a good day?',
    'What do you want to let go of before bed?',
    'Describe today in three words.',
    'What are you proud of today?',
    'What could you have done differently?',
    "What's unfinished, and is that okay?",
    'What do you want to remember tomorrow?',
    'Who would you like to thank today?',
    'How do you want to feel when you wake up?',
  ];
  static const List<String> lateNight = [
    // 12–4 am
    "What's keeping you up?",
    "What's on your mind right now?",
    'How are you feeling, honestly?',
    'What would help you rest right now?',
    'What worry can wait until morning?',
    'What are you hoping for?',
    'What does tonight feel like?',
    'What would you tell yourself tomorrow morning?',
    "What's something you haven't told anyone?",
    "What can't you put down tonight?",
  ];
  static const List<String> anyTime = [
    'What are you grateful for right now?',
    'How are you feeling, honestly?',
  ];

  // Mixed into that day's pool
  static const Map<int, List<String>> dayOfWeek = {
    DateTime.monday: [
      "What's your focus this week?",
      "What's one thing you want to finish this week?",
    ],
    DateTime.friday: [
      "What's one win from this week?",
      'What are you looking forward to this weekend?',
    ],
    DateTime.sunday: [
      'How was your week, in a sentence?',
      'What do you want to do differently next week?',
    ],
  };

  static const List<String> monthlyReview = [
    'What stood out this month?',
    'What are you proud of this month?',
    'What do you want to leave in this month?',
  ];
  static const List<String> birthday = [
    'What do you want this year to bring?',
    'How are you celebrating today?',
  ];
  static const List<String> newYear = [
    'What do you want from this year?',
    'What are you leaving behind in last year?',
  ];
  static const List<String> newMonth = [
    'What do you want this month to be about?',
  ];
  // {n} becomes the number of days
  static const List<String> backAfterBreak = [
    "It's been {n} days. What's happened since?",
    "Welcome back. What's been going on?",
    "What's changed since you last wrote?",
  ];
  static const int breakDays = 3;

  static const Map<int, List<String>> moodFollowUp = {
    2: ['What made today great?', 'What do you want to remember about today?'],
    1: ['What went right today?', 'What gave you a lift today?'],
    0: [
      "What's one thing that stood out today?",
      'What would have made today better?',
    ],
    -1: ["What's weighing on you?", 'What would help right now?'],
    -2: [
      'What happened? Write as much or as little as you like.',
      'What do you need right now?',
    ],
  };

  // Packs
  static const List<String> gratitude = [
    "What's one small thing you're thankful for?",
    'Who are you grateful for today, and why?',
    "What do you take for granted that you're glad you have?",
    'What made today easier?',
    'What comfort did you enjoy today?',
    "What's something beautiful you noticed?",
    'Who helped you recently?',
    'What are you looking forward to?',
  ];
  static const List<String> work = [
    'What went well on shift today?',
    'What do you want to leave at work?',
    'Who did you help today?',
    'What was the hardest part of work today?',
    'What did you learn at work today?',
    'Did anyone thank you today?',
    "What would make tomorrow's shift easier?",
    'How are you feeling after work?',
  ];
  static const List<String> health = [
    "How's your body feeling today?",
    'Did you drink enough water today?',
    'How did you sleep last night?',
    'Did you move your body today?',
    'What did you eat that made you feel good?',
    'Where are you holding tension right now?',
    'Did you take a break today?',
    'What does your body need tonight?',
  ];
  static const List<String> reflection = [
    "What's a belief you've changed your mind about?",
    'What would your younger self think of today?',
    'What are you avoiding?',
    "What's something you keep thinking about?",
    'What pattern have you noticed in yourself lately?',
    "What would you do if you weren't afraid?",
    'What matters most to you right now?',
    "What's a lesson you keep relearning?",
  ];
  // Only from people long gone; each ends in a question
  static const List<String> quotes = [
    '“Know thyself.” (Delphic maxim) What have you learned about yourself '
        'lately?',
    '“The unexamined life is not worth living.” (Socrates) What have you '
        'been avoiding thinking about?',
    '“A journey of a thousand miles begins with a single step.” (Lao Tzu) '
        'What small step can you take today?',
    '“We suffer more often in imagination than in reality.” (Seneca) What '
        'are you worrying about that hasn’t happened?',
    '“Rather than love, than money, than fame, give me truth.” (Thoreau) '
        'What truth have you been putting off?',
    '“Hope is the thing with feathers.” (Emily Dickinson) What are you '
        'hoping for right now?',
    '“This too shall pass.” (old Persian saying) What hard thing do you '
        'know will pass?',
    '“No man ever steps in the same river twice.” (after Heraclitus) '
        'What’s changing in your life right now?',
  ];

  static const PromptPack timePack = PromptPack(Settings.promptPackTime,
      'Time of day', 'Plans in the morning, skipped tasks before midnight');
  static const List<PromptPack> packs = [
    timePack,
    PromptPack(Settings.promptPackGratitude, 'Gratitude',
        'Small things you are thankful for'),
    PromptPack(Settings.promptPackWork, 'Work',
        'After a shift: what went well, what to leave behind'),
    PromptPack(Settings.promptPackHealth, 'Health',
        'Sleep, water, movement, how your body feels'),
    PromptPack(Settings.promptPackReflection, 'Reflection',
        'Bigger questions about yourself'),
    PromptPack(Settings.promptPackQuotes, 'Quotable Quotes',
        'A short quote from long ago, then a question'),
  ];

  static List<String> _packPrompts(PromptPack pack) =>
      switch (pack.setting.key) {
        'promptPackGratitude' => gratitude,
        'promptPackWork' => work,
        'promptPackHealth' => health,
        'promptPackReflection' => reflection,
        'promptPackQuotes' => quotes,
        _ => const [],
      };

  static List<String> forHour(int hour) => hour < 4
      ? lateNight
      : hour < 8
          ? earlyMorning
          : hour < 12
              ? morning
              : hour < 17
                  ? afternoon
                  : hour < 21
                      ? evening
                      : beforeMidnight;

  /// The pool for an entry at [at], first match wins (see the class note).
  /// [entries] are past entries, used for "first of the month" and breaks.
  static List<String> poolFor(DateTime at,
      {int? mood, List<Entry> entries = const []}) {
    if (mood != null && moodFollowUp.containsKey(mood)) {
      return moodFollowUp[mood]!;
    }
    final day = DateTime(at.year, at.month, at.day);
    final before = entries.where((e) => e.timeCreate.isBefore(day)).toList();
    if (Profile.isBirthday(at)) return birthday;
    if (at.month == 1 && at.day == 1) return newYear;
    final sameMonth = entries.any(
        (e) => e.timeCreate.year == at.year && e.timeCreate.month == at.month);
    if (entries.isNotEmpty && !sameMonth) return newMonth;
    if (before.isNotEmpty) {
      final last = before
          .map((e) => e.timeCreate)
          .reduce((a, b) => a.isAfter(b) ? a : b);
      final gap =
          day.difference(DateTime(last.year, last.month, last.day)).inDays;
      final today = entries.any((e) =>
          e.timeCreate.year == at.year &&
          e.timeCreate.month == at.month &&
          e.timeCreate.day == at.day);
      if (gap >= breakDays && !today) {
        return [for (final p in backAfterBreak) p.replaceAll('{n}', '$gap')];
      }
    }
    if (DateTime(at.year, at.month + 1, 0).day == at.day) {
      return monthlyReview;
    }
    final pool = <String>{};
    if (timePack.on) {
      pool
        ..addAll(forHour(at.hour))
        ..addAll(anyTime)
        ..addAll(dayOfWeek[at.weekday] ?? const []);
    }
    for (final pack in packs) {
      if (pack != timePack && pack.on) pool.addAll(_packPrompts(pack));
    }
    return pool.isEmpty ? anyTime : pool.toList();
  }

  static List<String> _recent() {
    final raw = ConfigProvider.instance.get(Settings.recentPrompts);
    return raw.isEmpty ? <String>[] : raw.split('\n');
  }

  static void _remember(String prompt) {
    final recent = _recent()..remove(prompt);
    recent.insert(0, prompt);
    ConfigProvider.instance
        .set(Settings.recentPrompts, recent.take(10).join('\n'));
  }

  /// A prompt for an entry at [at] (now by default), or null when prompts
  /// are off or the app isn't in English (the prompts aren't translated yet).
  /// [except] is skipped too, for 🔀.
  static String? pick(String languageCode,
      {DateTime? at,
      int? mood,
      List<Entry> entries = const [],
      String? except}) {
    if (!ConfigProvider.instance.get(Settings.writingPrompts)) return null;
    if (languageCode != 'en') return null;
    final pool = poolFor(at ?? DateTime.now(), mood: mood, entries: entries);
    final recent = _recent().toSet();
    var choices = pool.where((p) => p != except && !recent.contains(p));
    if (choices.isEmpty) choices = pool.where((p) => p != except);
    final list = choices.isEmpty ? pool : choices.toList();
    final prompt = list.elementAt(Random().nextInt(list.length));
    _remember(prompt);
    return prompt;
  }
}
