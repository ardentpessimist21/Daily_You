// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

import 'package:daily_you/fork/windows_shell.dart';
import 'dart:io';
import 'dart:math' as math;

import 'package:daily_you/fork/syncthing/sync_status_widgets.dart';
import 'package:daily_you/config_provider.dart';
import 'package:daily_you/fork/flashback_styles.dart';
import 'package:daily_you/fork/home_greeting.dart';
import 'package:daily_you/fork/profile_photos.dart';
import 'package:daily_you/fork/sync_copies_page.dart';
import 'package:daily_you/fork/stats/explore_pages.dart';
import 'package:daily_you/fork/stats/writing_page.dart';
import 'package:daily_you/fork/sync_watch.dart';
import 'package:daily_you/pages/gallery_page.dart';
import 'package:daily_you/l10n/generated/app_localizations.dart';
import 'package:daily_you/layouts/mobile_scaffold.dart';
import 'package:daily_you/models/entry.dart';
import 'package:daily_you/providers/entries_provider.dart';
import 'package:daily_you/stats/streaks.dart';
import 'package:daily_you/widgets/vertical_calendar.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// 3.7.0.80: Home's profile header. Cover photo, picture, name, greeting and
/// Streak / Great Days / Logs; folds into the greeting bar as the calendar
/// is dragged up, following the finger and snapping open or shut.
class ProfileHeader extends StatefulWidget {
  const ProfileHeader({
    super.key,
    required this.expandedHeight,
    required this.compact,
  });

  /// Full height when open, status bar included.
  final double expandedHeight;

  /// Picture beside the name instead of above it, when space is short.
  final bool compact;

  /// 1 open, 0 folded into the greeting bar.
  static final ValueNotifier<double> progress = ValueNotifier(1);

  /// Whether it's open at all (progress above 0), for widgets that only
  /// care when that flips, like the calendar's scroll lock.
  static final ValueNotifier<bool> openState = () {
    final notifier = ValueNotifier(true);
    progress.addListener(() => notifier.value = progress.value > 0);
    return notifier;
  }();

  static _ProfileHeaderState? _state;

  /// Height of the folded bar below the status bar.
  static const double barHeight = kToolbarHeight;

  /// On, and on the phone-sized layout (the Windows app uses it too).
  // Not in the Windows app (Windows 3)
  static bool shown(BuildContext context) =>
      !WinShell.isWindows &&
      Provider.of<ConfigProvider>(context).get(Settings.profileHeaderEnabled) &&
      MediaQuery.sizeOf(context).width < 600;

  static bool get isFolded => progress.value < 0.001;

  /// A fresh start or an unlock always opens it.
  static void resetOpen() => progress.value = 1;

  static void open() {
    final state = _state;
    if (state != null) {
      state._openAt = VerticalCalendar.homeIsAtNow();
      state._animateTo(1);
    } else {
      progress.value = 1;
    }
  }

  /// Tapping Home again or Back: opens the folded header when the calendar
  /// already shows the present month. True when it opened.
  static bool openIfAtNow() {
    if (!ConfigProvider.instance.get(Settings.profileHeaderEnabled) ||
        _state == null ||
        !isFolded ||
        !VerticalCalendar.homeIsAtNow()) {
      return false;
    }
    open();
    return true;
  }

  /// Drags that start on the calendar while the header is open: either
  /// direction folds it, and the calendar follows the finger the whole way
  /// (3.7.0.81).
  static void dragFromCalendar(double dy) {
    _state?._foldBy(dy.abs());
    VerticalCalendar.homeScrollBy(dy);
  }

  static void dragEndFromCalendar(double velocity) {
    final state = _state;
    if (state == null) return;
    final t = state._controller.value;
    if (t > 0 && t < 1) {
      state._animateTo(t > 0.9 ? 1 : 0);
    } else if (t == 0) {
      VerticalCalendar.homeFling(velocity);
    }
  }

  @override
  State<ProfileHeader> createState() => _ProfileHeaderState();
}

