// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

// Syncthing screens (3.7.0.86): the cloud on Home with its Sync sheet, the
// offline and read-only banners, waiting for the other device's changes,
// the editing-lock dialog and the merge message.

import 'dart:async';
import 'dart:io';

import 'package:daily_you/database/app_database.dart';
import 'package:daily_you/fork/sync_copies_page.dart';
import 'package:daily_you/fork/syncthing/auto_merge.dart';
import 'package:daily_you/fork/syncthing/syncthing_client.dart';
import 'package:daily_you/fork/syncthing/syncthing_sync.dart';
import 'package:daily_you/widgets/app_dialog.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

SyncthingSync get _sync => SyncthingSync.instance;

Color _okColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF8FD19E)
        : const Color(0xFF1E6B34);

Color healthColor(BuildContext context, SyncHealth health) {
  final cs = Theme.of(context).colorScheme;
  return switch (health) {
    SyncHealth.upToDate => _okColor(context),
    SyncHealth.syncing => cs.primary,
    SyncHealth.offline => cs.outline,
    SyncHealth.notRunning || SyncHealth.problem => cs.error,
    SyncHealth.notSetUp => cs.outline,
  };
}

String healthText(SyncthingSnapshot s) {
  final other = s.otherName ?? _sync.otherFallbackName;
  return switch (s.health) {
    SyncHealth.upToDate => '$other connected · up to date',
    SyncHealth.syncing => 'Syncing with $other…',
    SyncHealth.offline => '$other isn’t connected',
    SyncHealth.notRunning => 'Syncthing isn’t running',
    SyncHealth.problem => s.message ?? 'Syncthing needs a look',
    SyncHealth.notSetUp => 'Not set up',
  };
}

// ------------------------------------------------------------ The cloud

/// The cloud in Home's top bar; shows nothing until Syncthing is set up.
class SyncStatusButton extends StatelessWidget {
  const SyncStatusButton({super.key, this.color, this.shadows});

  final Color? color;
  final List<Shadow>? shadows;

  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<SyncthingSnapshot>(
        valueListenable: _sync.status,
        builder: (context, s, _) {
          if (s.health == SyncHealth.notSetUp) return const SizedBox.shrink();
          return IconButton(
            color: color,
            tooltip: 'Sync · ${healthText(s)}',
            onPressed: () => showSyncSheet(context),
            icon: Badge(
              smallSize: 9,
              backgroundColor: healthColor(context, s.health),
              child: Icon(Icons.cloud_outlined, shadows: shadows),
            ),
          );
        },
      );
}

Future<void> showSyncSheet(BuildContext context) {
  unawaited(_sync.refresh());
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => const _SyncSheet(),
  );
}

String get _thisName => _sync.thisDeviceKind == 'phone' ? 'phone' : 'PC';
IconData get _thisIcon => _sync.thisDeviceKind == 'phone'
    ? Icons.smartphone_rounded
    : Icons.computer_rounded;
IconData get _otherIcon => _sync.thisDeviceKind == 'phone'
    ? Icons.computer_rounded
    : Icons.smartphone_rounded;

class _SyncSheet extends StatefulWidget {
  const _SyncSheet();

  @override
  State<_SyncSheet> createState() => _SyncSheetState();
}

enum _Sending { idle, sending, done, failed }

class _SyncSheetState extends State<_SyncSheet> {
  _Sending _sending = _Sending.idle;
  Timer? _watch;

  @override
  void dispose() {
    _watch?.cancel();
    super.dispose();
  }

  /// Sync now: spins until the other device has everything (30 s at most)
  Future<void> _syncNow() async {
    setState(() => _sending = _Sending.sending);
    final sent = await _sync.rescan();
    if (!mounted) return;
    if (!sent) {
      setState(() => _sending = _Sending.failed);
      _settle();
      return;
    }
    final started = DateTime.now();
    _watch?.cancel();
    _watch = Timer.periodic(const Duration(seconds: 1), (t) async {
      await _sync.refresh();
      if (!mounted) return t.cancel();
      final s = _sync.status.value;
      final done = s.health == SyncHealth.upToDate;
      final late = DateTime.now().difference(started).inSeconds >= 30;
      if (done || late || s.health == SyncHealth.offline) {
        t.cancel();
        setState(() => _sending = done ? _Sending.done : _Sending.failed);
        _settle();
      }
    });
  }

