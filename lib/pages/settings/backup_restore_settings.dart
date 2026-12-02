// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

import 'dart:io';

import 'package:daily_you/database/app_database.dart';
import 'package:daily_you/fork/sync_copies.dart';
import 'package:daily_you/fork/sync_copies_page.dart';
import 'package:daily_you/config_provider.dart';
import 'package:daily_you/device_info_service.dart';
import 'package:daily_you/main.dart';
import 'package:daily_you/notification_manager.dart';
import 'package:daily_you/storage/storage_picker.dart';
import 'package:daily_you/time_manager.dart';
import 'package:daily_you/utils/auto_backup_schedule.dart';
import 'package:daily_you/utils/backup_restore_utils.dart';
import 'package:daily_you/utils/imports/import_registry.dart';
import 'package:daily_you/utils/export_utils.dart';
import 'package:daily_you/utils/imports/import_helpers.dart';
import 'package:daily_you/utils/password_store.dart';
import 'package:daily_you/widgets/app_dialog.dart';
import 'package:daily_you/widgets/auth_popup.dart';
import 'package:daily_you/widgets/auto_backup_settings_dialog.dart';
import 'package:daily_you/widgets/failure_dialog.dart';
import 'package:daily_you/widgets/settings_icon_action.dart';
import 'package:daily_you/widgets/settings_toggle.dart';
import 'package:daily_you/widgets/settings_group.dart';
import 'package:material_ui/material_ui.dart';
import 'package:daily_you/l10n/generated/app_localizations.dart';
import 'package:provider/provider.dart';

class BackupRestoreSettings extends StatefulWidget {
  const BackupRestoreSettings({super.key});

  @override
  State<BackupRestoreSettings> createState() => _BackupRestoreSettingsState();
}

class _BackupRestoreSettingsState extends State<BackupRestoreSettings> {
  @override
  void initState() {
    super.initState();
  }

