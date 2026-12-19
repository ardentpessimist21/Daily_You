// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

import 'package:daily_you/fork/windows_input.dart';
import 'package:daily_you/config_provider.dart';
import 'package:daily_you/fork/favourites.dart';
import 'package:daily_you/fork/place_filter.dart';
import 'package:daily_you/models/entry.dart';
import 'package:daily_you/fork/gallery_filters.dart';
import 'package:daily_you/fork/quick_filters.dart';
import 'package:daily_you/fork/tag_picker_layout.dart';
import 'package:daily_you/fork/tag_pins.dart';
import 'package:daily_you/models/tag.dart';
import 'package:daily_you/models/tag_category.dart';
import 'package:daily_you/pages/settings/tags_settings.dart';
import 'package:daily_you/providers/entries_provider.dart';
import 'package:daily_you/providers/tags_provider.dart';
import 'package:daily_you/widgets/app_dialog.dart';
import 'package:daily_you/widgets/edit_tag.dart';
import 'package:daily_you/widgets/tag_attachment_source.dart';
import 'package:daily_you/utils/tag_category_visuals.dart';
import 'package:daily_you/widgets/tag_chip.dart';
import 'package:daily_you/widgets/tag_grouped_chip_list.dart';
import 'package:daily_you/widgets/tag_icon_glyph.dart';
import 'package:daily_you/utils/tag_name_sanitizer.dart';
import 'package:material_ui/material_ui.dart';
import 'package:daily_you/l10n/generated/app_localizations.dart';
import 'package:provider/provider.dart';

enum TagPickerMode { attach, selectSingle, filter }

enum TagFilterMode { all, any }

class TagPickerDialog extends StatefulWidget {
  final TagPickerMode mode;

  // attach
  final TagAttachmentSource? source;

  // filter
  final List<int> initialSelectedTagIds;
  final TagFilterMode initialFilterMode;
  final bool initialNoTagsOnly;
  final void Function(List<int>, TagFilterMode, bool)? onFilterChanged;

  /// Gallery filter only: Quick filters that are on (Favourite and pinned
  /// tag ids) and whether Last Edited is on.
  final Set<int> initialQuickTagIds;
  final bool initialLastEdited;
  final void Function(Set<int> tagIds, bool lastEdited)? onQuickFiltersChanged;

  /// Gallery filter only: the 📍 Places pick (a place name), and the
  /// entries to list places from (3.7.0.40).
  final String? initialPlace;
  final void Function(String? place)? onPlaceChanged;
  final List<Entry> placeEntries;

  /// Gallery filter only: media Quick filters that are on (3.7.0.59).
  final Set<MediaFilter> initialMedia;
  final void Function(Set<MediaFilter>)? onMediaChanged;

  /// Gallery filter only (3.7.0.64): how many logs the Gallery shows now,
  /// for the "Show 14 Logs" button.
  final int Function()? resultCount;

  final TagType? tagTypeFilter;

  /// Optional line under the title, e.g. multi-select's "On some: …"
  final String? note;

  const TagPickerDialog({
    super.key,
    required this.mode,
    this.source,
    this.initialSelectedTagIds = const [],
    this.initialFilterMode = TagFilterMode.any,
    this.initialNoTagsOnly = false,
    this.onFilterChanged,
    this.initialQuickTagIds = const {},
    this.initialLastEdited = false,
    this.onQuickFiltersChanged,
    this.initialPlace,
    this.onPlaceChanged,
    this.placeEntries = const [],
    this.initialMedia = const {},
    this.onMediaChanged,
    this.resultCount,
    this.tagTypeFilter,
    this.note,
  });

  @override
  State<TagPickerDialog> createState() => _TagPickerDialogState();
}

class _TagPickerDialogState extends State<TagPickerDialog> {
  final TagNameEditingController _searchController = TagNameEditingController();
  String _searchText = '';

  /// Add Tags: while the search box has the keyboard, the added tags fold
  /// into one line so the matches sit right under it (3.7.0.44).
  final FocusNode _searchFocus = FocusNode();
  bool _typing = false;

  // Usage is measured once when the popup opens, so tags don't jump around
  // while you're picking
  late final Map<int, TagUsage> _usage;

  /// Groups opened by hand; every group starts closed. -1 = Uncategorized.
  final Set<int> _openGroups = {};

  // filter mode state
  late List<int> _selectedTagIds;
  late TagFilterMode _filterMode;
  late bool _noTagsOnly;

  /// Gallery filter's Trackers button and Add Tags' # button: shows every
  /// tracker, each in its own category, with every category open.
  bool _trackersOnly = false;