class _ProfileHeaderState extends State<ProfileHeader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    value: ProfileHeader.progress.value,
    duration: const Duration(milliseconds: 260),
  )..addListener(() => ProfileHeader.progress.value = _controller.value);

  @override
  void initState() {
    super.initState();
    ProfileHeader._state = this;
    ProfilePhotos.init();
    ProfileHeader.progress.addListener(_syncFromOutside);
  }

  @override
  void dispose() {
    ProfileHeader.progress.removeListener(_syncFromOutside);
    if (ProfileHeader._state == this) ProfileHeader._state = null;
    _controller.dispose();
    super.dispose();
  }

  // resetOpen() while built: follow it without animating
  void _syncFromOutside() {
    if (!_controller.isAnimating &&
        (_controller.value - ProfileHeader.progress.value).abs() > 0.0001) {
      _controller.value = ProfileHeader.progress.value;
    }
  }

  double get _range {
    final top = MediaQuery.paddingOf(context).top;
    return math.max(
        1, widget.expandedHeight - top - ProfileHeader.barHeight - 3);
  }

  // Whether the calendar showed the present month when opening began, so
  // it lines the month up under the header once open (3.7.0.81)
  bool _openAt = false;

  void _foldBy(double amount) {
    if (_controller.value <= 0) return;
    _controller.stop();
    _controller.value = (_controller.value - amount / _range).clamp(0.0, 1.0);
  }

  void _dragBy(double dy) {
    if (_controller.value <= 0 && dy > 0) {
      _openAt = VerticalCalendar.homeIsAtNow();
    }
    _controller.stop();
    _controller.value = (_controller.value + dy / _range).clamp(0.0, 1.0);
  }

  void _dragEnd(double velocity) {
    final double target;
    if (velocity < -300) {
      target = 0;
    } else if (velocity > 300) {
      target = 1;
    } else {
      target = _controller.value >= 0.5 ? 1 : 0;
    }
    _animateTo(target);
  }

  void _animateTo(double target) {
    if (!mounted) return;
    _controller.animateTo(target, curve: Curves.easeOutCubic).then((_) {
      if (target == 1 && _openAt && mounted) {
        VerticalCalendar.homeSnapToNow();
      }
      if (target == 1) _openAt = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: ProfilePhotos.revision,
      builder: (context, _, __) => AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => _buildAt(context, _controller.value),
      ),
    );
  }

  Widget _buildAt(BuildContext context, double t) {
    final theme = Theme.of(context);
    final top = MediaQuery.paddingOf(context).top;
    final bar = top + ProfileHeader.barHeight;
    final height = bar + (widget.expandedHeight - bar) * t;

    final cover = ProfilePhotos.fileFor(ProfilePhotoKind.cover);
    final coverInfo = ProfilePhotos.info(ProfilePhotoKind.cover);
    final lightLeft = cover != null && (coverInfo?.lightTopLeft ?? false);
    final lightRight = cover != null && (coverInfo?.lightTopRight ?? false);

    final openOpacity = Curves.easeIn.transform(t);
    final barOpacity = ((0.5 - t) / 0.5).clamp(0.0, 1.0);

    final statusStyle = t > 0.5
        ? (lightLeft && lightRight
            ? SystemUiOverlayStyle.dark
            : SystemUiOverlayStyle.light)
        : (theme.brightness == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: statusStyle.copyWith(statusBarColor: Colors.transparent),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onVerticalDragUpdate: (d) => _dragBy(d.delta.dy),
        onVerticalDragEnd: (d) => _dragEnd(d.primaryVelocity ?? 0),
        child: SizedBox(
          height: height,
          child: ClipRect(
            child: Stack(
              children: [
                Positioned.fill(
                    child: ColoredBox(color: theme.colorScheme.surface)),
                // Parallax (3.7.0.81): the cover drifts up slower than the
                // header folds, growing a touch
                if (t > 0)
                  Positioned(
                    left: 0,
                    right: 0,
                    top: -(widget.expandedHeight - height) * 0.3,
                    height: widget.expandedHeight,
                    child: Opacity(
                      opacity: openOpacity,
                      child: Transform.scale(
                        scale: 1 + (1 - t) * 0.08,
                        alignment: Alignment.topCenter,
                        child: _Cover(file: cover),
                      ),
                    ),
                  ),
                if (t > 0)
                  Positioned(
                    left: 0,
                    right: 0,
                    top: (height - widget.expandedHeight) * 0.6,
                    height: widget.expandedHeight,
                    child: IgnorePointer(
                      ignoring: t < 0.5,
                      child: Opacity(
                        opacity: openOpacity,
                        child: _OpenContent(
                          fold: 1 - t,
                          shrink: widget.expandedHeight - height,
                          topPadding: top,
                          compact: widget.compact,
                          lightLeft: lightLeft,
                          lightRight: lightRight,
                          hasCover: cover != null,
                        ),
                      ),
                    ),
                  ),
                if (barOpacity > 0)
                  Positioned(
                    left: 0,
                    right: 0,
                    top: top,
                    height: ProfileHeader.barHeight,
                    child: IgnorePointer(
                      ignoring: t >= 0.5,
                      child: Opacity(
                          opacity: barOpacity, child: const _FoldedBar()),
                    ),
                  ),
                const Positioned(
                    left: 0, right: 0, bottom: 0, child: SyncLoadingLine()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The cover photo with a dark fade behind the text, or the accent colour
/// when no cover is set.
class _Cover extends StatelessWidget {
  const _Cover({required this.file});

  final File? file;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final width = MediaQuery.sizeOf(context).width;
    final photo = file;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (photo != null)
          Image.file(
            photo,
            key: ValueKey(photo.path),
            fit: BoxFit.cover,
            cacheWidth:
                math.min(ProfilePhotos.coverWidth, (width * dpr).round()),
            gaplessPlayback: true,
            filterQuality: FilterQuality.medium,
          )
        else
          ColoredBox(color: scheme.primary),
        // Black at the bottom fading to clear, so the text stays readable
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              stops: [0, 0.45, 0.75],
              colors: [Color(0xC7000000), Color(0x59000000), Color(0x00000000)],
            ),
          ),
        ),
      ],
    );
  }
}

/// Picture, name, greeting and stats, with the sparkle and gear on top.
class _OpenContent extends StatelessWidget {
  const _OpenContent({
    required this.fold,
    required this.shrink,
    required this.topPadding,
    required this.compact,
    required this.lightLeft,
    required this.lightRight,
    required this.hasCover,
  });

  /// 0 open, 1 folded; and how many pixels the header has shrunk.
  final double fold;
  final double shrink;
  final double topPadding;
  final bool compact;
  final bool lightLeft;
  final bool lightRight;
  final bool hasCover;


  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final lang = Localizations.localeOf(context).languageCode;
    final name = HomeGreeting.name();
    final greeting = HomeGreeting.text(l10n, lang, includeName: false);
    final title = name.isNotEmpty ? name : (greeting ?? l10n.pageHomeTitle);
    final subtitle = name.isNotEmpty ? greeting : null;

    // On a cover: always white with a soft shadow, whatever the photo
    // (3.7.0.83, was black or white picked per side)
    final leftColor = hasCover ? Colors.white : scheme.onPrimary;
    final rightColor = hasCover ? Colors.white : scheme.onPrimary;
    final iconShadows =
        hasCover ? const [Shadow(color: Color(0x8C000000), blurRadius: 8)] : null;
    final bell = MobileScaffold.notificationButton(color: rightColor);

    // Only Icon style shows the sparkle on the open header (top-left); with
    // Chips or Cards the flashbacks are already on screen (3.7.0.84). Plain
    // with a red dot until opened today (3.7.0.83)
    final showSparkle = FlashbackStyle.current == FlashbackStyle.icon;
    Widget sparkle(Color color) => FlashbackIconButton(
          anyStyle: true,
          color: color,
          unseenDot: true,
          shadows: iconShadows,
        );

    return LayoutBuilder(builder: (context, constraints) {
      final content = constraints.maxHeight - topPadding;
      return Stack(
        children: [
          if (showSparkle)
            Positioned(
              top: topPadding + 4,
              left: 4,
              child: sparkle(leftColor),
            ),
          Positioned(
            top: topPadding + 4,
            right: 4,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SyncStatusButton(color: rightColor, shadows: iconShadows),
                if (bell != null) bell,
                IconButton(
                  color: rightColor,
                  icon: ReviewDot(
                      child:
                          Icon(Icons.settings_rounded, shadows: iconShadows)),
                  onPressed: MobileScaffold.openSettings,
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: topPadding,
            height: content,
            child: compact
                ? _compactLayout(context, content, title, subtitle)
                : _fullLayout(context, content, title, subtitle),
          ),
        ],
      );
    });
  }

  // Parallax (3.7.0.81): the picture rises faster and shrinks as it folds
  Widget _moving(Widget avatar) => Transform.translate(
        offset: Offset(0, -shrink * 0.35),
        child: Transform.scale(
          scale: 1 - fold * 0.45,
          alignment: Alignment.topCenter,
          child: avatar,
        ),
      );

  Widget _fullLayout(
      BuildContext context, double content, String title, String? subtitle) {
    final avatar = (content - 196).clamp(64.0, 140.0);
    final big = content > 290;
    return Column(
      children: [
        const SizedBox(height: 14),
        _moving(_Avatar(size: avatar, border: avatar > 100 ? 5 : 3)),
        const SizedBox(height: 8),
        _Names(
            title: title,
            subtitle: subtitle,
            titleSize: big ? 32 : 26,
            center: true),
        const Spacer(),
        const _Stats(numberSize: 28),
        const SizedBox(height: 24),
      ],
    );
  }

  // Chips and Cards (3.7.0.82): fixed sizes so both look the same, and
  // the picture, name and greeting start 24 in, with the stats row inset
  // 24 on both sides
  Widget _compactLayout(
      BuildContext context, double content, String title, String? subtitle) {
    return Column(
      children: [
        const SizedBox(height: 50),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            children: [
              _moving(const _Avatar(size: 72, border: 3)),
              const SizedBox(width: 14),
              Expanded(
                child: _Names(
                    title: title,
                    subtitle: subtitle,
                    titleSize: 24,
                    subtitleSize: 14,
                    center: false),
              ),
            ],
          ),
        ),
        const Spacer(),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: _Stats(numberSize: 22),
        ),
        const SizedBox(height: 14),
      ],
    );
  }
}