  void _settle() => Future.delayed(const Duration(seconds: 2), () {
        if (mounted) setState(() => _sending = _Sending.idle);
      });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ok = Icon(Icons.check_rounded, color: _okColor(context));
    return SafeArea(
      child: ValueListenableBuilder<SyncthingSnapshot>(
        valueListenable: _sync.status,
        builder: (context, s, _) {
          final other = s.otherName ?? _sync.otherFallbackName;
          final running = s.health != SyncHealth.notRunning &&
              s.health != SyncHealth.notSetUp;
          final folder = s.folder;
          final writer = s.writer;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                child: Text('Sync', style: theme.textTheme.headlineSmall),
              ),
              _SheetRow(
                icon: _thisIcon,
                title: 'Syncthing on this $_thisName',
                subtitle: running ? 'Running' : 'Not running',
                trailing: running
                    ? ok
                    : Icon(Icons.error_outline_rounded,
                        color: theme.colorScheme.error),
              ),
              if (running)
                _SheetRow(
                  icon: _otherIcon,
                  title: other,
                  subtitle: s.otherConnected
                      ? 'Connected · seen ${agoText(s.checked)}'
                      : 'Not connected',
                  trailing: s.otherConnected ? ok : null,
                ),
              if (folder != null)
                _SheetRow(
                  icon: Icons.folder_outlined,
                  title: 'Daily You folder',
                  subtitle: folder.upToDate
                      ? 'Up to date · ${folder.globalFiles} files'
                      : '${folder.state == 'scanning' ? 'Scanning' : 'Getting'} '
                          '${folder.needFiles} ${folder.needFiles == 1 ? 'file' : 'files'}',
                  trailing: folder.upToDate ? ok : null,
                ),
              if (s.otherConnected && s.otherCompletion != null)
                _SheetRow(
                  icon: Icons.sync_rounded,
                  spinning: _sending == _Sending.sending,
                  title: '$other has your changes',
                  subtitle: '${s.otherCompletion!.round()}%'
                      '${s.lastSent != null ? ' · last sent ${agoText(s.lastSent)}' : ''}',
                ),
              if (_sync.editingLock)
                _SheetRow(
                  icon: Icons.edit_outlined,
                  title: 'Writing now',
                  subtitle: writer != null && writer.fresh
                      ? other
                      : 'Only this $_thisName',
                ),
              if (s.health == SyncHealth.problem && s.message != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 4, 24, 4),
                  child: Text(s.message!,
                      style: TextStyle(color: theme.colorScheme.error)),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: running && _sending == _Sending.idle
                            ? _syncNow
                            : null,
                        icon: switch (_sending) {
                          _Sending.sending => const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2)),
                          _Sending.done => const Icon(Icons.check_rounded),
                          _Sending.failed =>
                            const Icon(Icons.error_outline_rounded),
                          _Sending.idle => const Icon(Icons.sync_rounded),
                        },
                        label: Text(switch (_sending) {
                          _Sending.sending => 'Syncing…',
                          _Sending.done => 'Synced',
                          _Sending.failed => s.health == SyncHealth.offline
                              ? '$other offline'
                              : 'Not finished',
                          _Sending.idle => 'Sync now',
                        }),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => openSyncthing(),
                        child: const Text('Open Syncthing'),
                      ),
                    ),
                  ],
                ),
              ),
              if (s.health == SyncHealth.offline)
                ValueListenableBuilder<bool>(
                  valueListenable: _sync.offlineHidden,
                  builder: (context, hidden, _) => hidden
                      ? const SizedBox.shrink()
                      : TextButton(
                          onPressed: () => _sync.offlineHidden.value = true,
                          child: Text('Hide the warning until $other connects'),
                        ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _SheetRow extends StatelessWidget {
  const _SheetRow(
      {required this.icon,
      required this.title,
      required this.subtitle,
      this.trailing,
      this.spinning = false});

  final bool spinning;
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 24),
        leading: spinning ? _Spinning(child: Icon(icon)) : Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: trailing,
      );
}

