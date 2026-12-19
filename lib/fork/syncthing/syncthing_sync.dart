// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

// Syncthing sync (3.7.0.86): sync status, waiting for the other device's
// changes on open, sending right after a save, and the editing lock. Works
// with the Syncthing already running on this device; nothing about how the
// journal is stored changes.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:daily_you/config_provider.dart';
import 'package:daily_you/database/app_database.dart';
import 'package:daily_you/fork/sync_copies.dart';
import 'package:daily_you/fork/syncthing/syncthing_client.dart';
import 'package:daily_you/storage/external_sync_settings.dart';
import 'package:daily_you/storage/sync_item.dart';
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:logging/logging.dart';

enum SyncHealth {
  /// No API key yet, or no sync folder: nothing is shown
  notSetUp,

  /// Syncthing doesn't answer on this device
  notRunning,

  /// The API key was refused, or the journal's folder isn't in Syncthing
  problem,

  /// The other device isn't connected
  offline,

  /// Syncthing is sending or receiving
  syncing,

  upToDate,
}

@immutable
class SyncthingSnapshot {
  const SyncthingSnapshot({
    this.health = SyncHealth.notSetUp,
    this.message,
    this.folderLabel,
    this.otherName,
    this.otherConnected = false,
    this.folder,
    this.otherCompletion,
    this.checked,
    this.lastSent,
    this.writer,
  });

  final SyncHealth health;

  /// Why it's a problem, for Settings
  final String? message;
  final String? folderLabel;
  final String? otherName;
  final bool otherConnected;
  final SyncthingFolderStatus? folder;

  /// How much of this device's changes the other device has, 0–100
  final double? otherCompletion;
  final DateTime? checked;
  final DateTime? lastSent;

  /// Who holds the editing lock: null when nobody else does
  final LockInfo? writer;
}

@immutable
class LockInfo {
  const LockInfo(this.device, this.name, this.time, this.session);

  /// "phone" or "pc"
  final String device;
  final String name;
  final DateTime time;
  final String session;

  static const fileName = 'daily_you.editing.json';

  /// A lock not refreshed for this long is ignored (app closed or crashed)
  static const expiresAfter = Duration(minutes: 3);
  static const refreshEvery = Duration(minutes: 1);

  bool get fresh => DateTime.now().difference(time) < expiresAfter;

  Map<String, Object> toJson() => {
        'device': device,
        'name': name,
        'time': time.millisecondsSinceEpoch,
        'session': session,
      };

  static LockInfo? parse(Uint8List? bytes) {
    if (bytes == null) return null;
    try {
      final json = jsonDecode(utf8.decode(bytes)) as Map;
      return LockInfo(
        json['device'] as String,
        (json['name'] as String?) ?? '',
        DateTime.fromMillisecondsSinceEpoch((json['time'] as num).toInt()),
        (json['session'] as String?) ?? '',
      );
    } catch (_) {
      return null;
    }
  }
}

/// What the screens are asked to show.
enum SyncPrompt { waitForOther, lockedByOther, takenOver }

class SyncthingSync with WidgetsBindingObserver {
  SyncthingSync._();
  static final SyncthingSync instance = SyncthingSync._();

  static final _logger = Logger('SyncthingSync');

  final ValueNotifier<SyncthingSnapshot> status =
      ValueNotifier(const SyncthingSnapshot());

  /// The other device's name while it holds the lock and this one reads
  final ValueNotifier<String?> readOnly = ValueNotifier(null);

  /// Asks Home to show a dialog
  final ValueNotifier<(SyncPrompt, int)?> prompt = ValueNotifier(null);
  int _promptCount = 0;

  /// Hidden from the offline banner until the other device connects again
  final ValueNotifier<bool> offlineHidden = ValueNotifier(false);

  final String _session =
      '${DateTime.now().microsecondsSinceEpoch}-${Random().nextInt(1 << 32)}';

  bool _started = false;
  bool _resumed = true;
  Timer? _poll;
  Timer? _heartbeat;
  SyncthingClient? _client;
  String? _clientKey;
  String? _myId;
  String? _folderId;
  String? _otherId;
  DateTime? _lastSent;
  DateTime? _lastWaitCheck;

  String get thisDeviceKind =>
      Platform.isAndroid || Platform.isIOS ? 'phone' : 'pc';

