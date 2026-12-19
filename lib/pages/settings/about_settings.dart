// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

import 'package:daily_you/fork/windows_shell.dart';
import 'package:daily_you/config_provider.dart';
import 'package:daily_you/device_info_service.dart';
import 'package:daily_you/fork/about_popups.dart';
import 'package:daily_you/theme_mode_provider.dart';
import 'package:daily_you/widgets/app_dialog.dart';
import 'package:daily_you/widgets/settings_icon_action.dart';
import 'package:daily_you/widgets/settings_group.dart';
import 'package:material_ui/material_ui.dart';
import 'package:daily_you/l10n/generated/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutSettings extends StatefulWidget {
  const AboutSettings({super.key});

  @override
  State<AboutSettings> createState() => _AboutSettingsState();
}

class _AboutSettingsState extends State<AboutSettings> {
  final Color pinkAccentColor = const Color(0xffff00d5);
  int versionTapCount = 0;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final configProvider = Provider.of<ConfigProvider>(context);
    final themeProvider = Provider.of<ThemeModeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.settingsAboutTitle),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.only(top: 8, bottom: 8),
        children: [
          SettingsGroup(children: [
            GestureDetector(
              child: SettingsIconAction(
                  title: AppLocalizations.of(context)!.settingsVersion,
                  leading: Icons.info_outline_rounded,
                  // The Windows build says which APK it matches; What's new
                  // is phone only (Windows 3)
                  hint: WinShell.versionLabel.isNotEmpty
                      ? WinShell.versionLabel
                      : DeviceInfoService().appInfo?.version ?? "0.0.0",
                  icon: WinShell.isWindows
                      ? const Icon(null)
                      : Icon(Icons.chevron_right_rounded),
                  onPressed: () {
                    if (!WinShell.isWindows) AboutPopups.showWhatsNew(context);
                  }),
              onTap: () async {
                versionTapCount += 1;
                if (versionTapCount > 5) {
                  versionTapCount = 0;

                  await configProvider.set(Settings.followSystemColor, false);

                  themeProvider.accentColor = pinkAccentColor;
                  themeProvider.updateAccentColor();

                  if (!context.mounted) return;
                  await showAppDialog(
                    context: context,
                    builder: (BuildContext context) {
                      return AlertDialog(
                        title: Center(
                            child: Text(AppLocalizations.of(context)!
                                .settingsMadeWithLove)),
                      );
                    },
                  );
                }
              },
            ),
            // Fork credits (3.7.0.82)
            SettingsIconAction(
                title: "Daily You Dev Fork",
                leading: Icons.call_split_rounded,
                hint: "ardent.pessimist",
                icon: Icon(Icons.open_in_new_rounded),
                onPressed: () async {
                  await launchUrl(
                      Uri.https("github.com", "/ardentpessimist21/Daily_You"),
                      mode: LaunchMode.externalApplication);
                }),
            if (!WinShell.isWindows)
            SettingsIconAction(
                title: "Tips and Tricks",
                leading: Icons.lightbulb_outline_rounded,
                hint: "Things that are easy to miss",
                icon: Icon(Icons.chevron_right_rounded),
                onPressed: () => AboutPopups.showTips(context)),
            SettingsIconAction(
                title: "Special Thanks",
                leading: Icons.favorite_rounded,
                hint: "hanah.chan",
                icon: const Icon(null),
                onPressed: () {}),
          ]),
          SettingsGroup(children: [
            SettingsIconAction(
                title: AppLocalizations.of(context)!.settingsSourceCode,
                leading: Icons.code_rounded,
                hint: "github.com/Demizo/Daily_You",
                icon: Icon(Icons.open_in_new_rounded),
                onPressed: () async {
                  await launchUrl(Uri.https("github.com", "/Demizo/Daily_You"),
                      mode: LaunchMode.externalApplication);
                }),
            SettingsIconAction(
                title: AppLocalizations.of(context)!.settingsLicense,
                leading: Icons.gavel_rounded,
                hint: AppLocalizations.of(context)!.licenseGPLv3,
                icon: Icon(Icons.open_in_new_rounded),
                onPressed: () async {
                  await launchUrl(
                      Uri(
                          scheme: "https",
                          host: "github.com",
                          path: "/Demizo/Daily_You",
                          fragment: "license"),
                      mode: LaunchMode.externalApplication);
                }),
            SettingsIconAction(
                title: AppLocalizations.of(context)!.settingsOpenSourceLicenses,
                leading: Icons.description_outlined,
                icon: Icon(Icons.chevron_right_rounded),
                onPressed: () async {
                  await Navigator.of(context).push(MaterialPageRoute(
                      builder: (context) => LicensePage(
                            applicationName:
                                AppLocalizations.of(context)!.appTitle,
                            applicationVersion:
                                DeviceInfoService().appInfo?.version,
                          )));
                }),
          ]),
          SettingsGroup(children: [
            SettingsIconAction(
                title: AppLocalizations.of(context)!.errorReport,
                leading: Icons.bug_report_outlined,
                hint: "github.com/ardentpessimist21/Daily_You/issues",
                icon: Icon(Icons.open_in_new_rounded),
                onPressed: () async {
                  await launchUrl(
                      Uri.https(
                          "github.com", "/ardentpessimist21/Daily_You/issues"),
                      mode: LaunchMode.externalApplication);
                }),
          ]),
        ],
      ),
    );
  }
}
