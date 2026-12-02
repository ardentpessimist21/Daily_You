// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

// Settings › Backup & Restore › Sync copies (3.7.0.76).

import 'package:daily_you/fork/moods.dart';
import 'package:daily_you/fork/sync_copies.dart';
import 'package:daily_you/l10n/generated/app_localizations.dart';
import 'package:daily_you/providers/entries_provider.dart';
import 'package:daily_you/time_manager.dart';
import 'package:daily_you/widgets/mood_icon.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

String copyFromText(AppLocalizations l10n, CopyDevice device) =>
    switch (device) {
      CopyDevice.pc => l10n.syncCopyFromPc,
      CopyDevice.phone => l10n.syncCopyFromPhone,
      CopyDevice.other => l10n.syncCopyFromOther,
    };

String _deviceWord(AppLocalizations l10n, CopyDevice device) =>
    switch (device) {
      CopyDevice.pc => l10n.syncCopyDevicePc,
      CopyDevice.phone => l10n.syncCopyDevicePhone,
      CopyDevice.other => l10n.syncCopyDeviceOther,
    };

/// A small dot for things to review.
class ReviewDot extends StatelessWidget {
  const ReviewDot({super.key, required this.child, this.offset});

  final Widget child;
  final Offset? offset;

  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<List<SyncCopy>>(
        valueListenable: SyncCopies.toReview,
        builder: (context, copies, _) => Badge(
          key: const ValueKey('sync-copies-dot'),
          isLabelVisible: copies.isNotEmpty,
          smallSize: 9,
          offset: offset,
          backgroundColor: Theme.of(context).colorScheme.error,
          child: child,
        ),
      );
}

/// The Sync copies row on Backup & Restore.
class SyncCopiesRow extends StatelessWidget {
  const SyncCopiesRow({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ValueListenableBuilder<List<SyncCopy>>(
      valueListenable: SyncCopies.toReview,
      builder: (context, copies, _) => ListTile(
        key: const ValueKey('sync-copies-row'),
        leading: const ReviewDot(child: Icon(Icons.content_copy_rounded)),
        title: Text(l10n.syncCopiesTitle),
        subtitle: Text(copies.isEmpty
            ? l10n.syncCopiesNone
            : l10n.syncCopiesToReview(
                copies.length, copyFromText(l10n, copies.first.device))),
        trailing: Icon(Icons.chevron_right_rounded,
            color: Theme.of(context).colorScheme.onSurfaceVariant),
        minVerticalPadding: 14,
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
            allowSnapshotting: false,
            builder: (_) => const SyncCopiesPage())),
      ),
    );
  }
}

class SyncCopiesPage extends StatefulWidget {
  const SyncCopiesPage({super.key});

  @override
  State<SyncCopiesPage> createState() => _SyncCopiesPageState();
}

class _SyncCopiesPageState extends State<SyncCopiesPage> {
  @override
  void initState() {
    super.initState();
    SyncCopies.scan();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final format = DateFormat.yMMMd(TimeManager.currentLocale(context)).add_jm();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.syncCopiesTitle), centerTitle: true),
      body: ValueListenableBuilder<List<SyncCopy>>(
        valueListenable: SyncCopies.all,
        builder: (context, copies, _) {
          final pending = {for (final c in SyncCopies.toReview.value) c.name};
          return ListView(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Text(l10n.syncCopiesIntro,
                    style:
                        TextStyle(color: theme.colorScheme.onSurfaceVariant)),
              ),
              if (copies.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(child: Text(l10n.syncCopiesNone)),
                ),
              for (final copy in copies)
                ListTile(
                  key: ValueKey('sync-copy-${copy.name}'),
                  leading: Badge(
                    isLabelVisible: pending.contains(copy.name),
                    smallSize: 9,
                    backgroundColor: theme.colorScheme.error,
                    child: Icon(copy.device == CopyDevice.phone
                        ? Icons.smartphone_rounded
                        : copy.device == CopyDevice.pc
                            ? Icons.computer_rounded
                            : Icons.devices_rounded),
                  ),
                  title: Text(_titleOf(l10n, copy.device)),
                  subtitle: Text(
                      copy.time == null ? copy.name : format.format(copy.time!)),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      allowSnapshotting: false,
                      builder: (_) => CopyReviewPage(copy: copy))),
                ),
            ],
          );
        },
      ),
    );
  }
}

