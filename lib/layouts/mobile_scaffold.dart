// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

import 'dart:async';
import 'package:daily_you/fork/sync_copies_page.dart';
import 'package:daily_you/fork/windows_input.dart';
import 'package:daily_you/fork/windows_shell.dart';
import 'package:daily_you/fork/sync_watch.dart';
import 'package:daily_you/fork/syncthing/sync_status_widgets.dart';
import 'dart:io';

import 'package:daily_you/widgets/vertical_calendar.dart';
import 'package:daily_you/config_provider.dart';
import 'package:daily_you/fork/flashback_styles.dart';
import 'package:daily_you/fork/home_greeting.dart';
import 'package:daily_you/fork/profile_header.dart';
import 'package:daily_you/layouts/fast_page_view_scroll_physics.dart';
import 'package:daily_you/pages/settings/notification_settings.dart';
import 'package:daily_you/widgets/app_dialog.dart';
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:daily_you/l10n/generated/app_localizations.dart';
import 'package:daily_you/pages/statistics_page.dart';
import 'package:daily_you/pages/gallery_page.dart';
import 'package:daily_you/pages/home_page.dart';
import 'package:provider/provider.dart';

import '../pages/settings_page.dart';

class MobileScaffold extends StatefulWidget {
  const MobileScaffold({super.key});

  static _MobileScaffoldState? _shown;

  /// Switches to the Home tab without an animation, e.g. when something is
  /// shared into the app from Gallery or Statistics (3.7.0.42), so leaving
  /// the shared entry ends on the calendar.
  static void showHome() => _shown?._showHomeNow();

  /// Switches to a tab, e.g. Gallery from the header's Logs (3.7.0.81).
  static void showTab(int index) => _shown?._showTab(index);

  /// Settings, for the profile header's gear (3.7.0.80).
  static void openSettings() => _shown?._navigateToSettings();

  /// The "reminders are off" bell, when it should show (3.7.0.80).
  static Widget? notificationButton({Color? color}) {
    final state = _shown;
    if (state == null ||
        !state._shouldShowNotificationButton(ConfigProvider.instance)) {
      return null;
    }
    return IconButton(
      color: color,
      icon: const Icon(Icons.notifications_off_rounded),
      onPressed: state._showNotificationOnboardingPopup,
    );
  }

  /// The tab on screen (0 Home, 1 Gallery, 2 Statistics), for pages that
  /// react to being shown, like the Statistics tap hint (3.7.0.48).
  static final ValueNotifier<int> tab = ValueNotifier(0);

  @override
  State<MobileScaffold> createState() => _MobileScaffoldState();
}

class _MobileScaffoldState extends State<MobileScaffold> {
  int currentIndex = 0;
  late final PageController _pageController;
  final List<bool> _isScrolled = [false, false, false];

  late final List<ScrollController> _scrollControllers;

  final List<Widget> pages = [
    const HomePage(),
    const GalleryPage(),
    const StatsPage(),
  ];