class _Names extends StatelessWidget {
  const _Names({
    required this.title,
    required this.subtitle,
    required this.titleSize,
    required this.center,
    this.subtitleSize,
  });

  final String title;
  final String? subtitle;
  final double titleSize;
  final bool center;
  final double? subtitleSize;

  @override
  Widget build(BuildContext context) {
    const shadow = [Shadow(color: Color(0x66000000), blurRadius: 6)];
    return Column(
      crossAxisAlignment:
          center ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
              color: Colors.white,
              fontSize: titleSize,
              fontWeight: FontWeight.w700,
              shadows: shadow),
        ),
        if (subtitle != null)
          Text(
            subtitle!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
                color: const Color(0xFFECE6EF),
                fontSize: subtitleSize ?? titleSize * 0.56,
                fontStyle: FontStyle.italic,
                shadows: shadow),
          ),
      ],
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.size, required this.border});

  final double size;
  final double border;

  // Listens for the photo itself: the Chips/Cards header builds this as a
  // const widget, which never rebuilt once the photo folder was found after
  // a cold start, so the picture stayed blank (3.7.0.84)
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
        valueListenable: ProfilePhotos.revision,
        builder: (context, _, __) => _build(context),
      );

  Widget _build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final file = ProfilePhotos.fileFor(ProfilePhotoKind.picture);
    // White ring, then the photo clipped to its own circle inside it.
    // (Clipping the bordered box itself left crescents at the edges.)
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(border),
      decoration:
          const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFF6F1F4)),
      child: ClipOval(
        child: SizedBox.expand(
          child: file != null
              ? Image.file(
                  file,
                  key: ValueKey(file.path),
                  fit: BoxFit.cover,
                  cacheWidth:
                      math.min(ProfilePhotos.pictureSize, (size * dpr).round()),
                  gaplessPlayback: true,
                )
              : ColoredBox(
                  color: scheme.primaryContainer,
                  child: Icon(Icons.person_rounded,
                      size: size * 0.55, color: scheme.onPrimaryContainer),
                ),
        ),
      ),
    );
  }
}