String _titleOf(AppLocalizations l10n, CopyDevice device) => switch (device) {
      CopyDevice.pc => l10n.syncCopyTitlePc,
      CopyDevice.phone => l10n.syncCopyTitlePhone,
      CopyDevice.other => l10n.syncCopyTitleOther,
    };

class CopyReviewPage extends StatefulWidget {
  const CopyReviewPage({super.key, required this.copy, this.loader});

  final SyncCopy copy;

  /// For tests: reads the copy's logs.
  final Future<List<CopyEntry>?> Function(SyncCopy)? loader;

  @override
  State<CopyReviewPage> createState() => _CopyReviewPageState();
}

class _CopyReviewPageState extends State<CopyReviewPage> {
  CopyReview? _review;
  bool _failed = false;
  bool _working = false;
  final Set<CopyEntry> _bringBack = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final entries = await (widget.loader ?? SyncCopies.read)(widget.copy);
    if (!mounted) return;
    setState(() {
      if (entries == null) {
        _failed = true;
      } else {
        _review = compareCopy(EntriesProvider.instance.entries, entries);
      }
    });
  }

  Future<void> _apply() async {
    final review = _review!;
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _working = true);
    final undo = await SyncCopies.apply(
        [for (final m in review.missing) if (_bringBack.contains(m)) m],
        review.different);
    await SyncCopies.markReviewed(widget.copy.name);
    if (!mounted) return;
    setState(() => _working = false);
    final delete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.syncCopyDeleteTitle),
        content: Text(l10n.syncCopyDeleteBody),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.syncCopyKeepIt)),
          FilledButton(
              key: const ValueKey('sync-copy-delete'),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.syncCopyDelete)),
        ],
      ),
    );
    if (delete == true) await SyncCopies.delete(widget.copy);
    if (undo.count > 0) {
      messenger.showSnackBar(SnackBar(
        content: Text(l10n.syncCopyBroughtBack(undo.count)),
        duration: const Duration(seconds: 8),
        action: SnackBarAction(label: l10n.statsUndo, onPressed: undo.run),
      ));
    }
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final review = _review;
    final device = _deviceWord(l10n, widget.copy.device);
    return Scaffold(
      appBar: AppBar(
          title: Text(_titleOf(l10n, widget.copy.device)), centerTitle: true),
      body: _failed
          ? Center(child: Text(l10n.syncCopyUnreadable))
          : review == null
              ? const Center(child: CircularProgressIndicator())
              : review.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Text(l10n.syncCopyNothing,
                            textAlign: TextAlign.center),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(12, 4, 12, 96),
                      children: [
                        if (review.missing.isNotEmpty) ...[
                          _Heading(
                            title: l10n.syncCopyMissing,
                            note: l10n
                                .syncCopyMissingHint(review.missing.length),
                            action: TextButton(
                              key: const ValueKey('sync-bring-back-all'),
                              onPressed: () => setState(
                                  () => _bringBack.addAll(review.missing)),
                              child: Text(l10n.syncCopyBringBackAll),
                            ),
                          ),
                          for (final m in review.missing)
                            _MissingCard(
                              copy: m,
                              picked: _bringBack.contains(m),
                              onToggle: () => setState(() =>
                                  _bringBack.contains(m)
                                      ? _bringBack.remove(m)
                                      : _bringBack.add(m)),
                            ),
                        ],
                        if (review.different.isNotEmpty) ...[
                          _Heading(title: l10n.syncCopyDifferent(device)),
                          for (final d in review.different)
                            _DiffCard(
                              diff: d,
                              device: device,
                              onChanged: (c) => setState(() => d.choice = c),
                            ),
                        ],
                      ],
                    ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: review == null || review.isEmpty
          ? null
          : FloatingActionButton.extended(
              key: const ValueKey('sync-copy-apply'),
              onPressed: _working ? null : _apply,
              backgroundColor: theme.colorScheme.primary,
              foregroundColor: theme.colorScheme.onPrimary,
              icon: const Icon(Icons.check_rounded),
              label: Text(l10n.syncCopyApply),
            ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading({required this.title, this.note, this.action});

  final String title;
  final String? note;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 12, 0, 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary)),
                if (note != null)
                  Text(note!,
                      style: TextStyle(
                          fontSize: 12,
                          color: theme.colorScheme.onSurfaceVariant)),
              ],
            ),
          ),
          if (action != null) action!,
        ],
      ),
    );
  }
}

