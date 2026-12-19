// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

// Settings › Sync (3.7.0.86): connect to this device's Syncthing and the
// safety switches.

import 'dart:async';

import 'package:daily_you/config_provider.dart';
import 'package:daily_you/fork/syncthing/sync_status_widgets.dart';
import 'package:daily_you/fork/syncthing/syncthing_client.dart';
import 'package:daily_you/fork/syncthing/syncthing_sync.dart';
import 'package:daily_you/widgets/app_dialog.dart';
import 'package:daily_you/widgets/settings_group.dart';
import 'package:daily_you/widgets/settings_toggle.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

SyncthingSync get _sync => SyncthingSync.instance;

class SyncthingSettingsPage extends StatefulWidget {
  const SyncthingSettingsPage({super.key});

  @override
  State<SyncthingSettingsPage> createState() => _SyncthingSettingsPageState();
}

class _SyncthingSettingsPageState extends State<SyncthingSettingsPage> {
  bool _testing = false;
  String? _testResult;

  ConfigProvider get _config => ConfigProvider.instance;

  @override
  void initState() {
    super.initState();
    unawaited(_sync.refresh());
  }

  String get _maskedKey {
    final key = _sync.apiKey.trim();
    if (key.isEmpty) return 'Not set';
    final tail = key.length <= 4 ? key : key.substring(key.length - 4);
    return '••••••••••••$tail';
  }

  Future<void> _saveKey(String key) async {
    await _config.set(Settings.syncthingApiKey, key.trim());
    await _sync.settingsChanged();
    if (mounted) setState(() => _testResult = null);
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim() ?? '';
    if (text.isEmpty || text.contains(RegExp(r'\s'))) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Copy the API key from Syncthing first')));
      return;
    }
    await _saveKey(text);
  }

  Future<String?> _ask(String title, String initial, {String? hint}) {
    final controller = TextEditingController(text: initial);
    return showAppDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          autocorrect: false,
          enableSuggestions: false,
          decoration: InputDecoration(hintText: hint),
          onSubmitted: (v) => Navigator.of(context).pop(v),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.of(context).pop(controller.text),
              child: const Text('Save')),
        ],
      ),
    );
  }

  Future<void> _editAddress() async {
    final value = await _ask('Address', _sync.address, hint: '127.0.0.1:8384');
    if (value == null) return;
    final trimmed = value.trim().isEmpty ? '127.0.0.1:8384' : value.trim();
    final host = Uri.tryParse(
            trimmed.startsWith('http') ? trimmed : 'http://$trimmed')
        ?.host;
    if (host == null || !SyncthingClient.isLoopback(host)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Only Syncthing on this device works: use '
              '127.0.0.1 and its port')));
      return;
    }
    await _config.set(Settings.syncthingAddress, trimmed);
    await _sync.settingsChanged();
    if (mounted) setState(() => _testResult = null);
  }

  Future<void> _editKey() async {
    final value = await _ask('API key', _sync.apiKey);
    if (value != null) await _saveKey(value);
  }

  Future<void> _chooseFolder() async {
    final folders = await _sync.folders();
    if (!mounted) return;
    if (folders.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Connect to Syncthing first')));
      return;
    }
    final chosen = _config.get(Settings.syncthingFolderId);
    final picked = await showAppDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Daily You folder'),
        children: [
          RadioGroup<String>(
            groupValue: chosen,
            onChanged: (v) => Navigator.of(context).pop(v),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const RadioListTile<String>(
                    value: '',
                    title: Text('Find it automatically'),
                    subtitle: Text('By the sync folder’s path')),
                for (final f in folders)
                  RadioListTile<String>(
                    value: f.id,
                    title: Text(f.label.isEmpty ? f.id : f.label),
                    subtitle: Text(f.path,
                        maxLines: 2, overflow: TextOverflow.ellipsis),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
    if (picked == null) return;
    await _config.set(Settings.syncthingFolderId, picked);
    await _sync.settingsChanged();
  }

  Future<void> _test() async {
    setState(() {
      _testing = true;
      _testResult = null;
    });
    final problem = await _sync.testConnection();
    if (!mounted) return;
    setState(() {
      _testing = false;
      _testResult = problem ?? 'Connected';
    });
  }

  Future<void> _toggle(Setting<bool> setting, bool value) async {
    await _config.set(setting, value);
    await _sync.settingsChanged();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Sync')),
      body: ValueListenableBuilder<SyncthingSnapshot>(
        valueListenable: _sync.status,
        builder: (context, s, _) {
          final other = s.otherName ?? _sync.otherFallbackName;
          return ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              if (s.health != SyncHealth.notSetUp)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: Material(
                    color: theme.colorScheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                                color: healthColor(context, s.health),
                                shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(healthText(s),
                                    style: theme.textTheme.titleSmall),
                                Text('Checked ${agoText(s.checked)}',
                                    style: theme.textTheme.bodySmall),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              SettingsGroup(title: 'Syncthing', children: [
                ListTile(
                  leading: const Icon(Icons.link_rounded),
                  title: const Text('Address'),
                  subtitle: Text(_sync.address),
                  onTap: _editAddress,
                ),
                ListTile(
                  leading: const Icon(Icons.key_rounded),
                  title: const Text('API key'),
                  subtitle: Text(_maskedKey),
                  onTap: _editKey,
                  trailing: OutlinedButton(
                      onPressed: _paste, child: const Text('Paste')),
                ),
                ListTile(
                  leading: const Icon(Icons.folder_outlined),
                  title: const Text('Daily You folder'),
                  subtitle: Text(s.folderLabel != null
                      ? 'Found · shared with $other'
                      : _config.get(Settings.syncthingFolderId).isNotEmpty
                          ? 'Chosen folder not found'
                          : 'Not found yet · tap to choose'),
                  onTap: _chooseFolder,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      OutlinedButton(
                        onPressed: _testing ? null : _test,
                        child: Text(_testing ? 'Testing…' : 'Test connection'),
                      ),
                      if (_testResult != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            _testResult == 'Connected'
                                ? 'Connected · ${healthText(s)}'
                                : _testResult!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: _testResult == 'Connected'
                                    ? healthColor(context, SyncHealth.upToDate)
                                    : theme.colorScheme.error),
                          ),
                        ),
                    ],
                  ),
                ),
              ]),
              SettingsGroup(title: 'Safety', children: [
                SettingsToggle(
                  title: 'Wait for sync when opening',
                  hint: 'Holds writing until $other’s changes are in',
                  setting: Settings.syncWaitOnOpen,
                  onChanged: (v) => _toggle(Settings.syncWaitOnOpen, v),
                ),
                SettingsToggle(
                  title: 'Send right after saving',
                  hint: 'Tells Syncthing to sync straight away',
                  setting: Settings.syncSendAfterSave,
                  onChanged: (v) => _toggle(Settings.syncSendAfterSave, v),
                ),
                SettingsToggle(
                  title: 'Editing lock',
                  hint: 'Warns you when $other is writing',
                  setting: Settings.syncEditingLock,
                  onChanged: (v) => _toggle(Settings.syncEditingLock, v),
                ),
                SettingsToggle(
                  title: 'Merge sync copies',
                  hint: 'Fixes clashes by itself. Same-entry edits go to '
                      'Sync copies',
                  setting: Settings.syncAutoMerge,
                  onChanged: (v) => _toggle(Settings.syncAutoMerge, v),
                ),
              ]),
              Padding(
                padding: const EdgeInsets.fromLTRB(32, 0, 32, 0),
                child: Text(
                  'The API key is in Syncthing › Settings › General. Daily '
                  'You only talks to Syncthing on this device.',
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
