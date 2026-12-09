// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

import 'package:daily_you/fork/sync_watch.dart';
import 'dart:async';
import 'dart:math' as math;
import 'dart:io';

import 'package:daily_you/fork/share_return.dart';
import 'package:daily_you/fork/profile.dart';
import 'package:daily_you/fork/profile_header.dart';
import 'package:daily_you/fork/quick_entry/quick_entry_host.dart';
import 'package:daily_you/layouts/mobile_scaffold.dart';
import 'package:daily_you/fork/places.dart';
import 'package:daily_you/fork/future_entries.dart';
import 'package:daily_you/config_provider.dart';
import 'package:daily_you/device_info_service.dart';
import 'package:daily_you/flashback_manager.dart';
import 'package:daily_you/fork/flashback_styles.dart';
import 'package:daily_you/launch_intent.dart';
import 'package:daily_you/models/flashback.dart';
import 'package:daily_you/models/attachment.dart';
import 'package:daily_you/notification_manager.dart';
import 'package:daily_you/providers/entries_provider.dart';
import 'package:daily_you/providers/entry_attachments_provider.dart';
import 'package:daily_you/pages/share_page.dart';
import 'package:share_receiver/share_receiver.dart';
import 'package:daily_you/time_manager.dart';
import 'package:daily_you/widgets/expressive_fab_menu.dart';
import 'package:daily_you/widgets/flashback_card.dart';
import 'package:daily_you/widgets/support_banner.dart';
import 'package:daily_you/widgets/vertical_calendar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:daily_you/l10n/generated/app_localizations.dart';
import 'package:daily_you/models/entry.dart';
import 'package:daily_you/pages/entry_timeline_page.dart';
import 'package:daily_you/pages/edit_entry_page.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with AutomaticKeepAliveClientMixin {
  bool firstLoad = true;
  final ScrollController _scrollController = ScrollController();
  StreamSubscription<SharePayload>? _shareSubscription;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _checkForLaunchIntent();
    _checkForNotificationLaunch();
    _listenForShares();
    QuickEntryHost.instance.start(onOpen: _openFromQuickEntry);
    // A fresh start or an unlock opens the profile header (3.7.0.80)
    ProfileHeader.resetOpen();
    SyncOnResume.instance.start();
    // Update P: name and birthday on a new journal
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ProfileSetupPage.showIfPending(context);
    });
  }

  /// The quick-entry sheet's "Open full editor": entry [id], or a new entry
  /// for today when -1 (Update Q).
  Future<void> _openFromQuickEntry(int id) async {
    if (!mounted) return;
    MobileScaffold.showHome();
    Navigator.of(context).popUntil((route) => route.isFirst);
    final index = id < 0 ? -1 : EntriesProvider.instance.getIndexOfEntry(id);
    if (index < 0) {
      await _addNewEntryForToday();
      return;
    }
    final entry = EntriesProvider.instance.entries[index];
    await _editEntry(
        entry, EntryAttachmentsProvider.instance.getForEntry(entry));
  }

  @override
  void dispose() {
    _shareSubscription?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _openWithCamera(
      Entry? entry, List<EntryAttachment> attachments) async {
    await Navigator.of(context).push(MaterialPageRoute(
      allowSnapshotting: false,
      builder: (context) => AddEditEntryPage(
          entry: entry, openCamera: true, attachments: attachments),
    ));
  }

  Future<void> _addNewEntryForToday() async {
    await Navigator.of(context).push(MaterialPageRoute(
      allowSnapshotting: false,
      builder: (context) => AddEditEntryPage(
          entry: null, openCamera: false, attachments: const []),
    ));
  }

  Future<void> _editEntry(
      Entry entry, List<EntryAttachment> attachments) async {
    await Navigator.of(context).push(MaterialPageRoute(
      allowSnapshotting: false,
      builder: (context) => AddEditEntryPage(
          entry: entry, openCamera: false, attachments: attachments),
    ));
  }

  Future<void> _addEntryForPickedDay() async {
    final picked = await TimeManager.pickDate(
      context,
      initialDate: DateTime.now(),
      firstDate: DateTime(Profile.firstYear),
      lastDate: FutureEntries.lastPickableDate(),
    );
    if (picked == null || !mounted) return;
    final overrideDate = TimeManager.isToday(picked)
        ? DateTime.now()
        : TimeManager.currentTimeOnDifferentDate(picked);
    await Navigator.of(context).push(MaterialPageRoute(
      allowSnapshotting: false,
      builder: (context) => AddEditEntryPage(
        entry: null,
        openCamera: false,
        attachments: const [],
        overrideCreateDate: overrideDate,
      ),
    ));
  }

  Future _checkForLaunchIntent() async {
    final intent = DeviceInfoService().launchIntent;
    if (intent != null) {
      Entry? todayEntry = EntriesProvider.instance.getEntryForToday();
      List<EntryAttachment> todayAttachments = todayEntry != null
          ? EntryAttachmentsProvider.instance.getForEntry(todayEntry)
          : [];
      DeviceInfoService().launchIntent = null;
      if (intent is TakePhotoIntent) {
        await _openWithCamera(todayEntry, todayAttachments);
      } else if (todayEntry != null) {
        await _editEntry(todayEntry, todayAttachments);
      } else {
        await _addNewEntryForToday();
      }
    }
  }

  void _listenForShares() {
    if (!Platform.isAndroid) return;
    _shareSubscription = ShareReceiver.instance.shares.listen(_handleShare);
  }

  Future<void> _handleShare(SharePayload payload) async {
    if (!mounted) return;
    // A place picked with "Find in Google Maps" goes back into the entry
    // that asked for it, without the "Choose a log" step.
    final named = Places.nameShared(payload.text, payload.subject);
    if (named != payload.text) {
      payload = SharePayload(
        text: named,
        subject: payload.subject,
        imagePaths: payload.imagePaths,
        videoPaths: payload.videoPaths,
        audioPaths: payload.audioPaths,
      );
    }
    if (!payload.hasMedia && Places.deliverShared(payload.text)) return;
    ShareReturn.newShare();
    // Shared in while on Gallery or Statistics: the way back ends on the
    // calendar, like a share from Home (3.7.0.42)
    MobileScaffold.showHome();
    Navigator.of(context).popUntil((route) => route.isFirst);
    await Navigator.of(context).push(MaterialPageRoute(
      allowSnapshotting: false,
      builder: (context) => SharePage(payload: payload),
    ));
  }

  Future<void> _openOnThisDayTimeline(DateTime referenceDate) async {
    final isJalali = TimeManager.isJalaliCalendar(context);
    final refYear = TimeManager.calendarYearOf(referenceDate, isJalali);

    final hasEntries = EntriesProvider.instance.entries.any((e) =>
        TimeManager.isOnThisDayMatch(e.timeCreate, referenceDate, isJalali));
    if (!hasEntries || !mounted) return;

    await Navigator.of(context).push(MaterialPageRoute(
      allowSnapshotting: false,
      builder: (context) => EntryTimelinePage(
        header: AppLocalizations.of(context)!.flashbackOnThisDay,
        getEntries: () => EntriesProvider.instance.entries
            .where((e) => TimeManager.isOnThisDayMatch(
                e.timeCreate, referenceDate, isJalali))
            .toList(),
        labelBuilder: (_, e) => AppLocalizations.of(context)!.flashbackYear(
            refYear - TimeManager.calendarYearOf(e.timeCreate, isJalali)),
      ),
    ));
  }

  Future _checkForNotificationLaunch() async {
    if (firstLoad) {
      firstLoad = false;
      if (Platform.isAndroid) {
        var launchDetails = await NotificationManager.instance.notifications
            .getNotificationAppLaunchDetails();

        if (!NotificationManager.instance.justLaunched) return;
        NotificationManager.instance.justLaunched = false;

        final notifId = launchDetails?.notificationResponse?.id;
        final payload = launchDetails?.notificationResponse?.payload ?? '';

        if (notifId == 1) {
          DateTime referenceDate = DateTime.tryParse(payload) ?? DateTime.now();
          await NotificationManager.instance.dismissOnThisDayNotification();
          await _openOnThisDayTimeline(referenceDate);
        } else if (notifId == 0) {
          DateTime targetDate = DateTime.tryParse(payload) ?? DateTime.now();
          Entry? entry = EntriesProvider.instance.getEntryForDate(targetDate);
          List<EntryAttachment> entryAttachments = entry != null
              ? EntryAttachmentsProvider.instance.getForEntry(entry)
              : [];

          if (!mounted) return;
          await Navigator.of(context).push(
            MaterialPageRoute(
                allowSnapshotting: false,
                builder: (context) => AddEditEntryPage(
                      entry: entry,
                      openCamera: false,
                      attachments: entryAttachments,
                      overrideCreateDate: TimeManager.isToday(targetDate)
                          ? DateTime.now()
                          : TimeManager.currentTimeOnDifferentDate(targetDate),
                    )),
          );
        }
      }
    }
  }

  /// A drag that started on the calendar while the header was open; it
  /// keeps the drag after the header has folded (3.7.0.81).
  bool _calendarDragging = false;

  /// The open header's height, status bar included, and whether it uses the
  /// compact layout. With flashback cards or chips under it, the header
  /// shrinks so even a six-week month fits above the buttons (3.7.0.80).
  (double, bool) _headerSize(
      BuildContext context, BoxConstraints constraints, double stripHeight) {
    final top = MediaQuery.paddingOf(context).top;
    final full = top + 330;
    final min = top + ProfileHeader.barHeight + 120;
    if (stripHeight == 0) {
      final double expanded =
          full.clamp(min, math.max(min, constraints.maxHeight * 0.55));
      return (expanded, expanded - top < 230);
    }
    // Weekday row, six weeks plus the month's own row, and the space the
    // buttons over the calendar keep free
    final row = constraints.maxWidth / 7;
    final needed = 34 + row * 7 + 85;
    final double expanded =
        (constraints.maxHeight - needed - stripHeight).clamp(min, full);
    return (expanded, expanded - top < 230);
  }

  Widget _buildFlashbacksRow(BuildContext context, List<Flashback> flashbacks) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
      child: SizedBox(
        height: 130,
        child: ShaderMask(
          shaderCallback: (Rect bounds) => const LinearGradient(
            stops: [0, 0.02, 0.98, 1],
            colors: [
              Colors.transparent,
              Colors.white,
              Colors.white,
              Colors.transparent
            ],
          ).createShader(bounds),
          blendMode: BlendMode.dstIn,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            itemCount: flashbacks.length,
            itemBuilder: (context, index) {
              final flashback = flashbacks[index];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 1),
                child: GestureDetector(
                  onTap: () => openFlashback(context, flashback),
                  child: FlashbackCard(
                      title: flashback.title, entries: flashback.entries),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final configProvider = Provider.of<ConfigProvider>(context);
    final entriesProvider = Provider.of<EntriesProvider>(context);
    final entryAttachmentsProvider =
        Provider.of<EntryAttachmentsProvider>(context);

    Entry? todayEntry = entriesProvider.getEntryForToday();
    List<EntryAttachment> todayAttachments = todayEntry != null
        ? entryAttachmentsProvider.getForEntry(todayEntry)
        : [];

    final List<Flashback> flashbacks =
        FlashbackManager.getFlashbacks(context, entriesProvider.entries);
    final bool showFlashbacks =
        configProvider.get(Settings.showFlashbacks) && flashbacks.isNotEmpty;
    final bool showBanner = SupportBanner.shouldShowBanner(
      entryCount: entriesProvider.entries.length,
      lastDismissedIso:
          configProvider.get(Settings.lastDismissedSupportBannerDate),
    );

    final cards =
        showFlashbacks && FlashbackStyle.current == FlashbackStyle.cards;
    final chips =
        showFlashbacks && FlashbackStyle.current == FlashbackStyle.chips;
    Widget? strip;
    if (cards) strip = _buildFlashbacksRow(context, flashbacks);
    if (chips) strip = FlashbackChipsRow(flashbacks: flashbacks);

    final header = ProfileHeader.shown(context);

    return Stack(alignment: Alignment.bottomCenter, children: [
      LayoutBuilder(builder: (context, constraints) {
        if (!header) {
          return Column(
            children: [
              if (showBanner) SupportBanner(configProvider: configProvider),
              if (strip != null) strip,
              Expanded(
                child: VerticalCalendar(
                    scrollController: _scrollController, followsHomeTab: true),
              ),
            ],
          );
        }
        final (expanded, compact) = _headerSize(
            context, constraints, cards ? 134.0 : (chips ? 44.0 : 0.0));
        return Column(
          children: [
            ProfileHeader(expandedHeight: expanded, compact: compact),
            if (showBanner) SupportBanner(configProvider: configProvider),
            // Cards or chips sit under the header and fold away with it
            if (strip != null)
              ValueListenableBuilder<double>(
                valueListenable: ProfileHeader.progress,
                child: strip,
                builder: (context, t, child) => t <= 0
                    ? const SizedBox.shrink()
                    : ClipRect(
                        child: Align(
                          alignment: Alignment.topCenter,
                          heightFactor: t,
                          child: Opacity(opacity: t, child: child),
                        ),
                      ),
              ),
            Expanded(
              child: ValueListenableBuilder<bool>(
                valueListenable: ProfileHeader.openState,
                builder: (context, open, _) {
                  // While open, dragging the calendar either way folds the
                  // header, the calendar following the finger; the same
                  // drag carries on scrolling once folded (3.7.0.81)
                  final handle = open || _calendarDragging;
                  return GestureDetector(
                    onVerticalDragStart: handle
                        ? (_) => setState(() => _calendarDragging = true)
                        : null,
                    onVerticalDragUpdate: handle
                        ? (d) => ProfileHeader.dragFromCalendar(d.delta.dy)
                        : null,
                    onVerticalDragEnd: handle
                        ? (d) {
                            setState(() => _calendarDragging = false);
                            ProfileHeader.dragEndFromCalendar(
                                d.primaryVelocity ?? 0);
                          }
                        : null,
                    onVerticalDragCancel: handle
                        ? () => setState(() => _calendarDragging = false)
                        : null,
                    child: VerticalCalendar(
                        scrollController: _scrollController,
                        followsHomeTab: true,
                        scrollLocked: open,
                        currentMonthAtTop: open),
                  );
                },
              ),
            ),
          ],
        );
      }),
      Align(
        alignment: AlignmentDirectional.bottomEnd,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: ExpressiveFabMenu(items: [
            ExpressiveFabMenuItem(
                icon: Icons.camera_alt_rounded,
                label: AppLocalizations.of(context)!.actionTakePhoto,
                onTap: () async =>
                    await _openWithCamera(todayEntry, todayAttachments)),
            ExpressiveFabMenuItem(
                icon: Icons.event_rounded,
                label: AppLocalizations.of(context)!.actionOtherDay,
                onTap: () async => await _addEntryForPickedDay()),
            ExpressiveFabMenuItem(
                icon: Icons.schedule_rounded,
                label: AppLocalizations.of(context)!.actionToday,
                onTap: () async => await _addNewEntryForToday(),
                secondaryIcon: todayEntry != null ? Icons.edit_rounded : null,
                secondaryOnTap: todayEntry != null
                    ? () async => await _editEntry(todayEntry, todayAttachments)
                    : null),
          ]),
        ),
      )
    ]);
  }
}