  // Add Tags only: how tags are ordered inside groups, and whether the
  // Pinned row shows icons only (both remembered)
  TagSortMode _sortMode = TagSortMode.fromKey(
      ConfigProvider.instance.get(Settings.addTagsSortMode));
  bool _pinsCompact = ConfigProvider.instance.get(Settings.addTagsPinsCompact);

  // Quick filters (Gallery filter only)
  late Set<int> _quickTagIds;
  late bool _lastEdited;
  String? _place;
  late Set<MediaFilter> _media;
  late final bool _hasPlaces;
  bool _quickCompact = QuickFilters.compact;

  /// Frequent in the Gallery filter: open every time the popup opens.
  bool _frequentOpen = true;

  @override
  void initState() {
    super.initState();
    _selectedTagIds = List.from(widget.initialSelectedTagIds);
    _filterMode = widget.initialFilterMode;
    _noTagsOnly = widget.initialNoTagsOnly;
    _quickTagIds = {...widget.initialQuickTagIds};
    _lastEdited = widget.initialLastEdited;
    _place = widget.initialPlace;
    _media = {...widget.initialMedia};
    _hasPlaces = widget.mode == TagPickerMode.filter &&
        PlaceFilter.placesIn(widget.placeEntries).isNotEmpty;
    final entryDates = <int, DateTime>{
      for (final entry in EntriesProvider.instance.entries)
        if (entry.id != null) entry.id!: entry.timeCreate,
    };
    _usage = TagPickerLayout.usage(
        TagsProvider.instance.entryTags, entryDates, DateTime.now());
    _searchController.addListener(() {
      setState(() => _searchText = _searchController.text.toLowerCase());
    });
    _searchFocus.addListener(() {
      if (_searchFocus.hasFocus != _typing) {
        setState(() => _typing = _searchFocus.hasFocus);
      }
    });
  }

  @override
  void dispose() {
    _searchFocus.dispose();
    _searchController.dispose();
    super.dispose();
  }

  static int _groupKey(TagCategory? category) => category?.id ?? -1;

  void _toggleGroup(TagCategory? category) {
    final key = _groupKey(category);
    setState(() {
      if (!_openGroups.remove(key)) _openGroups.add(key);
    });
  }

  // attach mode helpers

  Future<void> _createAndAddTagWithName(
      TagsProvider provider, String name) async {
    final tagsBefore = List<Tag>.from(provider.tags);
    await showAppDialog(
      context: context,
      builder: (_) => EditTag(tag: null, initialName: name),
    );
    final newTag = provider.tags
        .where((tag) =>
            tagsBefore.every((existingTag) => existingTag.id != tag.id))
        .firstOrNull;
    if (newTag == null) return;

    _searchController.clear();

    if (widget.mode == TagPickerMode.attach) {
      final source = widget.source!;
      if (source.contains(newTag.id!)) return;
      if (mounted) await source.attach(context, newTag);
    }
  }

  /// Add Tags: the tag the keyboard's ✓ adds (3.7.0.44). The closest name
  /// wins (exact, then starts with, then a word starts with, then contains),
  /// then the most used. Tags already added are skipped.
  Tag? _bestMatch(TagPickerContent content, Set<int> added) {
    final query = _searchText.trim();
    if (widget.mode != TagPickerMode.attach || query.isEmpty) return null;
    int rank(Tag tag) {
      final name = tag.name.toLowerCase();
      if (name == query) return 0;
      if (name.startsWith(query)) return 1;
      if (name.split(RegExp(r'[\s\-_/&]+')).any((w) => w.startsWith(query))) {
        return 2;
      }
      return 3;
    }

    Tag? best;
    var bestRank = 99;
    var bestCount = -1;
    for (final group in content.groups) {
      for (final tag in group.tags) {
        if (added.contains(tag.id)) continue;
        final r = rank(tag);
        final count = _usage[tag.id]?.recentCount ?? 0;
        if (r < bestRank || (r == bestRank && count > bestCount)) {
          best = tag;
          bestRank = r;
          bestCount = count;
        }
      }
    }
    return best;
  }

  Tag? _currentBest;

  /// ✓ on the keyboard: adds the best match, clears the box and keeps the
  /// keyboard up for the next tag. With nothing new to add, it just closes
  /// the keyboard. It never creates a tag.
  Future<void> _submitSearch(String _) async {
    final best = _currentBest;
    if (widget.mode != TagPickerMode.attach || best == null) {
      _searchFocus.unfocus();
      return;
    }
    _searchController.clear();
    _searchFocus.requestFocus();
    await widget.source!.attach(context, best);
    if (mounted && !_searchFocus.hasFocus) _searchFocus.requestFocus();
  }