const _syncthingChannel = MethodChannel('daily_you/syncthing');

/// The Syncthing app on the phone; its web page on the PC (or when no
/// Syncthing app is found).
Future<void> openSyncthing() async {
  if (Platform.isAndroid) {
    try {
      if (await _syncthingChannel.invokeMethod<bool>('openApp') == true) {
        return;
      }
    } catch (_) {}
  }
  var address = _sync.address.trim();
  if (address.isEmpty) address = '127.0.0.1:8384';
  final uri = Uri.parse(address.startsWith('http')
      ? address
      : '${_sync.thisDeviceKind == 'phone' ? 'https' : 'http'}://$address');
  if (!SyncthingClient.isLoopback(uri.host)) return;
  await launchUrl(uri, mode: LaunchMode.externalApplication);
}

// ------------------------------------------------------------- Banners

/// Under Home's top bar: read only, or the other device isn't connected.
class SyncBanners extends StatelessWidget {
  const SyncBanners({super.key});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<String?>(
        valueListenable: _sync.readOnly,
        builder: (context, reader, _) {
          if (reader != null) {
            return _Banner(
              icon: Icons.lock_outline_rounded,
              text: 'Read only · $reader is writing',
              action: 'Take over',
              onAction: () => _sync.takeOver(),
            );
          }
          return ValueListenableBuilder<SyncthingSnapshot>(
            valueListenable: _sync.status,
            builder: (context, s, _) => ValueListenableBuilder<bool>(
              valueListenable: _sync.offlineHidden,
              builder: (context, hidden, _) {
                if (s.health != SyncHealth.offline || hidden) {
                  return const SizedBox.shrink();
                }
                final other = s.otherName ?? _sync.otherFallbackName;
                return _Banner(
                  icon: Icons.warning_amber_rounded,
                  iconColor: Theme.of(context).colorScheme.error,
                  text: '$other isn’t connected. Changes made on both may '
                      'clash.',
                  action: 'Details',
                  onAction: () => showSyncSheet(context),
                );
              },
            ),
          );
        },
      );
}

class _Banner extends StatelessWidget {
  const _Banner(
      {required this.icon,
      required this.text,
      required this.action,
      required this.onAction,
      this.iconColor});

  final IconData icon;
  final Color? iconColor;
  final String text;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Material(
        color: cs.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 4, 4, 4),
          child: Row(
            children: [
              Icon(icon, size: 20, color: iconColor ?? cs.primary),
              const SizedBox(width: 10),
              Expanded(
                  child: Text(text,
                      style: Theme.of(context).textTheme.bodyMedium)),
              TextButton(onPressed: onAction, child: Text(action)),
            ],
          ),
        ),
      ),
    );
  }
}

// --------------------------------------------------------------- Prompts

/// Shows the Syncthing dialogs and the merge message over Home.
class SyncthingGate extends StatefulWidget {
  const SyncthingGate({super.key, required this.child});
  final Widget child;

  @override
  State<SyncthingGate> createState() => _SyncthingGateState();
}

class _SyncthingGateState extends State<SyncthingGate> {
  bool _showing = false;

  @override
  void initState() {
    super.initState();
    _sync.prompt.addListener(_onPrompt);
    AutoMerge.last.addListener(_onMerged);
    SyncthingSync.instance.start();
  }

  @override
  void dispose() {
    _sync.prompt.removeListener(_onPrompt);
    AutoMerge.last.removeListener(_onMerged);
    super.dispose();
  }

  Future<void> _onPrompt() async {
    final p = _sync.prompt.value;
    if (p == null || !mounted || _showing) return;
    _showing = true;
    try {
      switch (p.$1) {
        case SyncPrompt.waitForOther:
          await showAppDialog<void>(
              context: context,
              barrierDismissible: false,
              builder: (_) => const WaitForSyncDialog());
        case SyncPrompt.lockedByOther:
          await showLockDialog(context);
        case SyncPrompt.takenOver:
          // The read-only banner already says so (feedback on 86)
          break;
      }
    } finally {
      _showing = false;
    }
  }

