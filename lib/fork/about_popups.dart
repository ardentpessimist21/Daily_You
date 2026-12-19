// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

import 'package:daily_you/device_info_service.dart';
import 'package:daily_you/widgets/app_dialog.dart';
import 'package:material_ui/material_ui.dart';

/// About's plain-text pop-ups (3.7.0.83): What's new from the Version row,
/// and Tips and Tricks. Keep both up to date with every build.
class AboutPopups {
  static const String whatsNew = '''3.7.0.86 · Dec 2026
• Settings › Sync: connect Daily You to Syncthing on this device with its API key
• ☁ on Home shows sync status; tap it for details, Sync now and Open Syncthing
• Waits for your PC's newer changes before you write
• Tells Syncthing to sync right after you save
• Editing lock: warns when the other device is writing, with Read only or Take over
• Sync copies merge by themselves; only an entry edited on both devices is left to review
• A warning when the other device isn't connected

3.7.0.85 · Dec 19
• Prompts follow the time of day: plans and dreams in the morning, skipped tasks before midnight
• About 60 prompts, plus Monday, Friday and Sunday ones and a monthly review
• Special prompts on your birthday, New Year and the first entry of a month
• "It's been 4 days. What's happened since?" after a break
• Pick a mood and the prompt follows it
• 🔀 swaps the prompt; the last 10 you saw are skipped
• Prompt packs in Settings › Writing prompts: Gratitude, Work, Health, Reflection, Quotable Quotes
• Floating button: wider touch area that wins over the back swipe, with a Touch area setting
• Floating button moves above the keyboard
• Settings › Quick entry tidied up

3.7.0.84 · Dec 18
• Slower stats animation: the number rolls, the +N holds, then floats away
• Logs in the header opens your logs list
• Chips and Cards: no ✨ on the open header; any flashback clears the dot
• Profile picture no longer goes blank after closing the app

3.7.0.83 · Dec 13
• Daily backups no longer stop while the phone sleeps
• No more backup notification stuck at 0%, and no crash loop
• Sharing an entry with photos also copies its text
• ✨ plain with a small red dot until opened that day
• ✨ and ⚙️ always white with a soft shadow on the cover
• + and ☆ sized to match the other top-bar icons
• A proper ↵ icon after the editor's prompt
• Version opens this list; Tips and Tricks in About

3.7.0.82 · Dec 10
• Chips and Cards headers share one size, left-aligned
• Stats roll up with a +1 when they rise
• Greetings end with punctuation
• Empty entry shows ✕; Enter turns the prompt into a heading
• List buttons work on every selected line
• Share › Copy text keeps line breaks
• About shows the fork and special thanks

3.7.0.81 · Dec 9
• Profile header fixes: folding, stats, parallax, tappable stats

3.7.0.80 · Dec 9
• Home profile header with cover and profile picture

3.7.0.79 · Dec 6
• Floating button in its own process (less memory)

3.7.0.78 · Dec 5
• Memory clean-up, quick entry Open in app, Statistics Mood and tag pages

3.7.0.77 · Dec 3
• Memory fix: quick entry in its own process

3.7.0.76 · Dec 2
• Statistics overhaul and Sync copies

3.7.0.74–75 · Dec 2
• Sync fix: loads the other device's changes, never writes over them

3.7.0.67–70 · Nov 28
• Share into an entry by search
• Floating button pie: Photo, Video, Audio, Daily You
• Quick entry attachments (📎)

3.7.0.66 · Nov 25
• Update D: import and export (CSV, JSON, Day One, Markdown)

3.7.0.64–65 · Nov 24–25
• Gallery filter pills, scrolling editor toolbar
• Date filter shows what's picked

3.7.0.62–63 · Nov 24
• Lighter on memory with long entries and photos

3.7.0.59–60 · Nov 20–21
• Gallery redesign and month filter, then lag fixes

3.7.0.58 · Nov 18
• Timeline redesign

3.7.0.57 · Nov 18
• Mood-coloured calendar and the Moods page

3.7.0.56 · Nov 18
• Editor app bar like Daily You 3.9.0

3.7.0.55 · Nov 17
• Profile and first run, birthday greeting

3.7.0.54 · Nov 17
• The floating button

3.7.0.51–53 · Nov 14–16
• Quick entry from any app

3.7.0.50 · Nov 14
• Date template box; templates can carry a place

3.7.0.49 · Nov 11
• Jump to month on Home, Gallery and the share screen

3.7.0.45–48 · Nov 9–10
• Settings regroup, card look, Statistics update

3.7.0.43–44 · Nov 4–9
• Add a place revamp, location pills, place search

3.7.0.37–42 · Nov 1–4
• Settings › Tags rework, pinned lists, Places filter
• Navigation and share-in fixes

Earlier · Oct 2026
• Full entries in the Timeline
• Editor toolbar, settings in backups, long-entry lag fixes
• Tag picker with Frequent tags, Gallery and Quick filters''';

  static const String tips = '''Home and calendar
• Tap Home again to jump to this month, again to open the header
• Swipe the calendar to fold the header
• Drag the folded greeting bar down to open the header
• Long-press a day for its menu
• Tap Streak, Great Days or Logs to see them in Statistics

Editor
• Press Enter on an empty entry to insert the prompt as a heading
• Tap 🔀 for another prompt, or pick a mood for one that fits it
• Select several lines, then tap a list button
• Long-press a toolbar button for its second action

Tags
• In Add Tags, type and press Enter to add the top match

Gallery
• Tap Gallery again to jump to the top
• Date filter: long-press a year to pick all of it
• With Range on, long-press a month to pick days
• Tap ‹ to fold the filter row to icons
• Keywords: press Enter to add each word

Sync
• Tap ☁ on Home for sync status; its dot is green when everything's in
• Read only? Tap Take over on the banner to write on this device
• Hide the offline warning from the Sync sheet until the other device connects

Sharing
• Sharing an entry with photos also copies its text — paste it if the app drops it

Quick entry
• Long-press the floating button for Photo, Video, Audio or Daily You
• Drag the floating button to ✕ to hide it
• Swipes on the floating button move it instead of going Back; set how far in it can be grabbed in Settings › Quick entry''';

  static Future<void> showWhatsNew(BuildContext context) => _show(
      context,
      "What's new",
      'Daily You Dev ${DeviceInfoService().appInfo?.version ?? ''}'.trim(),
      whatsNew);

  static Future<void> showTips(BuildContext context) =>
      _show(context, 'Tips and Tricks', 'Things that are easy to miss', tips);

  static Future<void> _show(
      BuildContext context, String title, String subtitle, String body) {
    final theme = Theme.of(context);
    return showAppDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title),
            const SizedBox(height: 4),
            Text(subtitle,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ],
        ),
        content: SingleChildScrollView(
          child: Text(body,
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.5)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