  // filter mode helpers

  void _notifyFilter() {
    widget.onFilterChanged?.call(_selectedTagIds, _filterMode, _noTagsOnly);
  }

  void _notifyQuick() =>
      widget.onQuickFiltersChanged?.call({..._quickTagIds}, _lastEdited);

  void _toggleQuickTag(Tag tag) {
    final turningOn = !_quickTagIds.contains(tag.id);
    setState(() {
      if (!_quickTagIds.remove(tag.id)) _quickTagIds.add(tag.id!);
    });
    // A pinned tag is a tag, so it can't go with No Tags (⭐ can)
    if (turningOn && _noTagsOnly && !Favourites.isFavouriteTag(tag)) {
      _setNoTagsOnly(false);
    }
    _notifyQuick();
  }

  void _toggleTrackers() {
    setState(() => _trackersOnly = !_trackersOnly);
    if (_trackersOnly && _noTagsOnly) _setNoTagsOnly(false);
  }

  Future<void> _pickPlace() async {
    final picked =
        await PlaceFilter.pick(context, widget.placeEntries, current: _place);
    if (picked == null || !mounted) return;
    if (picked == PlaceFilter.cleared) {
      _clearPlace();
      return;
    }
    setState(() => _place = picked);
    widget.onPlaceChanged?.call(_place);
  }

  void _clearPlace() {
    setState(() => _place = null);
    widget.onPlaceChanged?.call(null);
  }

  void _toggleMedia(MediaFilter filter) {
    setState(() => _media = MediaFilter.toggle(_media, filter));
    widget.onMediaChanged?.call({..._media});
  }

  void _toggleLastEdited() {
    setState(() => _lastEdited = !_lastEdited);
    _notifyQuick();
  }

  void _setSortMode(TagSortMode mode) {
    setState(() => _sortMode = mode);
    ConfigProvider.instance.set(Settings.addTagsSortMode, mode.name);
  }

  void _togglePinsCompact() {
    setState(() => _pinsCompact = !_pinsCompact);
    ConfigProvider.instance.set(Settings.addTagsPinsCompact, _pinsCompact);
  }

  Future<void> _togglePinnedTag(Tag tag) async {
    final source = widget.source!;
    if (source.contains(tag.id!)) {
      await source.detach(tag.id!);
    } else {
      await source.attach(context, tag);
    }
  }

  void _toggleQuickCompact() {
    setState(() => _quickCompact = !_quickCompact);
    QuickFilters.setCompact(_quickCompact);
  }

  void _addFilterTag(int tagId) {
    setState(() => _selectedTagIds.add(tagId));
    _notifyFilter();
  }

  void _removeFilterTag(int tagId) {
    setState(() => _selectedTagIds.remove(tagId));
    _notifyFilter();
  }

  /// No Tags clears the tag filters but keeps ⭐ Favourite, Last Edited
  /// and Places, which combine with it (3.7.0.40).
  void _setNoTagsOnly(bool value) {
    setState(() {
      _noTagsOnly = value;
      if (value) {
        _selectedTagIds = [];
        _filterMode = TagFilterMode.any;
        _trackersOnly = false;
        final favouriteId = Favourites.tag?.id;
        _quickTagIds = {
          for (final id in _quickTagIds)
            if (id == favouriteId) id,
        };
      }
    });
    _notifyFilter();
    if (value) _notifyQuick();
  }

  /// Clears the tags, No tags and custom quick filters. The Gallery's
  /// pill-row filters (⭐, Last Edited, Places, Media...) stay (3.7.0.64).
  void _clearAllFilters() {
    final favouriteId = Favourites.tag?.id;
    setState(() {
      _selectedTagIds = [];
      _filterMode = TagFilterMode.any;
      _noTagsOnly = false;
      _trackersOnly = false;
      _quickTagIds = {
        for (final id in _quickTagIds)
          if (id == favouriteId) id,
      };
    });
    _notifyFilter();
    _notifyQuick();
    Navigator.of(context).pop();
  }

  // builders

