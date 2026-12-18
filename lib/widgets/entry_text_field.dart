// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

import 'dart:ui';

import 'package:daily_you/fork/editor_buttons.dart';
import 'package:daily_you/fork/selection_menu.dart';
import 'package:daily_you/fork/links.dart';
import 'package:daily_you/l10n/generated/app_localizations.dart';
import 'package:daily_you/utils/markdown_preview_styles.dart';
import 'package:daily_you/widgets/editor_action_bar/editor_keyboard_session.dart';
import 'package:daily_you/widgets/markdown_preview_controller.dart';
import 'package:daily_you/widgets/markdown_preview_decorations.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class EntryTextField extends StatefulWidget {
  final MarkdownPreviewController controller;
  final FocusNode focusNode;
  final UndoHistoryController undoController;
  final ScrollController? scrollController;
  final EdgeInsets scrollPadding;
  final EdgeInsets contentPadding;
  final TextAlignVertical? textAlignVertical;

  /// Replaces the usual "Write something…" placeholder, e.g. with a prompt
  final String? hintText;

  /// Room kept clear after the prompt, for the 🔀 button (3.7.0.85)
  final double hintEndPadding;

  const EntryTextField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.undoController,
    this.scrollController,
    this.scrollPadding = const EdgeInsets.all(20.0),
    this.contentPadding =
        const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
    this.textAlignVertical,
    this.hintText,
    this.hintEndPadding = 0,
  });

  @override
  State<EntryTextField> createState() => _EntryTextFieldState();
}

class _EntryTextFieldState extends State<EntryTextField> {
  ScrollController? _ownedScrollController;

  ScrollController get _scrollController =>
      widget.scrollController ??
      (_ownedScrollController ??= ScrollController());

  @override
  void dispose() {
    _ownedScrollController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final styles = MarkdownPreviewStyles.fromTheme(context);
    final session = EditorKeyboardSessionScope.maybeOf(context);
    final baseStyle = theme.textTheme.bodyLarge!.copyWith(
      fontSize: 16,
      color: theme.colorScheme.onSurface,
    );
    final strutStyle = StrutStyle.fromTextStyle(baseStyle);

    final field = TextField(
      onTap: session?.resume,
      controller: widget.controller,
      undoController: widget.undoController,
      focusNode: widget.focusNode,
      scrollController: _scrollController,
      maxLines: null,
      expands: true,
      inputFormatters: [
        // Enter on an empty entry puts the writing prompt in as a heading
        // (3.7.0.82)
        if (widget.hintText != null) _PromptOnEnterFormatter(widget.hintText!),
        LinkPasteFormatter(),
      ],
      selectionWidthStyle: BoxWidthStyle.tight,
      selectionHeightStyle: MarkdownPreviewDecorations.heightStyle,
      scrollPadding: widget.scrollPadding,
      strutStyle: strutStyle,
      spellCheckConfiguration: SpellCheckConfiguration(
          spellCheckService: widget.controller.spellCheckService),
      contextMenuBuilder: (context, editor) {
        final suggestions = widget.controller.spellCheckMenuItems(editor);
        if (suggestions.isEmpty) {
          // Formatting options (Settings > Appearance > Editor buttons) come
          // first when text is selected, then the usual Copy / Paste items
          final formatting = editor.textEditingValue.selection.isCollapsed
              ? const <ContextMenuButtonItem>[]
              : EditorButtons.popupMenuItems(
                  context, widget.controller, editor.hideToolbar);
          // Anchored inside the visible area, so after Select all on a long
          // entry the whole popup, ⋮ included, can still be reached
          return AdaptiveTextSelectionToolbar.buttonItems(
            anchors: SelectionMenu.of(context, editor.contextMenuAnchors),
            buttonItems: [...formatting, ...editor.contextMenuButtonItems],
          );
        }
        return SpellCheckSuggestionsToolbar(
          anchor: SpellCheckSuggestionsToolbar.getToolbarAnchor(
              SelectionMenu.of(context, editor.contextMenuAnchors)),
          buttonItems: suggestions,
        );
      },
      textCapitalization: TextCapitalization.sentences,
      textAlignVertical: widget.textAlignVertical,
      style: baseStyle,
      decoration: InputDecoration(
        border: InputBorder.none,
        contentPadding: widget.contentPadding,
        hintText: widget.hintText == null
            ? AppLocalizations.of(context)!.writeSomethingHint
            : null,
        // The prompt with a small ↵ after it: Enter uses it (3.7.0.82)
        hint: widget.hintText == null
            ? null
            : Padding(
                padding: EdgeInsets.only(right: widget.hintEndPadding),
                child: Text.rich(
                  TextSpan(children: [
                    TextSpan(text: widget.hintText),
                    // A real ↵ icon at the prompt's text size (3.7.0.83)
                    WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: Icon(
                          Icons.keyboard_return_rounded,
                          size: baseStyle.fontSize ?? 18,
                          color: theme.colorScheme.outline,
                        ),
                      ),
                    ),
                  ]),
                  style: baseStyle.copyWith(
                    fontStyle: FontStyle.italic,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
        // A writing prompt reads as a gentle suggestion, not written text
        hintStyle: widget.hintText == null
            ? null
            : baseStyle.copyWith(
                fontStyle: FontStyle.italic,
                color: theme.colorScheme.onSurfaceVariant,
              ),
      ),
    );

    return MarkdownPreviewDecorations(
      controller: widget.controller,
      scrollController: _scrollController,
      barColor: styles.quote,
      panelColor: styles.codeBackground,
      child: field,
    );
  }
}

/// While the entry is empty, Enter turns the writing prompt into a heading
/// (like the toolbar's heading button) and moves to the next line.
class _PromptOnEnterFormatter extends TextInputFormatter {
  _PromptOnEnterFormatter(this.prompt);

  final String prompt;

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    if (oldValue.text.isEmpty && newValue.text == '\n') {
      final text = '# $prompt\n';
      return TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    }
    return newValue;
  }
}
