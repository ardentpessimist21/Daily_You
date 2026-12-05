// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

// 3.7.0.77, Android: let go of pictures while the app is out of sight.
//
// Measured on the phone: after scrolling Gallery and Media, about 190 MB of
// drawn pictures stayed on the graphics chip with the app in the
// background, and the floating button keeps the app alive, so Android
// never took it back. Now, when the app leaves the screen (or Android says
// memory is low), picture tiles drop their picture and the caches are
// emptied. Coming back redraws them from the small copies on disk.

import 'dart:async';
import 'dart:io';

import 'package:daily_you/widgets/local_image_cache.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

class PictureMemory with WidgetsBindingObserver {
  PictureMemory._();

  static final PictureMemory instance = PictureMemory._();

  /// True while the app is out of sight: picture tiles show nothing.
  static final ValueNotifier<bool> released = ValueNotifier(false);

  /// Decoded pictures kept for scrolling back (Flutter's default is 100 MB)
  static const int decodedCacheBytes = 40 << 20;

  bool _started = false;

  /// Android only; Windows keeps its pictures as before.
  void start({bool? android}) {
    if (_started || !(android ?? Platform.isAndroid)) return;
    _started = true;
    PaintingBinding.instance.imageCache.maximumSizeBytes = decodedCacheBytes;
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        release();
      case AppLifecycleState.resumed:
        released.value = false;
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        break;
    }
  }

  @override
  void didHaveMemoryPressure() => release();

  void release() {
    released.value = true;
    // After the tiles have let go of their pictures
    WidgetsBinding.instance.addPostFrameCallback((_) => _clearCaches());
    // Frames stop once hidden: build one anyway so the tiles let go
    WidgetsBinding.instance.scheduleForcedFrame();
    _clearCaches();
    // 3.7.0.78: photos still loading when the app left (a fast scroll,
    // then Home) finish afterwards; clear again once they have
    for (final delay in const [Duration(seconds: 2), Duration(seconds: 10)]) {
      Timer(delay, () {
        if (!released.value) return;
        _clearCaches();
        _trim();
      });
    }
  }

  static const _channel = MethodChannel('daily_you/memory');

  /// Asks Flutter to tidy up now (Dart's clean-up and the graphics cache),
  /// so photos no longer shown give their graphics memory back.
  Future<void> _trim() async {
    try {
      await _channel.invokeMethod<void>('trim');
    } catch (_) {
      // Not on Android, or in tests
    }
  }

  void _clearCaches() {
    final cache = PaintingBinding.instance.imageCache;
    cache.clear();
    cache.clearLiveImages();
    LocalImageCache.instance.imageCache.clear();
  }
}

/// Shows [child] (a picture) only while the app is on screen.
class ReleasablePicture extends StatelessWidget {
  const ReleasablePicture({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
        valueListenable: PictureMemory.released,
        builder: (context, released, child) =>
            released ? const SizedBox.expand() : child!,
        child: child,
      );
}