  Widget _buildAttachedChips(TagsProvider provider) {
    final source = widget.source!;
    final attachedIds = source.attachedTagIds;
    if (attachedIds.isEmpty) return const SizedBox.shrink();
    final attachedSet = attachedIds.toSet();
    final tagPool =
        provider.tags.where((tag) => attachedSet.contains(tag.id)).toList();
    final sections = provider.buildSections('', tagPool: tagPool);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TagGroupedChipList(
        sections: sections,
        chipBuilder: (tag) => TagChip(
          tag: tag,
          value: source.valueFor(tag.id!),
          onTap: (source.supportsValues && tag.tagType == TagType.tracker)
              ? () => source.editValue(context, tag)
              : null,
          onRemove: () => source.detach(tag.id!),
        ),
      ),
    );
  }

  Widget _buildFilterSelectedChips(TagsProvider provider) {
    if (_selectedTagIds.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: _selectedTagIds.map((tagId) {
          final tag = provider.tags
              .where((candidate) => candidate.id == tagId)
              .firstOrNull;
          if (tag == null) return const SizedBox.shrink();
          return TagChip(tag: tag, onRemove: () => _removeFilterTag(tagId));
        }).toList(),
      ),
    );
  }

  /// Any/All (once two tags are picked) and No tags, on one row.
  Widget _buildFilterRow(BuildContext context, AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: _selectedTagIds.length < 2 || _noTagsOnly
                  ? const SizedBox.shrink()
                  : _buildFilterModeToggle(context, l10n),
            ),
          ),
          _buildNoTagsToggle(l10n),
        ],
      ),
    );
  }

  Widget _buildFilterModeToggle(BuildContext context, AppLocalizations l10n) {
    return SegmentedButton<TagFilterMode>(
      showSelectedIcon: false,
      style: const ButtonStyle(visualDensity: VisualDensity.compact),
      segments: [
        ButtonSegment(
          value: TagFilterMode.any,
          label: Text(l10n.tagFilterModeAny),
        ),
        ButtonSegment(
          value: TagFilterMode.all,
          label: Text(l10n.tagFilterModeAll),
        ),
      ],
      selected: {_filterMode},
      onSelectionChanged: (selected) {
        setState(() => _filterMode = selected.first);
        _notifyFilter();
      },
    );
  }

  Widget _buildNoTagsToggle(AppLocalizations l10n) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.noTagsFilterLabel,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(width: 4),
        Transform.scale(
          scale: 0.8,
          child: Switch(
            value: _noTagsOnly,
            onChanged: _setNoTagsOnly,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
      ],
    );
  }

  Widget _buildSearchField(AppLocalizations l10n, TagsProvider provider) {
    final showAdd = _searchText.isNotEmpty &&
        widget.mode == TagPickerMode.attach &&
        !provider.tags
            .any((tag) => tag.name.toLowerCase() == _searchText.toLowerCase());

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: SearchBar(
        controller: _searchController,
        focusNode: _searchFocus,
        textInputAction: TextInputAction.done,
        onSubmitted: _submitSearch,
        hintText: l10n.addTagsSearchHint,
        elevation: const WidgetStatePropertyAll(0),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.only(left: 4, right: 4),
        ),
        backgroundColor: WidgetStatePropertyAll(
          Theme.of(context).colorScheme.secondaryContainer,
        ),
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Icon(
            Icons.search_rounded,
            color: Theme.of(context).colorScheme.secondary,
          ),
        ),
        trailing: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            transitionBuilder: (child, animation) {
              final scale = TweenSequence([
                TweenSequenceItem(
                  tween: Tween<double>(begin: 0.0, end: 1.1)
                      .chain(CurveTween(curve: Curves.easeOut)),
                  weight: 60,
                ),
                TweenSequenceItem(
                  tween: Tween<double>(begin: 1.1, end: 1.0)
                      .chain(CurveTween(curve: Curves.easeIn)),
                  weight: 40,
                ),
              ]).animate(animation);
              return ScaleTransition(scale: scale, child: child);
            },
            child: showAdd
                ? IconButton(
                    key: const ValueKey('addButton'),
                    icon: const Icon(Icons.add_rounded),
                    onPressed: () => _createAndAddTagWithName(
                        provider, sanitizeTagName(_searchController.text)),
                  )
                : const SizedBox.shrink(key: ValueKey('empty')),
          ),
          if (widget.mode == TagPickerMode.attach) ...[
            // outlineVariant blends into the search bar's fill, so the
            // divider is drawn from the bar's own text colour (3.7.0.39)
            Container(
              width: 1,
              height: 24,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              color: Theme.of(context)
                  .colorScheme
                  .onSecondaryContainer
                  .withValues(alpha: 0.35),
            ),
            IconButton(
              isSelected: _trackersOnly,
              tooltip: l10n.addTagsTrackersOnly,
              icon: const Icon(Icons.numbers_rounded),
              selectedIcon: Icon(Icons.numbers_rounded,
                  color: Theme.of(context).colorScheme.onPrimary),
              style: _trackersOnly
                  ? IconButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary)
                  : null,
              onPressed: () => setState(() => _trackersOnly = !_trackersOnly),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final source = widget.source;
    if (source != null) {
      // Rebuild when source mutates
      return ListenableBuilder(
        listenable: source,
        builder: (context, _) => _buildDialog(context),
      );
    }
    return _buildDialog(context);
  }

  Widget _buildDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Consumer<TagsProvider>(
      builder: (context, provider, _) {
        // Available pool excludes tags already selected/attached
        final List<int> excludedIds;
        if (widget.mode == TagPickerMode.attach) {
          // While searching, added tags stay in the matches, marked Added,
          // instead of the search saying No Results (3.7.0.44)
          excludedIds =
              _searchText.isNotEmpty ? [] : widget.source!.attachedTagIds;
        } else if (widget.mode == TagPickerMode.filter) {
          excludedIds = _selectedTagIds;
        } else {
          excludedIds = [];
        }

        final trackersOnly = (widget.mode == TagPickerMode.filter ||
                widget.mode == TagPickerMode.attach) &&
            _trackersOnly;
        bool typeMatch(Tag tag) => trackersOnly
            ? tag.tagType == TagType.tracker || Favourites.isFavouriteTag(tag)
            : widget.tagTypeFilter == null ||
                tag.tagType == widget.tagTypeFilter;
        final pool = provider.tags
            .where((tag) => !excludedIds.contains(tag.id) && typeMatch(tag))
            .toList();

        // ⭐ Favourite is set with the star button; only the Gallery filter
        // offers it, pinned at the top
        final content = TagPickerLayout.build(
          pool: pool,
          categories: provider.categories,
          usage: _usage,
          query: _searchText,
          sortMode: widget.mode == TagPickerMode.attach
              ? _sortMode
              : TagSortMode.usage,
        );
        final hasTrackers =
            provider.tags.any((tag) => tag.tagType == TagType.tracker);

        final String title;
        switch (widget.mode) {
          case TagPickerMode.attach:
            title = l10n.addTagsTitle;
          case TagPickerMode.selectSingle:
            title = l10n.selectTagTitle;
          case TagPickerMode.filter:
            title = l10n.filterTagsTitle;
        }

        return AlertDialog(
          title: widget.mode == TagPickerMode.attach
              ? Row(children: [
                  Expanded(child: Text(title)),
                  _buildSortButton(l10n),
                ])
              : Text(title),
          contentPadding: widget.mode == TagPickerMode.selectSingle
              ? const EdgeInsets.fromLTRB(24, 16, 24, 0)
              : null,
          content: SizedBox(
            width: double.maxFinite,
            child: _buildContent(context, l10n, provider, content,
                hasTrackers: hasTrackers),
          ),
          actions: _buildActions(context, l10n, provider),
        );
      },
    );
  }

  Widget _buildContent(
    BuildContext context,
    AppLocalizations l10n,
    TagsProvider provider,
    TagPickerContent content, {
    bool hasTrackers = false,
  }) {
    Future<void> pick(Tag tag) async {
      switch (widget.mode) {
        case TagPickerMode.attach:
          await widget.source!.attach(context, tag);
        case TagPickerMode.selectSingle:
          Navigator.of(context).pop(tag);
        case TagPickerMode.filter:
          _addFilterTag(tag.id!);
      }
    }

    final attach = widget.mode == TagPickerMode.attach;
    final addedIds = attach && _searchText.isNotEmpty
        ? widget.source!.attachedTagIds.toSet()
        : const <int>{};
    final best = _bestMatch(content, addedIds);
    _currentBest = best;

    final list = _TagPickerList(
      content: content,
      searching: _searchText.isNotEmpty || _trackersOnly,
      addedIds: addedIds,
      bestId: best?.id,
      onRemoveAdded: attach
          ? (tag) async {
              await widget.source!.detach(tag.id!);
            }
          : null,
      collapsibleFrequent: widget.mode != TagPickerMode.selectSingle,
      frequentOpen: _frequentOpen,
      onToggleFrequent: () => setState(() => _frequentOpen = !_frequentOpen),
      isOpen: (category) => _openGroups.contains(_groupKey(category)),
      onToggle: _toggleGroup,
      onPick: pick,
    );

    if (widget.mode == TagPickerMode.selectSingle) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildSearchField(l10n, provider),
          const SizedBox(height: 8),
          if (content.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(l10n.noResults),
            )
          else
            Flexible(child: SingleChildScrollView(child: list)),
        ],
      );
    }

    // While No Tags is on, the tag parts are dimmed, but Quick filters stay
    // usable: ⭐, Last Edited and Places combine with it (3.7.0.40)
    Widget dimmed(Widget child) => AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: _noTagsOnly ? 0.3 : 1.0,
          child: IgnorePointer(ignoring: _noTagsOnly, child: child),
        );

    final top = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.mode == TagPickerMode.filter)
          _buildFilterSelectedChips(provider),
        _buildSearchField(l10n, provider),
        const SizedBox(height: 8),
      ],
    );

    // Since 3.7.0.64 Favourite, Trackers, Last Edited, Places and Media
    // are pills in the Gallery's row; this keeps only your custom pins
    final pinnedQuick = [
      for (final id in QuickFilters.pinnedIds)
        ...provider.tags.where((tag) => tag.id == id),
    ];
    final quick = widget.mode == TagPickerMode.filter && pinnedQuick.isNotEmpty
        ? QuickFiltersSection(
            builtIns: false,
            favourite: Favourites.tag,
            showTrackers: hasTrackers,
            pinned: pinnedQuick,
            activeTagIds: _quickTagIds,
            trackersOn: _trackersOnly,
            lastEditedOn: _lastEdited,
            compact: _quickCompact,
            enabled: true,
            onToggleTag: _toggleQuickTag,
            onToggleTrackers: _toggleTrackers,
            onToggleLastEdited: _toggleLastEdited,
            onToggleCompact: _toggleQuickCompact,
            showPlaces: _hasPlaces,
            place: _place,
            onPickPlace: _pickPlace,
            onClearPlace: _clearPlace,
            media: _media,
            onToggleMedia: widget.onMediaChanged == null ? null : _toggleMedia,
          )
        : null;

    final rest = content.isEmpty && (_searchText.isNotEmpty || _trackersOnly)
        ? Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(l10n.noResults),
          )
        : list;

    if (attach) return _buildAttachContent(context, l10n, provider, rest);

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.note != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(widget.note!,
                  style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant)),
            ),
          if (widget.mode == TagPickerMode.filter)
            _buildFilterRow(context, l10n),
          dimmed(top),
          if (quick != null) quick,
          dimmed(rest),
        ],
      ),
    );
  }

  /// Add Tags (3.7.0.44): the search bar stays under the title. Below it
  /// scroll the added tags (grouped by category), a divider, Pinned,
  /// Frequent and the categories. While the search box has the keyboard,
  /// the added tags fold into one line under the search bar instead, so
  /// matches start right below it.
  Widget _buildAttachContent(BuildContext context, AppLocalizations l10n,
      TagsProvider provider, Widget rest) {
    final source = widget.source!;
    final hasAdded = source.attachedTagIds.isNotEmpty;
    final folded = _typing && hasAdded;
    final scrolling = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!folded && hasAdded) ...[
          _buildAttachedChips(provider),
          const SizedBox(height: 6),
          Divider(
              height: 1, color: Theme.of(context).colorScheme.outlineVariant),
          const SizedBox(height: 10),
        ],
        if (_searchText.isEmpty &&
            !_trackersOnly &&
            TagPinList.addTags.ids.isNotEmpty)
          PinnedTagsSection(
            tags: TagPinList.addTags.tags,
            onIds: source.attachedTagIds.toSet(),
            compact: _pinsCompact,
            onToggleTag: _togglePinnedTag,
            onToggleCompact: _togglePinsCompact,
          ),
        rest,
      ],
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.note != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(widget.note!,
                style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ),
        _buildSearchField(l10n, provider),
        if (folded) _buildFoldedAttached(context, l10n, provider),
        const SizedBox(height: 8),
        Flexible(child: SingleChildScrollView(child: scrolling)),
      ],
    );
  }

  /// The added tags as one sideways line, newest first, with a count.
  /// Tapping the count closes the keyboard, which shows them grouped again.
  Widget _buildFoldedAttached(
      BuildContext context, AppLocalizations l10n, TagsProvider provider) {
    final source = widget.source!;
    final ids = source.attachedTagIds.reversed.toList();
    final byId = {for (final tag in provider.tags) tag.id: tag};
    final tags = [
      for (final id in ids)
        if (byId[id] != null) byId[id]!,
    ];
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => _searchFocus.unfocus(),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 2, 4, 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.addTagsAddedCount(tags.length),
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600)),
                Icon(Icons.expand_more_rounded,
                    size: 18, color: colorScheme.onSurfaceVariant),
              ],
            ),
          ),
        ),
        ShaderMask(
          shaderCallback: (rect) => const LinearGradient(
            colors: [Colors.white, Colors.white, Colors.transparent],
            stops: [0, 0.88, 1],
          ).createShader(rect),
          blendMode: BlendMode.dstIn,
          child: WinSideways(
              child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final tag in tags)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 6),
                    child: TagChip(
                      tag: tag,
                      value: source.valueFor(tag.id!),
                      onTap: (source.supportsValues &&
                              tag.tagType == TagType.tracker)
                          ? () => source.editValue(context, tag)
                          : null,
                      onRemove: () => source.detach(tag.id!),
                    ),
                  ),
                const SizedBox(width: 24),
              ],
            ),
          )),
        ),
      ],
    );
  }

  /// Add Tags: Sort by Usage · My Order, remembered. The button shows the
  /// sort that's on (3.7.0.44): a bar chart for usage, the reorder lines for
  /// your own order.
  Widget _buildSortButton(AppLocalizations l10n) {
    String label(TagSortMode mode) => switch (mode) {
          TagSortMode.usage => l10n.addTagsSortUsage,
          TagSortMode.manual => l10n.addTagsSortManual,
        };
    IconData icon(TagSortMode mode) => switch (mode) {
          TagSortMode.usage => Icons.bar_chart_rounded,
          TagSortMode.manual => Icons.reorder_rounded,
        };
    final colorScheme = Theme.of(context).colorScheme;
    return PopupMenuButton<TagSortMode>(
      tooltip: '${l10n.addTagsSortTitle}: ${label(_sortMode)}',
      initialValue: _sortMode,
      onSelected: _setSortMode,
      icon: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colorScheme.primary.withValues(alpha: 0.16),
        ),
        child: Icon(icon(_sortMode), size: 20, color: colorScheme.primary),
      ),
      itemBuilder: (context) => [
        for (final mode in TagSortMode.values)
          PopupMenuItem(
            value: mode,
            child: Row(
              children: [
                Icon(icon(mode),
                    size: 20,
                    color: mode == _sortMode
                        ? colorScheme.primary
                        : colorScheme.onSurfaceVariant),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(label(mode),
                      style: mode == _sortMode
                          ? TextStyle(color: colorScheme.primary)
                          : null),
                ),
                if (mode == _sortMode)
                  Icon(Icons.check_rounded,
                      size: 18, color: colorScheme.primary),
              ],
            ),
          ),
      ],
    );
  }

  List<Widget> _buildActions(
      BuildContext context, AppLocalizations l10n, TagsProvider provider) {
    final close = TextButton(
      onPressed: () => Navigator.of(context).pop(),
      child: Text(MaterialLocalizations.of(context).closeButtonLabel),
    );

    final manageTags = TextButton(
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const TagsSettings()),
      ),
      child: Text(l10n.manageTags),
    );

    switch (widget.mode) {
      case TagPickerMode.attach:
        return [manageTags, close];
      case TagPickerMode.selectSingle:
        return [close];
      case TagPickerMode.filter:
        final count = widget.resultCount;
        return [
          TextButton(
            onPressed: _clearAllFilters,
            child: Text(l10n.clearAllFilters),
          ),
          if (count == null)
            close
          else
            GalleryShowLogsButton(
                count: count(), onPressed: () => Navigator.of(context).pop()),
        ];
    }
  }
}