  String get otherFallbackName =>
      thisDeviceKind == 'phone' ? 'your PC' : 'your phone';

  String get otherName => status.value.otherName ?? otherFallbackName;

  // ------------------------------------------------------------ Settings

  ConfigProvider get _config => ConfigProvider.instance;

  String get address => _config.get(Settings.syncthingAddress);
  String get apiKey => _config.get(Settings.syncthingApiKey);
  bool get waitOnOpen => _config.get(Settings.syncWaitOnOpen);
  bool get sendAfterSave => _config.get(Settings.syncSendAfterSave);
  bool get editingLock => _config.get(Settings.syncEditingLock);
  bool get autoMerge => _config.get(Settings.syncAutoMerge);

  bool get _syncFolderOn =>
      ExternalSyncSettings.load().location(SyncItem.logs) != null;

  bool get configured => apiKey.trim().isNotEmpty && _syncFolderOn;

  SyncthingClient? get client {
    if (!configured) return null;
    final key = '$address|$apiKey';
    if (_client == null || _clientKey != key) {
      _client = SyncthingClient(address, apiKey.trim());
      _clientKey = key;
      _myId = null;
      _folderId = null;
      _otherId = null;
    }
    return _client;
  }

  /// The address and key changed in Settings
  Future<void> settingsChanged() async {
    _client = null;
    if (!editingLock) {
      readOnly.value = null;
      _setWriter(null);
    }
    await refresh();
    _updateHeartbeat();
  }

  // ------------------------------------------------------------ Lifecycle