  Future<void> _showImportSelectionPopup() async {
    ImportFormat? chosenFormat;
    await showAppDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(AppLocalizations.of(context)!.logFormatTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppLocalizations.of(context)!.logFormatDescription),
              Divider(),
              for (final option in ImportRegistry.instance.options)
                ListTile(
                    title: Text(option.name(AppLocalizations.of(context)!)),
                    onTap: () {
                      chosenFormat = option.format;
                      Navigator.of(context).pop();
                    }),
            ],
          ),
        );
      },
    );

    final format = chosenFormat;
    if (format == null) return;
    if (!mounted) return;

    ValueNotifier<String> statusNotifier = ValueNotifier<String>("");

    BackupRestoreUtils.showLoadingStatus(context, statusNotifier);

    ImportGuard.reset();
    final outcome =
        await ImportRegistry.instance.optionFor(format).run(context, (status) {
      statusNotifier.value = status;
    });

    if (!mounted) return;
    Navigator.of(context).pop();

    if (outcome.failed) {
      await showFailureDialog(context,
          description: AppLocalizations.of(context)!.importErrorDescription,
          error: outcome.error);
    } else if (ImportGuard.skippedFuture > 0) {
      // Update D: entries dated after today were left out
      final l10n = AppLocalizations.of(context)!;
      await showAppDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.importSkippedFutureTitle),
          content: Text(l10n.importSkippedFuture(ImportGuard.skippedFuture)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(MaterialLocalizations.of(context).okButtonLabel),
            ),
          ],
        ),
      );
    }
  }

  Future<void> _showExportSelectionPopup() async {
    ExportFormatOption? chosen;
    await showAppDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(AppLocalizations.of(context)!.logFormatTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppLocalizations.of(context)!
                  .settingsExportFormatDescription),
              Divider(),
              for (final option in ExportUtils.options)
                ListTile(
                    title: Text(option.name(AppLocalizations.of(context)!)),
                    onTap: () {
                      chosen = option;
                      Navigator.of(context).pop();
                    }),
            ],
          ),
        );
      },
    );

    final option = chosen;
    if (option == null) return;
    if (!mounted) return;

    ValueNotifier<String> statusNotifier = ValueNotifier<String>("");

    BackupRestoreUtils.showLoadingStatus(context, statusNotifier);

    final outcome = await ExportUtils.export(context, option, (status) {
      statusNotifier.value = status;
    });

    if (!mounted) return;
    Navigator.of(context).pop();

    if (outcome.failed) {
      await showFailureDialog(context,
          description: AppLocalizations.of(context)!.exportErrorDescription,
          error: outcome.error);
    }
  }

  Future<void> _backupData(BuildContext context) async {
    ValueNotifier<String> statusNotifier = ValueNotifier<String>("");

    BackupRestoreUtils.showLoadingStatus(context, statusNotifier);

    final outcome = await BackupRestoreUtils.backupToZip(context, (status) {
      statusNotifier.value = status;
    });

    if (!context.mounted) return;
    Navigator.of(context).pop();

    if (outcome.failed) {
      await showFailureDialog(context,
          description: AppLocalizations.of(context)!.backupErrorDescription,
          error: outcome.error);
    }
  }

  Future<void> _restoreData(BuildContext context) async {
    ValueNotifier<String> statusNotifier = ValueNotifier<String>("");

    BackupRestoreUtils.showLoadingStatus(context, statusNotifier);

    final outcome = await BackupRestoreUtils.restoreFromZip(context, (status) {
      statusNotifier.value = status;
    });

    if (!context.mounted) return;
    Navigator.of(context).pop();

    if (outcome.failed) {
      await showFailureDialog(context,
          description: AppLocalizations.of(context)!.restoreErrorDescription,
          error: outcome.error);
    }
  }

  Future<void> _showRestoreWarning() async {
    bool confirmed = false;
    await showAppDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(AppLocalizations.of(context)!.warningTitle),
          content: Text(
              AppLocalizations.of(context)!.settingsRestorePromptDescription),
          actions: [
            TextButton(
              child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
              onPressed: () async {
                Navigator.pop(context);
              },
            ),
            TextButton(
              child: Text(MaterialLocalizations.of(context).okButtonLabel),
              onPressed: () async {
                confirmed = true;
                Navigator.pop(context);
              },
            ),
          ],
        );
      },
    );
    if (confirmed) {
      if (!mounted) return;
      await _restoreData(context);
    }
  }

  String _lastBackupText(String lastBackup) {
    final time = DateTime.tryParse(lastBackup);
    if (time == null) {
      return AppLocalizations.of(context)!.settingsBackupNever;
    }
    return AppLocalizations.of(context)!
        .settingsBackupLast(_dateTimeText(time));
  }

  String _nextAutoBackupText(ConfigProvider configProvider) {
    // Date only since idle/charging-gated scheduling has no guaranteed time
    final next = nextAutoBackupTimeFromConfig(configProvider);
    return AppLocalizations.of(context)!
        .settingsAutoBackupNext(TimeManager.formatDate(next, context));
  }

  String _dateTimeText(DateTime time) =>
      "${TimeManager.formatDate(time, context)} "
      "${TimeManager.timeOfDayString(context, TimeOfDay.fromDateTime(time))}";

  Future<void> _showBackupPasswordDialog(String title) async {
    await showAppDialog(
        context: context,
        builder: (context) => AuthPopup(
              mode: AuthPopupMode.setPassword,
              title: title,
              showBiometrics: false,
              dismissable: true,
              store: const BackupPasswordStore(),
            ));
  }

  Future<void> _showAutoBackupSettings() async {
    await showAppDialog(
        context: context, builder: (context) => AutoBackupSettingsDialog());
    await armAutoBackupWork();
  }

  @override
  Widget build(BuildContext context) {
    final configProvider = Provider.of<ConfigProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.settingsBackupRestoreTitle),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.only(top: 8, bottom: 8),
        children: [
          // Sync copies (3.7.0.76), when the journal syncs or copies exist
          ValueListenableBuilder<List<SyncCopy>>(
            valueListenable: SyncCopies.all,
            builder: (context, copies, _) =>
                AppDatabase.instance.usingExternalLocation() ||
                        copies.isNotEmpty
                    ? const SettingsGroup(children: [SyncCopiesRow()])
                    : const SizedBox(),
          ),
          SettingsGroup(children: [
            SettingsIconAction(
                title: AppLocalizations.of(context)!.settingsRestore,
                leading: Icons.restore_rounded,
                icon: Icon(Icons.restore_rounded),
                onPressed: () async {
                  await _showRestoreWarning();
                }),
            SettingsIconAction(
                title: AppLocalizations.of(context)!.settingsBackup,
                leading: Icons.backup_outlined,
                hint: _lastBackupText(configProvider.get(Settings.lastBackup)),
                icon: Icon(Icons.backup_rounded),
                onPressed: () async {
                  await _backupData(context);
                }),
            SettingsIconAction(
                title: AppLocalizations.of(context)!.settingsBackupFolder,
                leading: Icons.folder_outlined,
                hint: configProvider.get(Settings.backupLocationUri).isEmpty
                    ? AppLocalizations.of(context)!.settingsBackupFolderUnset
                    : StoragePicker.displayName(
                        configProvider.get(Settings.backupLocationUri)),
                icon: Icon(Icons.folder_rounded),
                onPressed: () async {
                  await BackupRestoreUtils.pickBackupFolder();
                }),
            if (Platform.isAndroid)
              SettingsToggle(
                title: AppLocalizations.of(context)!.settingsAutoBackup,
                leading: Icons.schedule_rounded,
                hint: configProvider.get(Settings.autoBackupEnabled)
                    ? _nextAutoBackupText(configProvider)
                    : null,
                setting: Settings.autoBackupEnabled,
                secondaryIcon: configProvider.get(Settings.autoBackupEnabled)
                    ? Icon(Icons.edit_rounded)
                    : null,
                onSecondaryPressed: _showAutoBackupSettings,
                onChanged: (value) async {
                  if (value) {
                    if (!await NotificationManager.instance
                        .hasNotificationPermission()) {
                      return;
                    }
                    if (configProvider.get(Settings.autoBackupLocationUri) ==
                        '') {
                      final directory = await StoragePicker.pickDirectory();
                      if (directory == null) return;
                      await configProvider.set(
                          Settings.autoBackupLocationUri, directory.uri);
                    }
                    await configProvider.set(Settings.autoBackupEnabled, true);
                    await _showAutoBackupSettings();
                    return;
                  }
                  await configProvider.set(Settings.autoBackupEnabled, false);
                  await armAutoBackupWork();
                },
              ),
            SettingsToggle(
              title:
                  AppLocalizations.of(context)!.settingsBackupPasswordProtect,
              leading: Icons.lock_outline_rounded,
              setting: Settings.backupPasswordEnabled,
              secondaryIcon: configProvider.get(Settings.backupPasswordEnabled)
                  ? Icon(Icons.edit_rounded)
                  : null,
              onSecondaryPressed: () async => _showBackupPasswordDialog(
                  AppLocalizations.of(context)!.settingsSecurityChangePassword),
              onChanged: (DeviceInfoService().supportsSecureStorage ?? false)
                  ? (value) async {
                      if (value) {
                        await _showBackupPasswordDialog(
                            AppLocalizations.of(context)!
                                .settingsSecuritySetPassword);
                        await configProvider.set(Settings.backupPasswordEnabled,
                            BackupPasswordStore.password.isNotEmpty);
                      } else {
                        await configProvider.set(Settings.backupPassword, "");
                        await configProvider.set(
                            Settings.backupPasswordEnabled, false);
                      }
                    }
                  : null,
            ),
          ]),
          SettingsGroup(children: [
            SettingsIconAction(
                title:
                    AppLocalizations.of(context)!.settingsImportFromAnotherApp,
                leading: Icons.download_rounded,
                icon: Icon(Icons.download_rounded),
                onPressed: () async {
                  await _showImportSelectionPopup();
                }),
            SettingsIconAction(
                title:
                    AppLocalizations.of(context)!.settingsExportToAnotherFormat,
                leading: Icons.upload_rounded,
                icon: Icon(Icons.upload_rounded),
                onPressed: () async {
                  await _showExportSelectionPopup();
                }),
          ]),
        ],
      ),
    );
  }
}