  void _showTab(int index) {
    if (!mounted || currentIndex == index) return;
    EasyDebounce.cancel("page-change");
    setState(() => currentIndex = index);
    if (_pageController.hasClients) {
      _pageController.animateToPage(index,
          duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    }
  }

  void _showHomeNow() {
    if (!mounted || currentIndex == 0) return;
    EasyDebounce.cancel("page-change");
    setState(() => currentIndex = 0);
    if (_pageController.hasClients) _pageController.jumpToPage(0);
  }

  @override
  void initState() {
    super.initState();
    MobileScaffold._shown = this;
    _pageController = PageController(initialPage: currentIndex);
    WinHooks.showTab = _showTab;
    WinHooks.openSettings = () => unawaited(_navigateToSettings());
    WinHooks.rootBack = _windowsRootBack;
    _scrollControllers = List.generate(pages.length, (_) => ScrollController());
    for (int i = 0; i < _scrollControllers.length; i++) {
      final pageIndex = i;
      _scrollControllers[i].addListener(() {
        _updateScrolledFromController(pageIndex);
      });
    }
  }

  @override
  void dispose() {
    if (MobileScaffold._shown == this) MobileScaffold._shown = null;
    if (WinHooks.showTab == _showTab) {
      WinHooks.showTab = null;
      WinHooks.openSettings = null;
      WinHooks.rootBack = null;
    }
    _pageController.dispose();
    for (final c in _scrollControllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _updateScrolledFromController(int pageIndex) {
    final c = _scrollControllers[pageIndex];
    if (!c.hasClients || c.positions.length != 1) return;
    _updateScrolled(pageIndex, c.position.pixels > 0);
  }

  void _updateScrolled(int pageIndex, bool scrolled) {
    if (_isScrolled[pageIndex] == scrolled) return;
    if (pageIndex == currentIndex) {
      setState(() {
        _isScrolled[pageIndex] = scrolled;
      });
    } else {
      _isScrolled[pageIndex] = scrolled;
    }
  }

  void _switchPage(int newIndex) {
    final c = _scrollControllers[newIndex];
    if (c.hasClients && c.positions.length == 1) {
      _isScrolled[newIndex] = c.position.pixels > 0;
    }
    setState(() {
      currentIndex = newIndex;
    });
  }

  Widget _buildPageStack() {
    return IndexedStack(
      index: currentIndex,
      children: List.generate(pages.length, (i) {
        return PrimaryScrollController(
          controller: _scrollControllers[i],
          child: NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification.metrics.axis != Axis.vertical) {
                return false; // Don't interfere with horizontal scrollables.
              }
              // Home page (index 0) has an internal calendar scroll that should
              // not drive AppBar elevation.
              if (notification.depth == 0 && i != 0) {
                _updateScrolled(i, notification.metrics.pixels > 0);
              }
              return true; // Consume: prevent Scaffold observer interference.
            },
            child: pages[i],
          ),
        );
      }),
    );
  }

  bool _handleMobileScrollNotification(ScrollNotification notification) {
    // Ignore the home page
    if (currentIndex == 0) return false;

    if (notification.metrics.axis != Axis.vertical || notification.depth == 0) {
      return false;
    }
    _updateScrolled(currentIndex, notification.metrics.pixels > 0);
    return false;
  }