/// Pinned ⭐, the Frequent row, then collapsible groups.
class _TagPickerList extends StatelessWidget {
  final TagPickerContent content;
  final bool searching;
  final bool Function(TagCategory?) isOpen;
  final void Function(TagCategory?) onToggle;
  final Future<void> Function(Tag) onPick;

  /// Gallery filter: Frequent has a ▾ header and no "Last 60 days".
  final bool collapsibleFrequent;
  final bool frequentOpen;
  final VoidCallback? onToggleFrequent;

  /// Add Tags while searching (3.7.0.44): tags already on the entry, shown
  /// as Added (tap removes), and the ✓ best match, ringed.
  final Set<int> addedIds;
  final int? bestId;
  final Future<void> Function(Tag)? onRemoveAdded;

  const _TagPickerList({
    required this.content,
    required this.searching,
    this.addedIds = const {},
    this.bestId,
    this.onRemoveAdded,
    this.collapsibleFrequent = false,
    this.frequentOpen = true,
    this.onToggleFrequent,
    required this.isOpen,
    required this.onToggle,
    required this.onPick,
  });

  Widget _chips(BuildContext context, List<Tag> tags) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    Widget chip(Tag tag) {
      if (addedIds.contains(tag.id)) {
        return Semantics(
          label: '${tag.name}, ${l10n.addTagsAdded}',
          child: TagChip(
            tag: tag,
            filled: true,
            onTap: () => onRemoveAdded?.call(tag),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_rounded, size: 14, color: colorScheme.primary),
                const SizedBox(width: 2),
                Text(l10n.addTagsAdded,
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: colorScheme.primary)),
              ],
            ),
          ),
        );
      }
      if (tag.id == bestId) {
        return Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(19),
            border: Border.all(color: colorScheme.primary, width: 2),
          ),
          child: TagChip(
            tag: tag,
            onTap: () => onPick(tag),
            trailing: Icon(Icons.keyboard_return_rounded,
                size: 14, color: colorScheme.primary),
          ),
        );
      }
      return TagChip(tag: tag, onTap: () => onPick(tag));
    }

    return Wrap(
      spacing: 6,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [for (final tag in tags) chip(tag)],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final labelStyle = theme.textTheme.labelMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.6,
    );
    final favourite = content.pinnedFavourite;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (favourite != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _chips(context, [favourite]),
          ),
        if (!searching &&
            content.frequent.isNotEmpty &&
            collapsibleFrequent) ...[
          Semantics(
            button: true,
            expanded: frequentOpen,
            child: InkWell(
              onTap: onToggleFrequent,
              child: SizedBox(
                height: 36,
                child: Row(
                  children: [
                    AnimatedRotation(
                      turns: frequentOpen ? 0.25 : 0,
                      duration: const Duration(milliseconds: 150),
                      child: Icon(Icons.chevron_right_rounded,
                          size: 20, color: theme.colorScheme.onSurfaceVariant),
                    ),
                    const SizedBox(width: 6),
                    Text(l10n.tagPickerFrequent.toUpperCase(),
                        style: labelStyle),
                  ],
                ),
              ),
            ),
          ),
          if (frequentOpen) ...[
            const SizedBox(height: 6),
            _chips(context, content.frequent),
          ],
          const SizedBox(height: 10),
          Divider(height: 1, color: theme.colorScheme.outlineVariant),
        ] else if (!searching && content.frequent.isNotEmpty) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(l10n.tagPickerFrequent.toUpperCase(),
                    style: labelStyle),
              ),
              Text(l10n.tagPickerFrequentWindow,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            ],
          ),
          const SizedBox(height: 8),
          _chips(context, content.frequent),
          const SizedBox(height: 10),
          Divider(height: 1, color: theme.colorScheme.outlineVariant),
        ],
        for (final group in content.groups)
          _TagGroupSection(
            group: group,
            open: searching || isOpen(group.category),
            onToggle: searching ? null : () => onToggle(group.category),
            chips: _chips(context, group.tags),
          ),
      ],
    );
  }
}

