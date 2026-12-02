// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

// Customize My tags (3.7.0.76, from upstream 3.11.1): ✕ to remove,
// + Tag to add, drag to reorder, ✓ to save.

import 'package:daily_you/fork/stats/my_tags.dart';
import 'package:daily_you/l10n/generated/app_localizations.dart';
import 'package:daily_you/models/tag.dart';
import 'package:daily_you/providers/tags_provider.dart';
import 'package:daily_you/utils/tag_visuals.dart';
import 'package:daily_you/widgets/app_dialog.dart';
import 'package:daily_you/widgets/tag_icon_glyph.dart';
import 'package:daily_you/widgets/tag_picker_dialog.dart';
import 'package:material_ui/material_ui.dart';

class CustomizeTagsPage extends StatefulWidget {
  const CustomizeTagsPage({super.key, required this.startWith});

  /// The list to start from: My tags, or Most used the first time.
  final List<int> startWith;

  @override
  State<CustomizeTagsPage> createState() => _CustomizeTagsPageState();
}

class _CustomizeTagsPageState extends State<CustomizeTagsPage> {
  late final List<int> _ids = [
    for (final id in widget.startWith)
      if (_tags.containsKey(id)) id
  ];

  Map<int, Tag> get _tags => {
        for (final tag in TagsProvider.instance.tags)
          if (tag.id != null) tag.id!: tag
      };

  Future<void> _add() async {
    final tag = await showAppDialog<Tag>(
      context: context,
      builder: (_) => const TagPickerDialog(mode: TagPickerMode.selectSingle),
    );
    if (tag?.id == null || _ids.contains(tag!.id)) return;
    setState(() => _ids.add(tag.id!));
  }

  Future<void> _done() async {
    await MyTags.save(_ids);
    await MyTags.setMode('mine');
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tags = _tags;
    final shown = [for (final id in _ids) tags[id]!];
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.statsCustomizeMyTags),
        actions: [
          IconButton(
            key: const ValueKey('my-tags-done'),
            icon: const Icon(Icons.check_rounded),
            onPressed: _done,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: shown.isEmpty
                ? Center(
                    child: Text(l10n.statsMyTagsEmpty,
                        style: TextStyle(
                            color: theme.colorScheme.onSurfaceVariant)))
                : ReorderableListView(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    onReorderItem: (from, to) =>
                        setState(() => _ids.insert(to, _ids.removeAt(from))),
                    children: [
                      for (final tag in shown)
                        ListTile(
                          key: ValueKey('my-tag-${tag.id}'),
                          leading: TagIconGlyph(
                            icon: tag.icon,
                            iconType: tag.iconType,
                            fallbackIcon: tag.typeIcon,
                            color: tag.resolvedColor(context),
                            size: 22,
                          ),
                          title: Text(tag.name),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.close_rounded),
                                onPressed: () =>
                                    setState(() => _ids.remove(tag.id)),
                              ),
                              const Icon(Icons.drag_handle_rounded),
                            ],
                          ),
                        ),
                    ],
                  ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: OutlinedButton.icon(
                key: const ValueKey('my-tags-add'),
                icon: const Icon(Icons.add_rounded),
                label: Text(l10n.statsAddTileTag),
                onPressed: _add,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
