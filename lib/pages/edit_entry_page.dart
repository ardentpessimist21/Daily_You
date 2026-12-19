// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

import 'package:daily_you/fork/syncthing/sync_status_widgets.dart';
import 'package:daily_you/fork/syncthing/syncthing_sync.dart';
import 'package:daily_you/fork/windows_input.dart';
import 'package:daily_you/fork/sync_watch.dart';
import 'dart:async';
import 'dart:io';

import 'package:daily_you/fork/editor_buttons.dart';
import 'package:daily_you/fork/links.dart';
import 'package:daily_you/fork/locations.dart';
import 'package:daily_you/fork/places.dart';
import 'package:daily_you/fork/future_entries.dart';
import 'package:daily_you/providers/entries_provider.dart';
import 'package:daily_you/fork/writing_prompts.dart';
import 'package:daily_you/fork/undo_redo_buttons.dart';
import 'package:daily_you/config_provider.dart';
import 'package:daily_you/database/attachment_storage.dart';
import 'package:daily_you/database/entry_store.dart';
import 'package:daily_you/models/attachment.dart';
import 'package:daily_you/notification_manager.dart';
import 'package:daily_you/models/tag.dart';
import 'package:daily_you/providers/entry_attachments_provider.dart';
import 'package:daily_you/models/template.dart';
import 'package:daily_you/providers/tags_provider.dart';
import 'package:daily_you/providers/templates_provider.dart';
import 'package:daily_you/widgets/app_dialog.dart';
import 'package:daily_you/utils/file_size_format.dart';
import 'package:daily_you/widgets/attachment_type_presentation.dart';
import 'package:daily_you/widgets/entry_draft_dirty_tracker.dart';
import 'package:daily_you/widgets/failure_dialog.dart';
import 'package:daily_you/widgets/file_size_row.dart';
import 'package:daily_you/widgets/tag_attachment_source.dart';
import 'package:daily_you/widgets/tag_grouped_chip_list.dart';
import 'package:daily_you/widgets/tag_picker_dialog.dart';
import 'package:daily_you/widgets/tag_chip.dart';
import 'package:daily_you/time_manager.dart';
import 'package:daily_you/fork/shared_entry_text.dart';
import 'package:intl/intl.dart' show Intl;
import 'package:provider/provider.dart';
import 'package:daily_you/pages/audio_recorder_page.dart';
import 'package:daily_you/pages/full_screen_text_editor_page.dart';
import 'package:daily_you/widgets/editor_action_bar.dart';
import 'package:daily_you/widgets/editor_action_bar/editor_keyboard_session.dart';
import 'package:daily_you/widgets/editor_action_bar/toolbar_menu_action.dart';
import 'package:daily_you/widgets/entry_attachment_editable_list.dart';
import 'package:daily_you/widgets/icons/svg_icon.dart';
import 'package:easy_debounce/easy_debounce.dart';
import 'package:material_ui/material_ui.dart';
import 'package:daily_you/l10n/generated/app_localizations.dart';
import 'package:daily_you/models/entry.dart';
import 'package:daily_you/widgets/entry_attachment_actions.dart';
import 'package:daily_you/widgets/entry_mood_picker.dart';
import 'package:daily_you/widgets/entry_text_edit.dart';
import 'package:daily_you/widgets/markdown_preview_controller.dart';

class AddEditEntryPage extends StatefulWidget {
  final Entry? entry;
  final DateTime? overrideCreateDate;
  final bool openCamera;
  final List<EntryAttachment> attachments;
  final String? sharedText;

  /// Opened from a share (3.7.0.39) or as a new entry from the calendar or
  /// a Timeline (3.7.0.41): called once the editor has closed and saved,
  /// with the entry that's left (null if discarded or deleted) and the id
  /// of an entry being deleted. Back then leaves only the editor.
  final void Function(Entry? kept, int? removedId)? onLeave;

  const AddEditEntryPage({
    super.key,
    this.entry,
    this.overrideCreateDate,
    this.openCamera = false,
    this.attachments = const <EntryAttachment>[],
    this.sharedText,
    this.onLeave,
  });

  /// A new entry's text from the default template and anything shared in.
  /// The template's place (3.7.0.50) goes in only when the entry has no
  /// place of its own, e.g. one shared from Google Maps.
  static String newEntryText(String templateText, String? sharedText,
      {String locale = 'en'}) {
    final (templateBody, templatePlaces) = EntryLocations.split(templateText);
    final merged = mergeSharedText(templateBody, sharedText, locale: locale);
    final (body, places) = EntryLocations.split(merged);
    if (places.isNotEmpty || templatePlaces.isEmpty) return merged;
    return EntryLocations.join(body, templatePlaces);
  }