/// Streak, Great Days (days with a Very Pleasant mood) and Logs.
class _Stats extends StatelessWidget {
  const _Stats({required this.numberSize});

  final double numberSize;

  static List<Entry>? _for;
  static int _forLength = -1;
  static (int, int, int) _cached = (0, 0, 0);

  static (int, int, int) _compute(List<Entry> entries) {
    if (identical(entries, _for) && entries.length == _forLength) {
      return _cached;
    }
    final now = DateTime.now();
    final past = entries.where((e) => !e.timeCreate.isAfter(now)).toList()
      ..sort((a, b) => b.timeCreate.compareTo(a.timeCreate));
    final streak = calculateStreaks(past, now: now).current;
    final great = <String>{
      for (final e in past)
        if (e.mood == 2)
          '${e.timeCreate.year}-${e.timeCreate.month}-${e.timeCreate.day}'
    }.length;
    _for = entries;
    _forLength = entries.length;
    return _cached = (streak, great, past.length);
  }

  // What the header showed last time, so a rise rolls up once (3.7.0.82)
  static List<int>? _shown;
  static bool _saveQueued = false;

  static List<int>? _loadShown() {
    final saved = ConfigProvider.instance.get(Settings.profileStatsShown);
    final parts = saved.split(',').map(int.tryParse).toList();
    if (parts.length != 3 || parts.any((p) => p == null)) return null;
    return parts.cast<int>();
  }

