// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

import 'package:daily_you/fork/editor_buttons.dart';
import 'package:daily_you/fork/home_greeting.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

TextEditingController _select(String text, int start, int end) =>
    TextEditingController.fromValue(TextEditingValue(
        text: text,
        selection: TextSelection(baseOffset: start, extentOffset: end)));

void main() {
  group('Update M: list buttons on several lines', () {
    test('numbers every selected line, skipping blank ones', () {
      const text = 'eggs\n\nmilk\nbread';
      final c = _select(text, 1, text.length - 2);
      EditorButtons.applyListToLines(c, EditorListKind.number);
      expect(c.text, '1. eggs\n\n2. milk\n3. bread');
    });

    test('partly selected lines count', () {
      const text = 'one\ntwo\nthree';
      final c = _select(text, 2, 5);
      EditorButtons.applyListToLines(c, EditorListKind.bullet);
      expect(c.text, '- one\n- two\nthree');
    });

    test('tapping again when every line has it takes it off', () {
      const text = '- one\n- two';
      final c = _select(text, 0, text.length);
      EditorButtons.applyListToLines(c, EditorListKind.bullet);
      expect(c.text, 'one\ntwo');
    });

    test('switching type swaps the markers', () {
      const text = '1. one\n2. two';
      final c = _select(text, 0, text.length);
      EditorButtons.applyListToLines(c, EditorListKind.check);
      expect(c.text, '- [ ] one\n- [ ] two');
    });

    test('a ticked checklist counts as a checklist for toggling off', () {
      const text = '- [x] one\n- [ ] two';
      final c = _select(text, 0, text.length);
      EditorButtons.applyListToLines(c, EditorListKind.check);
      expect(c.text, 'one\ntwo');
    });

    test('a selection ending at the start of a line leaves that line', () {
      const text = 'one\ntwo\nthree';
      final c = _select(text, 0, 4);
      EditorButtons.applyListToLines(c, EditorListKind.bullet);
      expect(c.text, '- one\ntwo\nthree');
    });
  });

  group('greeting punctuation', () {
    test('statements get "!"', () {
      expect(HomeGreeting.punctuate("Up and at 'em"), "Up and at 'em!");
      expect(HomeGreeting.punctuate('Good morning, ardent'),
          'Good morning, ardent!');
    });

    test('questions and trailing dots stay', () {
      expect(HomeGreeting.punctuate('Still up?'), 'Still up?');
      expect(HomeGreeting.punctuate('Dear diary...'), 'Dear diary...');
    });
  });
}