String _when(BuildContext context, DateTime time) =>
    DateFormat.yMMMEd(TimeManager.currentLocale(context)).add_jm().format(time);

class _MissingCard extends StatelessWidget {
  const _MissingCard(
      {required this.copy, required this.picked, required this.onToggle});

  final CopyEntry copy;
  final bool picked;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final e = copy.entry;
    return Card.filled(
      color: theme.colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              if (e.mood != null) ...[
                MoodIcon(moodValue: e.mood, size: 18, allowScaling: false),
                const SizedBox(width: 6),
              ],
              Expanded(
                child: Text(_when(context, e.timeCreate),
                    style: const TextStyle(fontWeight: FontWeight.w600)),
              ),
            ]),
            const SizedBox(height: 6),
            Text(e.text.trim(), maxLines: 4, overflow: TextOverflow.ellipsis),
            if (copy.tags.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(copy.tags.map((t) => '#${t.$1.name}').join('  '),
                  style: TextStyle(
                      fontSize: 12, color: theme.colorScheme.onSurfaceVariant)),
            ],
            Align(
              alignment: Alignment.centerRight,
              child: picked
                  ? FilledButton.tonalIcon(
                      onPressed: onToggle,
                      icon: const Icon(Icons.check_rounded),
                      label: Text(l10n.syncCopyBringBack))
                  : OutlinedButton(
                      onPressed: onToggle,
                      child: Text(l10n.syncCopyBringBack)),
            ),
          ],
        ),
      ),
    );
  }
}

class _DiffCard extends StatelessWidget {
  const _DiffCard(
      {required this.diff, required this.device, required this.onChanged});

  final EntryDiff diff;
  final String device;
  final ValueChanged<DiffChoice> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    Widget side(String label, int? mood, String text) => Expanded(
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(
                    child: Text(label,
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.onSurfaceVariant)),
                  ),
                  if (mood != null)
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                          color: Moods.colorOf(mood), shape: BoxShape.circle),
                    ),
                ]),
                const SizedBox(height: 4),
                Text(text.trim(), maxLines: 8, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        );
    return Card.filled(
      color: theme.colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(_when(context, diff.mine.timeCreate),
                style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  side(l10n.syncCopyYours, diff.mine.mood, diff.mine.text),
                  const SizedBox(width: 8),
                  side(l10n.syncCopyTheirs(device), diff.theirs.entry.mood,
                      diff.theirs.entry.text),
                ],
              ),
            ),
            const SizedBox(height: 10),
            SegmentedButton<DiffChoice>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                    value: DiffChoice.keepMine,
                    label: Text(l10n.syncCopyKeepMine)),
                ButtonSegment(
                    value: DiffChoice.useTheirs,
                    label: Text(l10n.syncCopyUseTheirs(device))),
                ButtonSegment(
                    value: DiffChoice.keepBoth,
                    label: Text(l10n.syncCopyKeepBoth)),
              ],
              selected: {diff.choice},
              onSelectionChanged: (s) => onChanged(s.first),
            ),
          ],
        ),
      ),
    );
  }
}