  /// The value each stat should roll up from, or null for no animation.
  static List<int?> _risesFor(List<int> now) {
    final shown = _shown ??= _loadShown();
    final rises = <int?>[
      for (var i = 0; i < 3; i++)
        shown != null && now[i] > shown[i] ? shown[i] : null
    ];
    if (shown == null ||
        shown[0] != now[0] ||
        shown[1] != now[1] ||
        shown[2] != now[2]) {
      _shown = List.of(now);
      if (!_saveQueued) {
        _saveQueued = true;
        // Saved after this frame: changing a setting mid-build isn't allowed
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _saveQueued = false;
          final latest = _shown;
          if (latest != null) {
            ConfigProvider.instance
                .set(Settings.profileStatsShown, latest.join(','));
          }
        });
      }
    }
    return rises;
  }

  @override
  Widget build(BuildContext context) {
    final entries = Provider.of<EntriesProvider>(context).entries;
    final (streak, great, logs) = _compute(entries);
    final number =
        NumberFormat.decimalPattern(Localizations.localeOf(context).toString());
    final rises = _risesFor([streak, great, logs]);
    final plusColor = HSLColor.fromColor(Theme.of(context).colorScheme.primary)
        .withLightness(0.82)
        .toColor();
    // Numbers first, labels under them; each one opens its page (3.7.0.81)
    Widget cell(String label, int value, int? from, VoidCallback onTap) =>
        Expanded(
          child: Center(
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: onTap,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _RollingNumber(
                        key: ValueKey(label),
                        from: from,
                        to: value,
                        format: number.format,
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: numberSize,
                            height: 1.1),
                        plusColor: plusColor,
                      ),
                      const SizedBox(height: 3),
                      Text(label,
                          style: const TextStyle(
                              color: Color(0xFFE8E1EC),
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );

    // Soft, short dividers
    const divider = SizedBox(
      height: 36,
      child: VerticalDivider(width: 1, thickness: 1, color: Color(0x47FFFFFF)),
    );

    void push(Widget page) => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => page, allowSnapshotting: false));

    return Row(
      children: [
        cell('STREAK', streak, rises[0], () => push(const WritingPage())),
        divider,
        cell(
            'GREAT DAYS',
            great,
            rises[1],
            () => push(
                const StatsGalleryPage(preset: GalleryPreset(moods: {2})))),
        divider,
        // The Statistics Logs page, like Statistics' own count (3.7.0.83)
        cell('LOGS', logs, rises[2], () => push(const StatsGalleryPage())),
      ],
    );
  }
}