  void start() {
    if (_started) return;
    _started = true;
    WidgetsBinding.instance.addObserver(this);
    _onResumed(first: true);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _onResumed();
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
        _resumed = false;
        _poll?.cancel();
        _heartbeat?.cancel();
        // Let go straight away, so the other device can write without
        // waiting for the lock to run out (feedback on 86)
        unawaited(_releaseLock());
      case AppLifecycleState.detached:
        unawaited(_releaseLock());
      case AppLifecycleState.inactive:
        break;
    }
  }

  void _onResumed({bool first = false}) {
    _resumed = true;
    _poll?.cancel();
    _poll = Timer.periodic(const Duration(seconds: 15), (_) => refresh());
    unawaited(() async {
      await refresh();
      await _checkLockOnOpen();
      await checkWaitOnOpen(force: first);
      _updateHeartbeat();
    }());
  }

  // --------------------------------------------------------------- Status

  Future<void> refresh() async {
    await _refreshSyncthing();
    await _checkWriter();
  }

  /// Notices the other device letting go (or taking the lock) between
  /// heartbeats, every time the status is checked.
  Future<void> _checkWriter() async {
    if (!editingLock || !_syncFolderOn) return;
    final lock = await _readLock();
    if (_otherHolds(lock)) {
      final shown = status.value.writer;
      if (shown == null ||
          shown.session != lock!.session ||
          shown.time != lock.time) {
        _setWriter(lock);
      }
      return;
    }
    if (status.value.writer != null) _setWriter(null);
    if (readOnly.value != null) {
      readOnly.value = null;
      if (_resumed) await _writeLock();
    }
  }

  Future<void> _refreshSyncthing() async {
    final c = client;
    if (c == null) {
      status.value = const SyncthingSnapshot();
      return;
    }
    try {
      _myId ??= await c.myId();
      final folders = await c.folders();
      SyncthingFolder? folder;
      final chosen = _config.get(Settings.syncthingFolderId);
      if (chosen.isNotEmpty) {
        folder = folders.where((f) => f.id == chosen).firstOrNull;
      }
      folder ??= matchFolder(folders,
          syncFolderPath(ExternalSyncSettings.load().location(SyncItem.logs)?.uri));
      if (folder == null) {
        _folderId = null;
        status.value = SyncthingSnapshot(
          health: SyncHealth.problem,
          message: 'The Daily You folder isn’t in Syncthing',
          checked: DateTime.now(),
          writer: status.value.writer,
        );
        return;
      }
      _folderId = folder.id;
      final others = folder.deviceIds.where((d) => d != _myId).toList();
      final devices = await c.devices();
      final connected = await c.connected();
      _otherId = others.where(connected.contains).firstOrNull ??
          others.firstOrNull;
      final other = devices.where((d) => d.id == _otherId).firstOrNull;
      final otherConnected = _otherId != null && connected.contains(_otherId);
      final folderStatus = await c.folderStatus(folder.id);
      double? completion;
      if (otherConnected) {
        try {
          completion = await c.completion(folder.id, _otherId!);
        } catch (_) {}
      }
      if (otherConnected && offlineHidden.value) offlineHidden.value = false;
      final health = !otherConnected
          ? SyncHealth.offline
          : folderStatus.upToDate && (completion ?? 100) >= 100
              ? SyncHealth.upToDate
              : SyncHealth.syncing;
      status.value = SyncthingSnapshot(
        health: health,
        folderLabel: folder.label.isEmpty ? folder.id : folder.label,
        otherName: (other?.name.isNotEmpty ?? false) ? other!.name : null,
        otherConnected: otherConnected,
        folder: folderStatus,
        otherCompletion: completion,
        checked: DateTime.now(),
        lastSent: _lastSent,
        writer: status.value.writer,
      );
    } on SyncthingUnauthorized {
      status.value = SyncthingSnapshot(
        health: SyncHealth.problem,
        message: 'Syncthing didn’t accept the API key',
        checked: DateTime.now(),
      );
    } catch (error) {
      status.value = SyncthingSnapshot(
        health: SyncHealth.notRunning,
        message: 'Syncthing isn’t running on this device',
        checked: DateTime.now(),
        writer: status.value.writer,
      );
      _logger.fine('Syncthing check failed: $error');
    }
  }

  /// For Settings › Sync › Test connection: what went wrong, or null.
  Future<String?> testConnection() async {
    await refresh();
    final s = status.value;
    return switch (s.health) {
      SyncHealth.notSetUp => _syncFolderOn
          ? 'Paste the API key first'
          : 'Turn on syncing to a folder in Settings › Storage first',
      SyncHealth.notRunning || SyncHealth.problem => s.message,
      _ => null,
    };
  }

  Future<List<SyncthingFolder>> folders() async {
    final c = client;
    if (c == null) return const [];
    try {
      return await c.folders();
    } catch (_) {
      return const [];
    }
  }

  // ------------------------------------------------------- Send after save

  /// The journal was just written to the sync folder: tell Syncthing.
  void afterWrite() {
    if (!sendAfterSave || client == null) return;
    EasyDebounce.debounce('syncthing-rescan', const Duration(seconds: 2),
        () => unawaited(rescan()));
  }

  Future<bool> rescan() async {
    final c = client;
    if (c == null) return false;
    try {
      if (_folderId == null) await refresh();
      final id = _folderId;
      if (id == null) return false;
      await c.rescan(id);
      _lastSent = DateTime.now();
      unawaited(Future.delayed(const Duration(seconds: 3), refresh));
      return true;
    } catch (error) {
      _logger.fine('Rescan failed: $error');
      return false;
    }
  }

  // ------------------------------------------------------- Wait on open

  /// Whether the other device has changes this one still needs.
  Future<bool> needsChanges() async {
    final c = client;
    final id = _folderId;
    if (c == null || id == null) return false;
    try {
      final s = await c.folderStatus(id);
      return s.needFiles > 0 || s.state == 'syncing';
    } catch (_) {
      return false;
    }
  }

  Future<SyncthingFolderStatus?> folderStatus() async {
    final c = client;
    final id = _folderId;
    if (c == null || id == null) return null;
    try {
      return await c.folderStatus(id);
    } catch (_) {
      return null;
    }
  }

  Future<void> checkWaitOnOpen({bool force = false}) async {
    if (!waitOnOpen || client == null) return;
    final now = DateTime.now();
    if (!force &&
        _lastWaitCheck != null &&
        now.difference(_lastWaitCheck!) < const Duration(seconds: 20)) {
      return;
    }
    _lastWaitCheck = now;
    if (!status.value.otherConnected) return;
    if (await needsChanges()) _ask(SyncPrompt.waitForOther);
  }

  void _ask(SyncPrompt p) => prompt.value = (p, ++_promptCount);

  // ----------------------------------------------------------- The lock

  Future<LockInfo?> _readLock() async {
    final store = AppDatabase.instance.externalStore;
    if (store == null) return null;
    try {
      if (!await store.exists(LockInfo.fileName)) return null;
      return LockInfo.parse(await store.read(LockInfo.fileName));
    } catch (_) {
      return null;
    }
  }

  bool _isMine(LockInfo lock) => lock.session == _session;

  bool _otherHolds(LockInfo? lock) =>
      lock != null &&
      !_isMine(lock) &&
      lock.device != thisDeviceKind &&
      lock.fresh;

  Future<void> _writeLock() async {
    final store = AppDatabase.instance.externalStore;
    if (store == null) return;
    final lock = LockInfo(thisDeviceKind,
        thisDeviceKind == 'phone' ? 'Phone' : 'PC', DateTime.now(), _session);
    try {
      await store.write(
          LockInfo.fileName, Uint8List.fromList(utf8.encode(jsonEncode(lock))));
      afterWrite();
    } catch (error) {
      _logger.fine('Could not write the editing lock: $error');
    }
  }

  Future<void> _releaseLock() async {
    if (!editingLock) return;
    final store = AppDatabase.instance.externalStore;
    if (store == null) return;
    final lock = await _readLock();
    if (lock != null && _isMine(lock)) {
      try {
        await store.delete(LockInfo.fileName);
        if (sendAfterSave) unawaited(rescan());
      } catch (_) {}
    }
  }

  void _setWriter(LockInfo? lock) {
    final s = status.value;
    status.value = SyncthingSnapshot(
      health: s.health,
      message: s.message,
      folderLabel: s.folderLabel,
      otherName: s.otherName,
      otherConnected: s.otherConnected,
      folder: s.folder,
      otherCompletion: s.otherCompletion,
      checked: s.checked,
      lastSent: s.lastSent,
      writer: lock,
    );
  }

  Future<void> _checkLockOnOpen() async {
    if (!editingLock || !_syncFolderOn) {
      readOnly.value = null;
      return;
    }
    final lock = await _readLock();
    if (_otherHolds(lock)) {
      _setWriter(lock);
      if (readOnly.value == null) _ask(SyncPrompt.lockedByOther);
      return;
    }
    _setWriter(null);
    readOnly.value = null;
    await _writeLock();
  }

  void _updateHeartbeat() {
    _heartbeat?.cancel();
    if (!_resumed || !editingLock || !_syncFolderOn) return;
    _heartbeat = Timer.periodic(LockInfo.refreshEvery, (_) => _beat());
  }

  Future<void> _beat() async {
    final lock = await _readLock();
    if (readOnly.value != null) {
      // Reading: the other device may have let go
      if (!_otherHolds(lock)) {
        readOnly.value = null;
        _setWriter(null);
        await _writeLock();
      }
      return;
    }
    if (_otherHolds(lock) &&
        lock!.time.isAfter(DateTime.now().subtract(LockInfo.expiresAfter))) {
      // The other device took over: step back
      _setWriter(lock);
      readOnly.value = otherName;
      await AppDatabase.instance.writeExternalDatabaseNow();
      _ask(SyncPrompt.takenOver);
      return;
    }
    await _writeLock();
  }

  /// Read only: this device leaves the journal to the other one.
  void stayReadOnly() {
    readOnly.value = otherName;
  }

  /// Take over: this device writes now; the other one steps back.
  Future<void> takeOver() async {
    readOnly.value = null;
    _setWriter(null);
    await _writeLock();
    await rescan();
    _updateHeartbeat();
    await checkWaitOnOpen(force: true);
  }

  /// Lock files Syncthing kept twice; they hold nothing worth reviewing.
  static bool isLockClash(String name) =>
      name.startsWith('daily_you.editing.sync-conflict-');

  // ------------------------------------------------------------ Testing

  @visibleForTesting
  void debugSetSnapshot(SyncthingSnapshot s) => status.value = s;
}

/// Short "just now / 3 min ago" text.
String agoText(DateTime? time) {
  if (time == null) return 'never';
  final d = DateTime.now().difference(time);
  if (d.inSeconds < 45) return 'just now';
  if (d.inMinutes < 60) return '${max(1, d.inMinutes)} min ago';
  if (d.inHours < 24) return '${d.inHours} h ago';
  return '${d.inDays} d ago';
}

/// Keeps a CopyDevice referenced for merge messages.
String copyOwner(CopyDevice device) => switch (device) {
      CopyDevice.pc => 'your PC’s copy',
      CopyDevice.phone => 'your phone’s copy',
      CopyDevice.other => 'a sync copy',
    };
