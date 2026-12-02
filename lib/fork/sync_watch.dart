// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

import 'dart:async';

import 'package:daily_you/fork/sync_copies.dart';
import 'package:daily_you/database/app_database.dart';
import 'package:material_ui/material_ui.dart';

/// Picks up a journal another device changed (3.7.0.74): checks the sync
/// folder whenever the app comes back, and once an open editor closes.
class SyncOnResume with WidgetsBindingObserver {
  SyncOnResume._();
  static final SyncOnResume instance = SyncOnResume._();

  bool _started = false;
  bool _waitingForEditor = false;

  void start() {
    if (_started) return;
    _started = true;
    WidgetsBinding.instance.addObserver(this);
    SyncCopies.watch();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(check());
  }

  Future<void> check() async {
    if (AppDatabase.editorsOpen > 0) {
      _waitingForEditor = true;
      return;
    }
    await AppDatabase.instance.pullIfExternalChanged();
    // Syncthing may have dropped a sync-conflict copy meanwhile
    unawaited(SyncCopies.scan());
  }

  static void editorOpened() => AppDatabase.editorsOpen++;

  static void editorClosed() {
    if (AppDatabase.editorsOpen > 0) AppDatabase.editorsOpen--;
    if (AppDatabase.editorsOpen == 0 && instance._waitingForEditor) {
      instance._waitingForEditor = false;
      unawaited(instance.check());
    }
  }
}

/// Thin line that runs while a newer journal from the sync folder loads.
class SyncLoadingLine extends StatelessWidget implements PreferredSizeWidget {
  const SyncLoadingLine({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(3);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      height: 3,
      child: ValueListenableBuilder<bool>(
        valueListenable: AppDatabase.instance.pullingExternal,
        builder: (context, pulling, _) => AnimatedOpacity(
          opacity: pulling ? 1 : 0,
          duration: const Duration(milliseconds: 200),
          child: pulling
              ? LinearProgressIndicator(
                  minHeight: 3,
                  color: cs.primary,
                  backgroundColor: cs.surfaceContainerHighest,
                  semanticsLabel: 'Loading latest changes',
                )
              : const SizedBox.shrink(),
        ),
      ),
    );
  }
}

/// Tells the user when a clash with another device was kept as a backup.
class SyncConflictNotice extends StatefulWidget {
  const SyncConflictNotice({super.key, required this.child});
  final Widget child;

  @override
  State<SyncConflictNotice> createState() => _SyncConflictNoticeState();
}

class _SyncConflictNoticeState extends State<SyncConflictNotice> {
  @override
  void initState() {
    super.initState();
    AppDatabase.instance.conflictBackups.addListener(_show);
  }

  @override
  void dispose() {
    AppDatabase.instance.conflictBackups.removeListener(_show);
    super.dispose();
  }

  void _show() {
    if (!mounted) return;
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(const SnackBar(
      behavior: SnackBarBehavior.floating,
      duration: Duration(seconds: 6),
      content: Text('Both devices changed the journal at the same time. One '
          'version was saved as a backup copy in the sync folder.'),
    ));
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