/// A stat that rolls up from its old value with a small bounce, while a
/// "+1" holds beside it, then floats up and fades (3.7.0.82, slower in
/// 3.7.0.83).
class _RollingNumber extends StatefulWidget {
  const _RollingNumber({
    super.key,
    required this.from,
    required this.to,
    required this.format,
    required this.style,
    required this.plusColor,
  });

  final int? from;
  final int to;
  final String Function(int) format;
  final TextStyle style;
  final Color plusColor;

  @override
  State<_RollingNumber> createState() => _RollingNumberState();
}

class _RollingNumberState extends State<_RollingNumber>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 5000));
  int? _from;

  @override
  void initState() {
    super.initState();
    _maybeStart(widget.from);
  }

  @override
  void didUpdateWidget(_RollingNumber old) {
    super.didUpdateWidget(old);
    if (widget.to != old.to) _maybeStart(widget.from);
  }

  void _maybeStart(int? from) {
    if (from == null || from >= widget.to) return;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return;
    _from = from;
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = widget.style;
    final lineHeight = (style.fontSize ?? 22) * (style.height ?? 1.1);
    final newText = Text(widget.format(widget.to), style: style);
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final from = _from;
        if (from == null || !_controller.isAnimating) return newText;
        // Slower (3.7.0.83), about 5 s in all: the number rolls for about
        // 1 s, the +N holds still for 2.5 s, then floats up and fades
        final ms = _controller.value * 5000;
        // Roll: waits a beat, slides up past the line, settles back
        final roll =
            Curves.easeOutBack.transform(((ms - 100) / 1000).clamp(0.0, 1.0));
        // +N: fades in as the roll ends, holds, then floats up and away
        final fadeIn = ((ms - 800) / 300).clamp(0.0, 1.0);
        final p = Curves.easeIn.transform(((ms - 3600) / 1400).clamp(0.0, 1.0));
        final plusOpacity = fadeIn * (1 - p);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            ClipRect(
              child: SizedBox(
                height: lineHeight,
                child: Stack(
                  children: [
                    Transform.translate(
                      offset: Offset(0, -roll * lineHeight),
                      child: Text(widget.format(from), style: style),
                    ),
                    Transform.translate(
                      offset: Offset(0, (1 - roll) * lineHeight),
                      child: newText,
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              right: -22,
              top: -4 - p * 22,
              child: Opacity(
                opacity: plusOpacity.clamp(0.0, 1.0),
                child: Text(
                  '+${widget.to - from}',
                  style: TextStyle(
                      color: widget.plusColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Folded: the same greeting bar as before, with the sparkle in every
/// flashback style. Drag it down to open the header again.
class _FoldedBar extends StatelessWidget {
  const _FoldedBar();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final lang = Localizations.localeOf(context).languageCode;
    // Greeting only: the name lives in the open header (3.7.0.82)
    final greeting = HomeGreeting.text(l10n, lang, includeName: false);
    final style = theme.appBarTheme.titleTextStyle ??
        theme.textTheme.titleLarge
            ?.copyWith(color: theme.colorScheme.onSurface);
    final bell = MobileScaffold.notificationButton();
    return Row(
      children: [
        const SizedBox(width: 16),
        Expanded(
          child: DefaultTextStyle(
            style: style ?? const TextStyle(fontSize: 22),
            child: greeting != null
                ? HomeGreetingTitle(greeting)
                : Text(l10n.pageHomeTitle),
          ),
        ),
        const SyncStatusButton(),
        const FlashbackIconButton(anyStyle: true, unseenDot: true),
        if (bell != null) bell,
        IconButton(
          icon: const ReviewDot(child: Icon(Icons.settings_rounded)),
          onPressed: MobileScaffold.openSettings,
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}