  void _onMerged() {
    final result = AutoMerge.last.value;
    if (result == null || !mounted) return;
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 8),
      content: Text(result.message),
      action: result.toReview > 0
          ? SnackBarAction(
              label: 'Review',
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => const SyncCopiesPage())))
          : null,
    ));
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// "Getting changes from your PC": waits until Syncthing has them, then
/// loads the newer journal. Write anyway skips; gives up after 30 s.
class WaitForSyncDialog extends StatefulWidget {
  const WaitForSyncDialog({super.key});

  @override
  State<WaitForSyncDialog> createState() => _WaitForSyncDialogState();
}

class _WaitForSyncDialogState extends State<WaitForSyncDialog> {
  static const giveUpAfter = Duration(seconds: 30);

  Timer? _timer;
  final _started = DateTime.now();
  int? _firstBytes;
  SyncthingFolderStatus? _status;
  bool _finishing = false;

  @override
  void initState() {
    super.initState();
    _tick();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _tick() async {
    if (_finishing) return;
    final s = await _sync.folderStatus();
    if (!mounted) return;
    setState(() {
      _status = s;
      if (s != null && s.needBytes > 0) _firstBytes ??= s.needBytes;
    });
    final done = s == null || (s.needFiles == 0 && s.state != 'syncing');
    final late = DateTime.now().difference(_started) > giveUpAfter;
    if (done || late) await _finish(timedOut: !done);
  }

  Future<void> _finish({bool timedOut = false}) async {
    if (_finishing) return;
    _finishing = true;
    _timer?.cancel();
    if (!timedOut) await AppDatabase.instance.pullIfExternalChanged();
    if (!mounted) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    Navigator.of(context).pop();
    if (timedOut) {
      messenger?.showSnackBar(const SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text('Stopped waiting. The rest will come in when Syncthing '
            'finishes.'),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = _status;
    final first = _firstBytes;
    final progress = s == null || first == null || first == 0
        ? null
        : (1 - s.needBytes / first).clamp(0.0, 1.0);
    final other = _sync.otherName;
    return AlertDialog(
      icon: Icon(Icons.sync_rounded, color: theme.colorScheme.primary),
      title: Text('Getting changes from $other'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$other has newer changes. You can write as soon as they’re '
              'in. This usually takes a few seconds.'),
          const SizedBox(height: 16),
          LinearProgressIndicator(
              value: progress, borderRadius: BorderRadius.circular(3)),
          const SizedBox(height: 8),
          Text(
            s == null
                ? 'Checking…'
                : '${progress == null ? '' : '${(progress * 100).round()}% · '}'
                    '${s.needFiles} ${s.needFiles == 1 ? 'file' : 'files'} to go',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            _finishing = true;
            _timer?.cancel();
            Navigator.of(context).pop();
          },
          child: const Text('Write anyway'),
        ),
      ],
    );
  }
}

/// "PC is writing": Read only or Take over (the default).
Future<bool> showLockDialog(BuildContext context) async {
  final other = _sync.otherName;
  final writer = _sync.status.value.writer;
  final take = await showAppDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: const Icon(Icons.lock_outline_rounded),
      title: Text('$other is writing'),
      content: Text('Daily You is open on $other'
          '${writer != null ? ' (active ${agoText(writer.time)})' : ''}. '
          'Writing on both at once can clash.'),
      actions: [
        TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Read only')),
        FilledButton(
            autofocus: true,
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Take over')),
      ],
    ),
  );
  if (take == true) {
    await _sync.takeOver();
    return true;
  }
  _sync.stayReadOnly();
  return false;
}

/// Before an editor opens: true when this device may write.
Future<bool> ensureCanWrite(BuildContext context) async {
  if (_sync.readOnly.value == null) return true;
  return showLockDialog(context);
}

/// Turns its icon while Sync now runs.
class _Spinning extends StatefulWidget {
  const _Spinning({required this.child});
  final Widget child;

  @override
  State<_Spinning> createState() => _SpinningState();
}

class _SpinningState extends State<_Spinning>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1100))
    ..repeat();

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      RotationTransition(turns: ReverseAnimation(_turn), child: widget.child);
}