class _TagGroupSection extends StatelessWidget {
  final TagPickerGroup group;
  final bool open;
  final VoidCallback? onToggle;
  final Widget chips;

  const _TagGroupSection({
    required this.group,
    required this.open,
    required this.onToggle,
    required this.chips,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final category = group.category;
    final name = category?.name ?? l10n.tagCategoryUncategorized;

    return DecoratedBox(
      decoration: BoxDecoration(
        border:
            Border(bottom: BorderSide(color: theme.colorScheme.outlineVariant)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            expanded: open,
            child: InkWell(
              onTap: onToggle,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Row(
                  children: [
                    AnimatedRotation(
                      turns: open ? 0.25 : 0,
                      duration: const Duration(milliseconds: 150),
                      child: Icon(Icons.chevron_right_rounded,
                          size: 20, color: theme.colorScheme.onSurfaceVariant),
                    ),
                    const SizedBox(width: 6),
                    if (category != null)
                      TagIconGlyph(
                        icon: category.icon,
                        iconType: category.iconType,
                        fallbackIcon: Icons.folder_rounded,
                        color: category.resolvedColor(context),
                        size: 18,
                      )
                    else
                      Icon(Icons.folder_open_rounded,
                          size: 18, color: theme.colorScheme.onSurfaceVariant),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        name,
                        overflow: TextOverflow.fade,
                        softWrap: false,
                        maxLines: 1,
                        style: theme.textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                    Container(
                      constraints: const BoxConstraints(minWidth: 26),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Text(
                        '${group.tags.length}',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ),
                    const SizedBox(width: 4),
                  ],
                ),
              ),
            ),
          ),
          if (open)
            Padding(
              padding: const EdgeInsets.fromLTRB(26, 2, 0, 12),
              child: chips,
            ),
        ],
      ),
    );
  }
}
