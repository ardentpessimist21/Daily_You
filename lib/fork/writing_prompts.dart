// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

import 'dart:math';

import 'package:daily_you/config_provider.dart';

/// Gentle questions shown as the placeholder of a new, empty entry. They're
/// only hint text: never saved, gone as soon as you type.
class WritingPrompts {
  // Prompts follow the time of day (3.7.0.84); the entry's own time decides,
  // so a backdated entry at 11 pm gets a night prompt.
  static const List<String> _earlyMorning = [
    // 4–8 am
    'What are your plans today?',
    'Did you dream last night?',
    'How did you sleep?',
    "What's one thing you want to get done today?",
  ];
  static const List<String> _morning = [
    // 8 am–12 pm
    "How's your day starting?",
    'What are you looking forward to today?',
    "What's on your mind this morning?",
  ];
  static const List<String> _afternoon = [
    // 12–5 pm
    "How's your day going so far?",
    "What's happened since this morning?",
    "What's taking up your energy today?",
    'What was harder than expected today?',
  ];
  static const List<String> _evening = [
    // 5–9 pm
    'What was the best part of your day?',
    'What made you smile today?',
    'Who made a difference to your day?',
    'What did you learn today?',
    'What happened today that you want to remember?',
    'What did you do just for yourself today?',
    'What small win can you celebrate today?',
    'What surprised you today?',
  ];
  static const List<String> _beforeMidnight = [
    // 9 pm–12 am
    'What tasks did you skip today?',
    'What would make tomorrow a good day?',
    'What do you want to let go of before bed?',
    'Describe today in three words.',
  ];
  static const List<String> _lateNight = [
    // 12–4 am
    "What's keeping you up?",
    "What's on your mind right now?",
    'How are you feeling, honestly?',
  ];
  static const List<String> _anyTime = [
    'What are you grateful for right now?',
    'How are you feeling, honestly?',
  ];

  static List<String> forHour(int hour) {
    final slot = hour < 4
        ? _lateNight
        : hour < 8
            ? _earlyMorning
            : hour < 12
                ? _morning
                : hour < 17
                    ? _afternoon
                    : hour < 21
                        ? _evening
                        : _beforeMidnight;
    return {...slot, ..._anyTime}.toList();
  }

  /// A prompt for [at]'s time of day (now by default), or null when prompts
  /// are off or the app isn't in English (the prompts aren't translated yet).
  static String? pick(String languageCode, {DateTime? at}) {
    if (!ConfigProvider.instance.get(Settings.writingPrompts)) return null;
    if (languageCode != 'en') return null;
    final prompts = forHour((at ?? DateTime.now()).hour);
    return prompts[Random().nextInt(prompts.length)];
  }
}
