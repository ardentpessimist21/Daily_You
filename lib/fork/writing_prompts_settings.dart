// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

import 'package:daily_you/config_provider.dart';
import 'package:daily_you/fork/writing_prompts.dart';
import 'package:daily_you/widgets/settings_group.dart';
import 'package:daily_you/widgets/settings_toggle.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Settings › Writing prompts (3.7.0.85): the main switch and the prompt
/// packs.
class WritingPromptsSettingsPage extends StatelessWidget {
  const WritingPromptsSettingsPage({super.key});

  static const Map<String, IconData> _icons = {
    'promptPackTime': Icons.schedule_rounded,
    'promptPackGratitude': Icons.favorite_border_rounded,
    'promptPackWork': Icons.work_outline_rounded,
    'promptPackHealth': Icons.health_and_safety_outlined,
    'promptPackReflection': Icons.lightbulb_outline_rounded,
    'promptPackQuotes': Icons.format_quote_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final config = Provider.of<ConfigProvider>(context);
    final theme = Theme.of(context);
    final on = config.get(Settings.writingPrompts);

    return Scaffold(
      appBar: AppBar(title: const Text('Writing prompts'), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.only(top: 8, bottom: 16),
        children: [
          SettingsGroup(children: [
            SettingsToggle(
              title: 'Show prompts',
              hint: 'A question in empty new entries',
              leading: Icons.chat_bubble_outline_rounded,
              setting: Settings.writingPrompts,
              onChanged: (value) => config.set(Settings.writingPrompts, value),
            ),
          ]),
          IgnorePointer(
            ignoring: !on,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 150),
              opacity: on ? 1 : 0.38,
              child: SettingsGroup(title: 'Prompt packs', children: [
                for (final pack in WritingPrompts.packs)
                  SettingsToggle(
                    title: pack.name,
                    hint: pack.hint,
                    leading: _icons[pack.setting.key],
                    setting: pack.setting,
                    onChanged: (value) => config.set(pack.setting, value),
                  ),
              ]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(32, 4, 32, 0),
            child: Text(
              'Special days, back after a break, the monthly review and mood '
              'follow-ups come first, whichever packs are on. The last 10 '
              'prompts you saw are skipped, and 🔀 swaps in another.',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}