  void _showNotificationOnboardingPopup() {
    showAppDialog(
      context: context,
      builder: (BuildContext context) {
        final configProvider = Provider.of<ConfigProvider>(context);
        return AlertDialog(
          actions: [
            TextButton(
              onPressed: () async {
                await configProvider.set(
                    Settings.dismissedNotificationOnboarding, true);
                if (context.mounted) Navigator.of(context).pop();
              },
              child: Text(MaterialLocalizations.of(context).closeButtonLabel),
            ),
          ],
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            Center(
                child: Icon(
              Icons.notifications_on_rounded,
              color: Theme.of(context).colorScheme.onSurface,
              size: 40,
            )),
            const SizedBox(height: 12),
            Text(AppLocalizations.of(context)!.settingsDailyReminderOnboarding),
            const SizedBox(height: 8),
            Text(AppLocalizations.of(context)!
                .settingsNotificationsPermissionsPrompt),
            const Divider(),
            ...NotificationSettings.buildCoreReminderSettings(context),
            const Divider(),
            ...NotificationSettings.buildOnThisDaySettings(context),
          ]),
        );
      },
    );
  }

  Future<void> _navigateToSettings() async {
    await Navigator.of(context).push(MaterialPageRoute(
      allowSnapshotting: false,
      builder: (context) => const SettingsPage(),
    ));
  }

  bool _shouldShowNotificationButton(ConfigProvider configProvider) {
    return Platform.isAndroid &&
        !configProvider.get(Settings.dailyReminders) &&
        !configProvider.get(Settings.onThisDayNotifications) &&
        !configProvider.get(Settings.dismissedNotificationOnboarding);
  }

  Widget _buildNavItem(
    BuildContext context,
    ThemeData theme,
    int index,
    IconData icon,
    String label, {
    VoidCallback? onTap,
  }) {
    final isSelected = currentIndex == index;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 1),
      child: Material(
        color: isSelected
            ? theme.colorScheme.secondaryContainer
            : Colors.transparent,
        borderRadius: BorderRadius.circular(28),
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: onTap ?? () => _switchPage(index),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: isSelected
                      ? theme.colorScheme.onSecondaryContainer
                      : theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 12),
                Text(
                  label,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: isSelected
                        ? theme.colorScheme.onSecondaryContainer
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsItem(
    BuildContext context,
    ThemeData theme,
    AppLocalizations l10n, {
    bool closeDrawer = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 1),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(28),
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: () {
            if (closeDrawer) Navigator.of(context).pop();
            _navigateToSettings();
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                ReviewDot(
                  child: Icon(Icons.settings_rounded,
                      color: theme.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(width: 12),
                Text(
                  l10n.pageSettingsTitle,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSidebarContent(
    BuildContext context,
    ThemeData theme,
    AppLocalizations l10n, {
    bool closeDrawer = false,
  }) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(28, 16, 16, 10),
            child: Text(l10n.appTitle, style: theme.textTheme.headlineSmall),
          ),
          _buildNavItem(
            context,
            theme,
            0,
            Icons.home_rounded,
            l10n.pageHomeTitle,
            onTap: closeDrawer
                ? () {
                    Navigator.of(context).pop();
                    _switchPage(0);
                  }
                : null,
          ),
          _buildNavItem(
            context,
            theme,
            1,
            Icons.photo_library_rounded,
            l10n.pageGalleryTitle,
            onTap: closeDrawer
                ? () {
                    Navigator.of(context).pop();
                    _switchPage(1);
                  }
                : null,
          ),
          _buildNavItem(
            context,
            theme,
            2,
            Icons.auto_graph_rounded,
            l10n.pageStatisticsTitle,
            onTap: closeDrawer
                ? () {
                    Navigator.of(context).pop();
                    _switchPage(2);
                  }
                : null,
          ),
          const Spacer(),
          const Divider(indent: 16, endIndent: 16),
          _buildSettingsItem(context, theme, l10n, closeDrawer: closeDrawer),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildMobileLayout(
    BuildContext context,
    ConfigProvider configProvider,
    List<String> pageTitles,
    AppLocalizations l10n,
  ) {
    final theme = Theme.of(context);
    return NotificationListener<ScrollNotification>(
      onNotification: _handleMobileScrollNotification,
      child: SyncConflictNotice(
        child: SyncthingGate(
        child: Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          // Home draws its own top: the profile header (3.7.0.80)
          appBar: currentIndex == 0 && ProfileHeader.shown(context)
              ? null
              : AppBar(
                  title: _pageTitle(pageTitles),
                  bottom: const SyncLoadingLine(),
                  elevation: _isScrolled[currentIndex] ? 1 : 0,
                  scrolledUnderElevation: 1,
                  actions: [
                    if (currentIndex == 0) const SyncStatusButton(),
                    if (currentIndex == 0) const FlashbackIconButton(),
                    if (_shouldShowNotificationButton(configProvider))
                      IconButton(
                        icon: const Icon(Icons.notifications_off_rounded),
                        onPressed: _showNotificationOnboardingPopup,
                      ),
                    if (currentIndex == 1) const _GalleryViewToggle(),
                    IconButton(
                      icon:
                          const ReviewDot(child: Icon(Icons.settings_rounded)),
                      onPressed: _navigateToSettings,
                    ),
                  ],
                ),
          body: PageView(
            controller: _pageController,
            physics: const FastPageViewScrollPhysics(),
            onPageChanged: (index) {
              FocusManager.instance.primaryFocus?.unfocus();
              EasyDebounce.debounce(
                  "page-change",
                  const Duration(milliseconds: 150),
                  () => setState(() {
                        currentIndex = index;
                      }));
            },
            children: pages,
          ),
          bottomNavigationBar: NavigationBar(
            height: 65,
            labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
            elevation: 1,
            selectedIndex: currentIndex,
            onDestinationSelected: (index) {
              // Tapping Home again centres the current month (3.7.0.40);
              // already there, it opens the profile header (3.7.0.80)
              if (index == 0 &&
                  currentIndex == 0 &&
                  !ProfileHeader.openIfAtNow()) {
                VerticalCalendar.homeTabRetapped.value++;
              }
              // Tapping Gallery again goes to the top of the list (3.7.0.59)
              if (index == 1 && currentIndex == 1) {
                GalleryPage.tabRetapped.value++;
              }
              EasyDebounce.cancel("page-change");
              setState(() {
                currentIndex = index;
              });
              _pageController.animateToPage(
                index,
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOut,
              );
            },
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.home_rounded),
                label: l10n.pageHomeTitle,
              ),
              NavigationDestination(
                icon: const Icon(Icons.photo_library_rounded),
                label: l10n.pageGalleryTitle,
              ),
              NavigationDestination(
                icon: const Icon(Icons.auto_graph_rounded),
                label: l10n.pageStatisticsTitle,
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }

  Widget _buildTabletLayout(
    BuildContext context,
    ConfigProvider configProvider,
    List<String> pageTitles,
    AppLocalizations l10n,
  ) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: _pageTitle(pageTitles),
        backgroundColor: _isScrolled[currentIndex]
            ? theme.colorScheme.surfaceContainer
            : theme.colorScheme.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        actions: [
          if (currentIndex == 0) const FlashbackIconButton(),
          if (_shouldShowNotificationButton(configProvider))
            IconButton(
              icon: const Icon(Icons.notifications_off_rounded),
              onPressed: _showNotificationOnboardingPopup,
            ),
          if (currentIndex == 1) const _GalleryViewToggle(),
        ],
      ),
      drawer: Drawer(
        child: _buildSidebarContent(context, theme, l10n, closeDrawer: true),
      ),
      body: _buildPageStack(),
    );
  }

  Widget _buildDesktopLayout(
    BuildContext context,
    ConfigProvider configProvider,
    List<String> pageTitles,
    AppLocalizations l10n,
  ) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Row(
        children: [
          SizedBox(
            width: 304,
            child: Material(
              color: theme.colorScheme.surfaceContainerLow,
              child: _buildSidebarContent(context, theme, l10n),
            ),
          ),
          const VerticalDivider(width: 1, thickness: 1),
          Expanded(
            // Consume vertical scroll notifications before they reach the
            // Scaffold's ScrollNotificationObserver. Without this, the AppBar
            // (placed in the body for the desktop layout) would activate its
            // _scrolledUnder state and change the background to surfaceContainer
            // independently of our manual _isScrolled elevation control.
            child: NotificationListener<ScrollNotification>(
              onNotification: (n) => n.metrics.axis == Axis.vertical,
              child: Column(
                children: [
                  AppBar(
                    title: _pageTitle(pageTitles),
                    automaticallyImplyLeading: false,
                    backgroundColor: _isScrolled[currentIndex]
                        ? theme.colorScheme.surfaceContainer
                        : theme.colorScheme.surface,
                    elevation: 0,
                    scrolledUnderElevation: 0,
                    actions: [
                      if (currentIndex == 0) const FlashbackIconButton(),
                      if (_shouldShowNotificationButton(configProvider))
                        IconButton(
                          icon: const Icon(Icons.notifications_off_rounded),
                          onPressed: _showNotificationOnboardingPopup,
                        ),
                    ],
                  ),
                  Expanded(child: _buildPageStack()),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _pageTitle(List<String> pageTitles) {
    final title = pageTitles[currentIndex];
    // On Windows the title also moves the window
    if (currentIndex == 0 &&
        ConfigProvider.instance.get(Settings.homeGreetingEnabled)) {
      return WindowDragArea(child: HomeGreetingTitle(title));
    }
    return WindowDragArea(child: Text(title));
  }

  /// Esc or Back on Windows' main screen: like Back, but never closes the
  /// app
  void _windowsRootBack() {
    if (currentIndex == 1 && GalleryPage.handleBack()) return;
    if (currentIndex != 0) {
      _showTab(0);
      return;
    }
    VerticalCalendar.homeBackToNow();
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance
        .addPostFrameCallback((_) => MobileScaffold.tab.value = currentIndex);
    final configProvider = Provider.of<ConfigProvider>(context);
    final l10n = AppLocalizations.of(context)!;
    final List<String> pageTitles = [
      HomeGreeting.text(l10n, Localizations.localeOf(context).languageCode) ??
          l10n.pageHomeTitle,
      l10n.pageGalleryTitle,
      l10n.pageStatisticsTitle,
    ];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack(l10n);
      },
      child: LayoutBuilder(builder: (context, constraints) {
        // The Windows app always uses the phone layout
        if (WinShell.isWindows) {
          return _buildMobileLayout(context, configProvider, pageTitles, l10n);
        }
        if (constraints.maxWidth >= 1100) {
          return _buildDesktopLayout(context, configProvider, pageTitles, l10n);
        } else if (constraints.maxWidth >= 600) {
          return _buildTabletLayout(context, configProvider, pageTitles, l10n);
        } else {
          return _buildMobileLayout(context, configProvider, pageTitles, l10n);
        }
      }),
    );
  }

  DateTime? _lastBackOnHome;

  /// Back on Gallery or Statistics goes to Home. On Home, Back first
  /// scrolls the calendar back to the present month if it's away; then the
  /// first back only shows "Swipe again to exit", so the app never closes
  /// by accident.
  void _onBack(AppLocalizations l10n) {
    // Gallery select mode: Back clears the selection first (3.7.0.64)
    if (currentIndex == 1 && GalleryPage.handleBack()) return;
    if (currentIndex != 0) {
      EasyDebounce.cancel("page-change");
      setState(() => currentIndex = 0);
      if (_pageController.hasClients) {
        _pageController.animateToPage(0,
            duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
      return;
    }
    // Scrolled away from the present month: Back goes there first
    // (3.7.0.41), then the usual swipe-again-to-exit
    if (VerticalCalendar.homeBackToNow()) {
      _lastBackOnHome = null;
      return;
    }
    // Then the folded profile header opens (3.7.0.80)
    if (ProfileHeader.openIfAtNow()) {
      _lastBackOnHome = null;
      return;
    }
    final now = DateTime.now();
    final last = _lastBackOnHome;
    if (last != null && now.difference(last) < exitWindow) {
      _lastBackOnHome = null;
      SystemNavigator.pop();
      return;
    }
    _lastBackOnHome = now;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(l10n.swipeAgainToExit),
        behavior: SnackBarBehavior.floating,
        duration: exitWindow,
      ));
  }

  static const Duration exitWindow = Duration(seconds: 2);
}

/// The Gallery's List/Grid switch, next to the gear.
class _GalleryViewToggle extends StatelessWidget {
  const _GalleryViewToggle();

  @override
  Widget build(BuildContext context) {
    final config = Provider.of<ConfigProvider>(context);
    final l10n = AppLocalizations.of(context)!;
    final isList = config.get(Settings.galleryPageViewMode) == 'list';
    return IconButton(
      tooltip: isList ? l10n.galleryShowGrid : l10n.galleryShowList,
      icon: Icon(isList ? Icons.grid_view_rounded : Icons.view_agenda_rounded),
      onPressed: () =>
          config.set(Settings.galleryPageViewMode, isList ? 'grid' : 'list'),
    );
  }
}