  static String mergeSharedText(String baseText, String? sharedText,
      {String locale = 'en'}) {
    if (sharedText == null) return baseText;
    // A place shared from Google Maps becomes one of the entry's places
    final place = Places.placeFromShared(sharedText);
    if (place != null) return EntryLocations.add(baseText, place);
    // An entry shared from Daily You keeps its lines and places, without
    // its date line
    final (sharedBody, sharedPlaces) =
        SharedEntryText.parse(sharedText, locale: locale);
    final (body, places) = EntryLocations.split(baseText);
    final merged = body.isEmpty
        ? sharedBody
        : sharedBody.isEmpty
            ? body
            : '$body\n\n$sharedBody';
    return EntryLocations.join(merged, [...places, ...sharedPlaces]);
  }

  @override
  State<AddEditEntryPage> createState() => _AddEditEntryPageState();
}

class _AddEditEntryPageState extends State<AddEditEntryPage>
    with WidgetsBindingObserver {
  static const double _pageWidth = 800;

  late Entry _entry;
  int id = -1;

  /// A web link shared from another app, as (words, address): it goes in
  /// through the "Add link" box instead of being pasted as a bare address.
  late final (String, String)? _sharedLink =
      EntryLinks.sharedWebLink(widget.sharedText);

  String? get _sharedTextToMerge =>
      _sharedLink == null ? widget.sharedText : null;

  /// The whole entry text as saved: what's in the editor, plus the hidden
  /// location line.
  String text = "";

  /// What the editor shows: [text] without the location line.
  String _bodyText = "";
  List<Place> _places = [];
  int? mood;
  DateTime? entryDate;
  late List<EntryAttachment> _currentAttachments;
  int _pendingAttachmentCount = 0;
  bool _loadingEntry = true;
  bool _openedCamera = false;
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();
  final MarkdownPreviewController _textEditingController =
      MarkdownPreviewController();
  final UndoHistoryController _undoController = UndoHistoryController();

  // Picked once per new entry so it doesn't change while you look at it;
  // 🔀 swaps it, and picking a mood while the entry is empty switches it to
  // that mood's follow-up (3.7.0.85)
  final ValueNotifier<String?> _writingPrompt = ValueNotifier(null);
  bool _promptPicked = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_promptPicked) {
      _promptPicked = true;
      if (widget.entry == null) _writingPrompt.value = _pickPrompt();
    }
  }

  String? _pickPrompt({String? except}) => WritingPrompts.pick(
        Localizations.localeOf(context).languageCode,
        at: _promptTime(),
        mood: mood,
        entries: FutureEntries.past(
            Provider.of<EntriesProvider>(context, listen: false).entries),
        except: except,
      );

  void _shufflePrompt() =>
      _writingPrompt.value = _pickPrompt(except: _writingPrompt.value);

  // The new entry's own time when it was given one (a backdated entry at
  // 11 pm), else now; a bare date (midnight) means "now's time" (3.7.0.84)
  DateTime _promptTime() {
    final given = widget.overrideCreateDate;
    if (given == null || (given.hour == 0 && given.minute == 0)) {
      return DateTime.now();
    }
    return given;
  }

  bool _deletingEntry = false;
  bool _newEntry = false;
  bool _creatingNewEntry = false;
  late TagAttachmentSource _tagSource;
  late EntryDraftDirtyTracker _dirtyTracker;
  late final EntryDraftSession _draftSession = EntryStore.instance.beginDraft();

  Future<void> _initEntry() async {
    String dirtyTrackerBaselineText;
    if (widget.entry == null) {
      var createTime =
          (TimeManager.isToday(widget.overrideCreateDate ?? DateTime.now()))
              ? DateTime.now()
              : (widget.overrideCreateDate ?? DateTime.now());
      var templateText = "";
      final defaultTemplate = TemplatesProvider.instance.getDefaultTemplate();
      final defaultTagIds = <int>[];
      if (defaultTemplate != null) {
        templateText = defaultTemplate.text ?? "";
        defaultTagIds.addAll(TagsProvider.instance
            .getTemplateTagsForTemplate(defaultTemplate.id!)
            .map((templateTag) => templateTag.tagId));
      }
      dirtyTrackerBaselineText = templateText;
      _tagSource = TagAttachmentSource(
          supportsValues: true, initialTagIds: defaultTagIds);
      _entry = Entry(
        text: AddEditEntryPage.newEntryText(templateText, _sharedTextToMerge,
            locale: Intl.getCurrentLocale()),
        mood: null,
        timeCreate: createTime,
        timeModified: DateTime.now(),
      );
      _newEntry = true;
      _creatingNewEntry = true;
      id = -1;
    } else {
      _entry = widget.entry!;
      id = _entry.id ?? -1;
      _tagSource = TagAttachmentSource.fromEntryTags(
          TagsProvider.instance.getEntryTagsForEntry(id));
      dirtyTrackerBaselineText = _entry.text;
      if (_sharedTextToMerge != null) {
        _entry = _entry.copy(
          text: AddEditEntryPage.mergeSharedText(
              _entry.text, _sharedTextToMerge,
              locale: Intl.getCurrentLocale()),
        );
      }
    }
    _dirtyTracker = EntryDraftDirtyTracker(
      text: dirtyTrackerBaselineText,
      mood: _entry.mood,
      date: _entry.timeCreate,
      seededTagIds: _tagSource.attachedTagIds.toSet(),
    );
    _tagSource.addListener(_onTagsChanged);
    mood = _entry.mood;
    entryDate = _entry.timeCreate;
    EditorButtons.editingEntryId = _entry.id;
    text = _entry.text;
    final (body, places) = EntryLocations.split(_entry.text);
    _bodyText = body;
    _places = [...places];
    Places.addToEditor = _addPlace;
    _textEditingController.addListener(() {
      _syncText();
      _scheduleSave();
      _refreshBlank();
    });
    setState(() {
      _loadingEntry = false;
    });

    if (widget.sharedText != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _textEditingController.selection =
            TextSelection.collapsed(offset: _textEditingController.text.length);
        _askForSharedLink();
      });
    }

    if (widget.openCamera && !_openedCamera) {
      _openedCamera = true;
      _importAttachments(EntryAttachmentActions.takePhoto());
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    SyncOnResume.editorOpened();
    // Editing lock (3.7.0.86): read only while the other device writes
    if (SyncthingSync.instance.readOnly.value != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        if (!await ensureCanWrite(context) && mounted) {
          Navigator.of(context).maybePop();
        }
      });
    }
    _currentAttachments = List.empty(growable: true);
    for (var attachment in widget.attachments) {
      _currentAttachments.add(attachment.copy());
    }
    _initEntry();
  }

  @override
  void dispose() {
    if (EditorButtons.editingEntryId == _entry.id) {
      EditorButtons.editingEntryId = null;
    }
    if (Places.addToEditor == _addPlace) Places.addToEditor = null;
    WidgetsBinding.instance.removeObserver(this);
    SyncOnResume.editorClosed();
    _scrollController.dispose();
    _focusNode.dispose();
    _textEditingController.dispose();
    _undoController.dispose();
    _writingPrompt.dispose();
    EasyDebounce.cancel("save-entry");
    _tagSource.removeListener(_onTagsChanged);
    _tagSource.dispose();
    _blankTick.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.hidden) {
      _saveEntry();
    }
  }

  Future<void> _openFullScreenEditor() async {
    final result = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        allowSnapshotting: false,
        builder: (context) => FullScreenTextEditorPage(
          initialText: _textEditingController.text,
          entryDate: entryDate,
        ),
      ),
    );
    if (result != null) {
      _textEditingController.text = result;
    }
  }

  void _showDeleteEntryPopup() {
    if (_newEntry && !_hasNewEntryChanges()) {
      Navigator.of(context).pop();
      return;
    }
    showAppDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(AppLocalizations.of(context)!.deleteLogTitle),
          actions: [
            TextButton(
              child:
                  Text(MaterialLocalizations.of(context).deleteButtonTooltip),
              onPressed: () async {
                _deletingEntry = true;
                EasyDebounce.cancel("save-entry");
                final navigator = Navigator.of(context);
                if (_newEntry) {
                  await _saveEntry();
                }
                final entryToDelete = _entry;
                // Pop dialog
                navigator.pop();
                // Pop edit page
                navigator.pop();
                if (!_creatingNewEntry &&
                    widget.onLeave == null &&
                    navigator.canPop()) {
                  // Pop view page
                  navigator.pop();
                }
                await EntryStore.instance.delete(entryToDelete);
                await _deleteUnsavedFiles(_currentAttachments);
              },
            ),
            TextButton(
              child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
              onPressed: () async {
                Navigator.pop(context);
              },
            )
          ],
          content: Text(AppLocalizations.of(context)!.deleteLogDescription),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return _loadingEntry
        ? Scaffold()
        : PopScope(
            onPopInvokedWithResult: (didPop, result) async {
              if (!didPop) return;
              if (!_deletingEntry) {
                await _saveEntry();
              }
              final onLeave = widget.onLeave;
              if (onLeave != null) {
                final kept = _deletingEntry || _newEntry ? null : _entry;
                onLeave(kept, _deletingEntry ? _entry.id : null);
              }
            },
            // Windows: Ctrl+B/I/K/Q/T/M, Ctrl+Shift+H, Ctrl+S and Esc
            child: WinEditorKeys(
              controller: _textEditingController,
              entryDate: () => entryDate ?? DateTime.now(),
              onClose: () => Navigator.of(context).maybePop(),
              onTags: () => showAppDialog(
                context: context,
                builder: (_) => TagPickerDialog(
                    mode: TagPickerMode.attach, source: _tagSource),
              ),
              onLocations: () =>
                  Places.showPlaceSheet(context, _textEditingController),
              child: Scaffold(
                // The action bar overlay handles the keyboard (Update L2)
                resizeToAvoidBottomInset: false,
                appBar: AppBar(
                    // Like Daily You 3.9.0: delete where the back arrow was,
                    // then undo, redo and ✓
                    leading: _deleteButton(),
                    actions: [
                      UndoRedoButtons(controller: _undoController),
                      _closeButton(),
                    ]),
                body: EditorActionBarOverlay(
                  body: LayoutBuilder(
                    builder: (context, constraints) {
                      final sidePadding =
                          ((constraints.maxWidth - _pageWidth) / 2)
                              .clamp(0.0, double.infinity);
                      final capPadding =
                          EdgeInsets.symmetric(horizontal: sidePadding);
                      return CustomScrollView(
                        slivers: [
                          SliverPadding(
                            padding: capPadding,
                            sliver: SliverToBoxAdapter(
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    if (_currentAttachments.isNotEmpty ||
                                        _pendingAttachmentCount > 0)
                                      EntryAttachmentEditableList(
                                          attachments: _currentAttachments,
                                          pendingCount: _pendingAttachmentCount,
                                          onAttachmentsChanged:
                                              (attachments) async {
                                            final removed =
                                                _unsavedRemovedBy(attachments);
                                            _currentAttachments = attachments;
                                            await _saveEntry();
                                            await _deleteUnsavedFiles(removed);
                                          }),
                                    StatefulBuilder(
                                      builder: (context, setLocalState) =>
                                          _buildMetadataCard(
                                              context, theme, setLocalState),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          SliverPadding(
                            padding: capPadding,
                            sliver: _buildTextEditorSliver(context),
                          ),
                        ],
                      );
                    },
                  ),
                  actionBar: EditorActionBar(
                    controller: _textEditingController,
                    undoController: _undoController,
                    focusNode: _focusNode,
                    onTemplateInserted: _applyInsertedTemplateTags,
                    mainActions: _buildMainActions(context),
                    entryDate: () => entryDate ?? DateTime.now(),
                  ),
                ),
              ),
            ),
          );
  }

  // The card showing entry date/time, mood, and tags.
  // setLocalState is the StatefulBuilder's setter, so a mood change only
  // rebuilds this card instead of the whole scroll view.
  Widget _buildMetadataCard(
    BuildContext context,
    ThemeData theme,
    StateSetter setLocalState,
  ) {
    return Card.filled(
      color: theme.colorScheme.surfaceContainer,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: _buildDateTimeButtons(context, theme),
          ),
          if (_places.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
              child: LocationRows(places: _places, onTap: _renamePlace),
            ),
          Padding(
            padding: const EdgeInsets.only(top: 4.0, bottom: 4.0),
            child: EntryMoodPicker(
                moodValue: mood,
                onChangedMood: (mood) {
                  setLocalState(() => this.mood = mood);
                  if (_writingPrompt.value != null &&
                      _textEditingController.text.isEmpty) {
                    _writingPrompt.value = _pickPrompt();
                  }
                  _scheduleSave();
                }),
          ),
          _buildTagChips(),
        ],
      ),
    );
  }

  Widget _buildTagChips() {
    const padding = EdgeInsets.only(left: 8, right: 8, bottom: 8);
    return ListenableBuilder(
      listenable: _tagSource,
      builder: (context, _) {
        final attachedIds = _tagSource.attachedTagIds;
        if (attachedIds.isEmpty) return const SizedBox.shrink();
        final tagsProvider = Provider.of<TagsProvider>(context);
        final attachedSet = attachedIds.toSet();
        final tagPool = tagsProvider.tags
            .where((tag) => attachedSet.contains(tag.id))
            .toList();
        final sections = tagsProvider.buildSections('', tagPool: tagPool);
        return Padding(
          padding: padding,
          child: TagGroupedChipList(
            sections: sections,
            chipBuilder: (tag) => TagChip(
              tag: tag,
              value: _tagSource.valueFor(tag.id!),
              onTap: tag.tagType == TagType.tracker
                  ? () => _tagSource.editValue(context, tag)
                  : null,
              onRemove: () => _tagSource.detach(tag.id!),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDateTimeButtons(BuildContext context, ThemeData theme) {
    return IntrinsicHeight(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2.0),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextButton(
              onPressed: () async {
                _chooseDate();
              },
              style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.all(6)),
              child: Text(
                TimeManager.formatDateWithWeekday(entryDate!, context),
                style: TextStyle(
                    color: theme.colorScheme.primary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold),
              ),
            ),
            VerticalDivider(
              width: 6,
              indent: 8,
              endIndent: 8,
              thickness: 2,
              radius: BorderRadius.circular(4),
            ),
            TextButton(
              onPressed: () async {
                _chooseTime();
              },
              style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.all(6)),
              child: Text(
                TimeManager.localizedTimeFormat(
                        context, TimeManager.currentLocale(context))
                    .format(entryDate!),
                style: TextStyle(
                  color: theme.colorScheme.primary,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<ToolbarAction> _buildMainActions(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return [
      ToolbarAction(
        icon: const Icon(Icons.local_offer_rounded),
        onPressed: () => showAppDialog(
          context: context,
          builder: (_) =>
              TagPickerDialog(mode: TagPickerMode.attach, source: _tagSource),
        ),
      ),
      ToolbarAction(
        icon: const SvgIcon('assets/icons/attach_file.svg'),
        menu: [
          ToolbarMenuAction(
            icon: Icons.mic_rounded,
            label: l10n.actionAddAudio,
            onSelected: () =>
                _importAttachments(EntryAttachmentActions.pickAudioFile()),
          ),
          ToolbarMenuAction(
            icon: Icons.videocam_rounded,
            label: l10n.actionAddVideo,
            onSelected: () => _importAttachments(
                EntryAttachmentActions.pickVideosFromGallery()),
          ),
          ToolbarMenuAction(
            icon: Icons.photo_rounded,
            label: l10n.actionAddImage,
            onSelected: () =>
                _importAttachments(EntryAttachmentActions.pickFromGallery()),
          ),
        ],
      ),
      ToolbarAction(
        icon: const Icon(Icons.photo_camera_rounded),
        menu: [
          ToolbarMenuAction(
            icon: Icons.mic_rounded,
            label: l10n.actionRecordAudio,
            onSelected: _recordAudio,
          ),
          if (Platform.isAndroid) ...[
            ToolbarMenuAction(
              icon: Icons.videocam_rounded,
              label: l10n.actionTakeVideo,
              onSelected: () =>
                  _importAttachments(EntryAttachmentActions.takeVideo()),
            ),
            ToolbarMenuAction(
              icon: Icons.photo_camera_rounded,
              label: l10n.actionTakePhoto,
              onSelected: () =>
                  _importAttachments(EntryAttachmentActions.takePhoto()),
            ),
          ],
        ],
      ),
      // 📍 sits with the entry's other extras: in the + menu while typing,
      // and on the bottom bar with the keyboard down
      ToolbarAction(
        icon: const Icon(Icons.place_rounded),
        onPressed: () => Places.showPlaceSheet(context, _textEditingController),
        mayLeaveApp: true,
      ),
    ];
  }

  Widget _buildTextEditorSliver(BuildContext context) {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Builder(
        builder: (context) => GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () {
            EditorKeyboardSessionScope.maybeOf(context)?.resume();
            _focusNode.requestFocus();
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: ValueListenableBuilder<String?>(
                    valueListenable: _writingPrompt,
                    builder: (context, prompt, _) => EntryTextEditor(
                      text: _bodyText,
                      focusNode: _focusNode,
                      textEditingController: _textEditingController,
                      undoHistoryController: _undoController,
                      onExpand: _openFullScreenEditor,
                      hintText: prompt,
                      onShuffle: prompt == null ? null : _shufflePrompt,
                    ),
                  ),
                ),
                SizedBox(height: 16 + EditorActionBar.reservedHeight(context)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // A new entry with nothing in it at all shows ✕ (close, discard, no
  // confirm); anything added turns it into 🗑 (3.7.0.82)
  bool get _isBlank =>
      _creatingNewEntry &&
      _textEditingController.text.trim().isEmpty &&
      mood == null &&
      _tagSource.attachedTagIds.isEmpty &&
      _currentAttachments.isEmpty &&
      _pendingAttachmentCount == 0 &&
      _places.isEmpty;

  // Follows _isBlank; set after the frame when text changes mid-build (the
  // editor fills itself in while it's built)
  final ValueNotifier<int> _blankTick = ValueNotifier(0);
  bool _blankQueued = false;

  void _refreshBlank() {
    if (_blankQueued) return;
    _blankQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _blankQueued = false;
      if (mounted) _blankTick.value++;
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  Widget _deleteButton() => ListenableBuilder(
        listenable: Listenable.merge([_blankTick, _tagSource]),
        builder: (context, _) => _isBlank
            ? IconButton(
                icon: const Icon(Icons.close_rounded),
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                onPressed: _discardBlank,
              )
            : IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () => _showDeleteEntryPopup(),
              ),
      );

  Future<void> _discardBlank() async {
    if (_deletingEntry) return;
    _deletingEntry = true;
    EasyDebounce.cancel("save-entry");
    final navigator = Navigator.of(context);
    final saved = !_newEntry;
    final entryToDelete = _entry;
    navigator.pop();
    // Typed and then cleared: an empty copy may already be saved
    if (saved) await EntryStore.instance.delete(entryToDelete);
  }

  Widget _closeButton() => IconButton(
        icon: const Icon(Icons.check_rounded),
        tooltip: MaterialLocalizations.of(context).okButtonLabel,
        onPressed: _saveAndClose,
      );

  // From Daily You 3.10.0: save first, then close, so the save doesn't run
  // during the closing animation
  bool _closing = false;

  Future<void> _saveAndClose() async {
    if (_closing) return;
    _closing = true;
    try {
      EasyDebounce.cancel("save-entry");
      await _saveEntry();
    } finally {
      if (mounted) Navigator.of(context).pop();
    }
  }

  Future<void> _chooseDate() async {
    DateTime? pickedDate = await TimeManager.pickDate(
      context,
      initialDate: entryDate!,
      firstDate: DateTime(1950), // Update P: entries before 2000
      lastDate: FutureEntries.lastPickableDate(),
    );
    if (pickedDate == null) return;

    entryDate = entryDate!.copyWith(
      year: pickedDate.year,
      month: pickedDate.month,
      day: pickedDate.day,
    );
    await _saveEntry();
  }

  Future<void> _chooseTime() async {
    final pickedTime = await showTimePicker(
        context: context, initialTime: TimeOfDay.fromDateTime(entryDate!));
    if (pickedTime == null) return;

    entryDate = entryDate!.copyWith(
      hour: pickedTime.hour,
      minute: pickedTime.minute,
    );
    await _saveEntry();
  }

  /// Rebuilds [text] from the editor and the places. Unchanged parts keep
  /// the saved text exactly, so opening an entry never counts as an edit.
  void _syncText() {
    final body = _textEditingController.text;
    // Runs on every keystroke and cursor move, so skip the work when
    // nothing it uses has changed.
    if (identical(body, _syncedBody) &&
        identical(_places, _syncedPlaces) &&
        identical(_entry.text, _syncedEntryText)) {
      return;
    }
    if (!identical(_entry.text, _savedSplitFor)) {
      _savedSplitFor = _entry.text;
      _savedSplit = EntryLocations.split(_entry.text);
    }
    final (savedBody, savedPlaces) = _savedSplit;
    text = body == savedBody && _samePlaces(_places, savedPlaces)
        ? _entry.text
        : EntryLocations.join(body, _places);
    _syncedBody = body;
    _syncedPlaces = _places;
    _syncedEntryText = _entry.text;
  }

  String? _syncedBody;
  List<Place>? _syncedPlaces;
  String? _syncedEntryText;
  String? _savedSplitFor;
  (String, List<Place>) _savedSplit = ('', const []);

  void _addPlace(Place place) {
    if (!mounted) return;
    setState(() => _places = [..._places, place]);
    _syncText();
    _scheduleSave();
    // A Maps link that came without its name: ask for one.
    if (place.name == Places.unnamed) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _renamePlace(_places.length - 1));
    }
  }

  /// Tapping a place in the editor (3.7.0.43): Name, Map link and
  /// Description for this entry only. Saved places aren't touched.
  Future<void> _renamePlace(int index) async {
    if (!mounted || index < 0 || index >= _places.length) return;
    final place = _places[index];
    final l10n = AppLocalizations.of(context)!;
    final result = await showPlaceDialog(
      context,
      title: l10n.placeInEntry,
      initial: place,
      footnote: l10n.placeInEntryHint,
      removeLabel: l10n.placeRemove,
    );
    if (result == null || !mounted || index >= _places.length) return;
    if (!identical(_places[index], place)) return;
    if (result.removed) {
      _removePlace(index);
      return;
    }
    final edited = result.place!;
    if (edited.sameAs(place)) return;
    setState(() => _places = [..._places]..[index] = edited);
    _syncText();
    _scheduleSave();
  }

  /// Places compared with their descriptions, so a description-only edit
  /// still saves.
  static bool _samePlaces(List<Place> a, List<Place> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!a[i].sameAs(b[i])) return false;
    }
    return true;
  }

  void _removePlace(int index) {
    setState(() => _places = [..._places]..removeAt(index));
    _syncText();
    _scheduleSave();
  }

  /// Opens "Add link" with the shared link filled in. Cancelling still keeps
  /// the link, pasted as it came.
  Future<void> _askForSharedLink() async {
    final link = _sharedLink;
    if (link == null || !mounted) return;
    final body = _textEditingController.text;
    final prefix = body.trim().isEmpty || body.endsWith('\n\n')
        ? ''
        : (body.endsWith('\n') ? '\n' : '\n\n');
    await EntryLinks.showAddLinkDialog(
      context,
      _textEditingController,
      currentEntryId: _entry.id,
      initialAddress: link.$2,
      initialText: link.$1,
      fallback: widget.sharedText!.trim(),
      prefix: prefix,
    );
  }

  void _scheduleSave() {
    EasyDebounce.debounce("save-entry", const Duration(seconds: 5), _saveEntry);
  }

  Future<void> _saveEntry() async {
    if (_newEntry && !_hasNewEntryChanges()) return;

    if ((_newEntry || _hasEntryFieldChanges()) &&
        Platform.isAndroid &&
        TimeManager.isSameDay(DateTime.now(), entryDate!)) {
      await NotificationManager.instance.dismissReminderNotification();
    }

    final saved = await _draftSession.save(_buildDraft);
    _adoptSavedEntry(saved);
    _adoptSavedAttachments(saved);
    if (mounted) {
      setState(() {});
    }
  }

  EntryDraft _buildDraft(Entry? saved) {
    if (saved != null) _adoptSavedEntry(saved);
    final entry = _hasEntryFieldChanges()
        ? _entry.copy(
            text: text,
            mood: mood,
            timeCreate: entryDate,
            // "Last modified" (and Recently edited) follow text edits only;
            // changing just the mood or date keeps it
            timeModified: text != _entry.text ? DateTime.now() : null,
          )
        : _entry;
    return EntryDraft(
      entry: entry,
      tags: _tagSource.toEntryTags(id),
      attachments: [
        for (final attachment in _currentAttachments) attachment.copy()
      ],
    );
  }

  void _adoptSavedEntry(Entry saved) {
    _entry = saved;
    id = saved.id!;
    _newEntry = false;
    _dirtyTracker.markSaved(
      text: saved.text,
      mood: saved.mood,
      date: saved.timeCreate,
    );
  }

  void _adoptSavedAttachments(Entry saved) {
    final persistedIds = {
      for (final attachment
          in EntryAttachmentsProvider.instance.getForEntry(saved))
        attachment.filePath: attachment.id
    };
    _currentAttachments = [
      for (final attachment in _currentAttachments)
        attachment.copy(
            id: persistedIds[attachment.filePath], entryId: saved.id)
    ];
  }

  bool _hasEntryFieldChanges() {
    return _dirtyTracker.hasFieldChanges(
        text: text, mood: mood, date: entryDate!);
  }

  void _onTagsChanged() {
    _scheduleSave();
  }

  bool _hasNewEntryChanges() {
    return _dirtyTracker.hasUnsavedChanges(
      text: text,
      mood: mood,
      date: entryDate!,
      tagSource: _tagSource,
      hasAttachments: _currentAttachments.isNotEmpty,
    );
  }

  void _applyInsertedTemplateTags(Template template) {
    // The template's place (3.7.0.50), unless the entry already has one
    final templatePlaces = EntryLocations.placesOf(template.text ?? "");
    if (_places.isEmpty && templatePlaces.isNotEmpty) {
      setState(() => _places = [...templatePlaces]);
      _syncText();
      _scheduleSave();
    }
    if (template.id == null) return;
    final templateTagIds = TagsProvider.instance
        .getTemplateTagsForTemplate(template.id!)
        .map((templateTag) => templateTag.tagId);
    for (final tagId in templateTagIds) {
      _tagSource.addTagId(tagId);
    }
  }

  List<EntryAttachment> _unsavedRemovedBy(List<EntryAttachment> remaining) => [
        for (final attachment in _currentAttachments)
          if (attachment.id == null &&
              !remaining.any((kept) =>
                  kept.type == attachment.type &&
                  kept.filePath == attachment.filePath))
            attachment
      ];

  Future<void> _deleteUnsavedFiles(List<EntryAttachment> attachments) async {
    for (final attachment in attachments) {
      if (attachment.id != null) continue;
      final inUse = EntryAttachmentsProvider.instance.attachments.any((saved) =>
          saved.type == attachment.type &&
          saved.filePath == attachment.filePath);
      if (inUse) continue;
      await AttachmentStorage.instance
          .delete(attachment.filePath, attachment.type);
    }
  }

  Future<void> _addAttachments(List<NewAttachment> newAttachments) async {
    _currentAttachments = EntryAttachment.appendRanked(
        _currentAttachments, newAttachments,
        entryId: id);
    await _saveEntry();
  }

  Future<void> _importAttachments(
      Future<List<PendingAttachment>> picking) async {
    final List<PendingAttachment> pending;
    try {
      pending = await picking;
    } catch (error) {
      await _showAttachmentFailure(error);
      return;
    }
    if (pending.isEmpty) return;
    if (!mounted) {
      await EntryAttachmentActions.discardAll(pending);
      return;
    }

    setState(() => _pendingAttachmentCount += pending.length);
    final large = pending.where((attachment) => attachment.isLarge).firstOrNull;
    if (large != null) {
      unawaited(_warnAboutSize(large.type, large.name, large.sizeBytes!));
    }

    Object? failure;
    var stored = const <NewAttachment>[];
    try {
      stored = await EntryAttachmentActions.storeAll(pending,
          isCancelled: () => !mounted);
    } catch (error) {
      failure = error;
    } finally {
      _pendingAttachmentCount -= pending.length;
      if (stored.isEmpty && mounted) setState(() {});
    }
    if (stored.isNotEmpty) await _addAttachments(stored);
    if (failure != null || (mounted && stored.length < pending.length)) {
      await _showAttachmentFailure(failure);
    }
  }

  Future<void> _showAttachmentFailure(Object? error) async {
    if (!mounted) return;
    await showFailureDialog(context,
        description:
            AppLocalizations.of(context)!.attachmentAddErrorDescription,
        error: error);
  }

  Future<void> _recordAudio() async {
    final attachment = await Navigator.of(context).push<NewAttachment>(
      MaterialPageRoute(
        allowSnapshotting: false,
        fullscreenDialog: true,
        builder: (context) => const AudioRecorderPage(),
      ),
    );
    if (attachment == null) return;
    await _addAttachments([attachment]);
    final sizeBytes = await AttachmentStorage.instance
        .sizeBytes(attachment.filePath, attachment.type);
    if (sizeBytes != null && attachment.type.isLarge(sizeBytes)) {
      await _warnAboutSize(attachment.type, attachment.filePath, sizeBytes);
    }
  }

  Future<void> _warnAboutSize(
      AttachmentType type, String name, int sizeBytes) async {
    if (ConfigProvider.instance.get(Settings.suppressLargeAttachmentWarning) ||
        !mounted) {
      return;
    }

    var suppress = false;
    await showAppDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setLocalState) => AlertDialog(
          title: Text(
              AppLocalizations.of(dialogContext)!.largeAttachmentWarningTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppLocalizations.of(dialogContext)!
                  .largeAttachmentWarningDescription),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: FileSizeRow(
                  icon: type.icon,
                  label: name,
                  sizeText: formatFileSize(sizeBytes,
                      AppLocalizations.of(dialogContext)!.localeName),
                ),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: suppress,
                onChanged: (value) =>
                    setLocalState(() => suppress = value ?? false),
                title: Text(AppLocalizations.of(dialogContext)!.dontShowAgain),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () async {
                if (suppress) {
                  await ConfigProvider.instance
                      .set(Settings.suppressLargeAttachmentWarning, true);
                }
                if (dialogContext.mounted) Navigator.pop(dialogContext);
              },
              child:
                  Text(MaterialLocalizations.of(dialogContext).okButtonLabel),
            ),
          ],
        ),
      ),
    );
  }
}
