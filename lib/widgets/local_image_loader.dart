// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

import 'dart:async';

import 'package:daily_you/database/attachment_storage.dart';
import 'package:daily_you/fork/picture_memory.dart';
import 'package:daily_you/widgets/local_image_cache.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

class LocalImageLoader extends StatefulWidget {
  final String imagePath;
  final int cacheSize;

  const LocalImageLoader({
    super.key,
    required this.imagePath,
    this.cacheSize = LocalImageCache.previewWidth,
  });

  @override
  State<LocalImageLoader> createState() => _LocalImageLoaderState();
}

class _LocalImageLoaderState extends State<LocalImageLoader> {
  Uint8List? _bytes;
  bool _imageNotFound = false;
  int _cacheVersion = AttachmentStorage.instance.cacheVersion.value;

  // While showing the full-size original, waits for the small copy so the
  // original's bytes can be let go (3.7.0.62)
  StreamSubscription<String>? _waitForResize;

  @override
  void initState() {
    super.initState();
    PictureMemory.released.addListener(_onReleased);
    // After the first frame, when the scroll speed is known
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  @override
  void dispose() {
    PictureMemory.released.removeListener(_onReleased);
    _waitForResize?.cancel();
    super.dispose();
  }

  /// 3.7.0.78: out of sight, let go of the photo; back on screen, load it
  /// again (from the small copy, so it's quick).
  void _onReleased() {
    if (!mounted) return;
    if (PictureMemory.released.value) {
      _waitForResize?.cancel();
      _waitForResize = null;
      if (_bytes != null) setState(() => _bytes = null);
    } else if (_bytes == null && !_imageNotFound) {
      _load();
    }
  }

  @override
  void didUpdateWidget(covariant LocalImageLoader oldWidget) {
    super.didUpdateWidget(oldWidget);

    final cacheVersion = AttachmentStorage.instance.cacheVersion.value;
    if (oldWidget.imagePath != widget.imagePath ||
        oldWidget.cacheSize != widget.cacheSize ||
        cacheVersion != _cacheVersion) {
      _cacheVersion = cacheVersion;
      _bytes = null;
      _imageNotFound = false;
      _load();
    }
  }

  Future<void> _load() async {
    _waitForResize?.cancel();
    _waitForResize = null;
    // 3.7.0.78: nothing new while out of sight
    if (PictureMemory.released.value) return;
    // Flying past in a fast scroll: wait until it slows down, like
    // Flutter's own images (ScrollAwareImageProvider)
    if (Scrollable.recommendDeferredLoadingForContext(context)) {
      SchedulerBinding.instance.scheduleFrameCallback((_) {
        if (mounted) scheduleMicrotask(_load);
      });
      return;
    }
    final path = widget.imagePath;
    final size = widget.cacheSize;
    final key = LocalImageCache.keyFor(path, size);
    // Listen before asking, so a copy finished in between isn't missed
    var copyReady = false;
    final waiting = LocalImageCache.instance.resized
        .where((k) => k == key)
        .listen((_) => copyReady = true);
    final (:bytes, :resized) =
        await LocalImageCache.instance.getImageBytes(path, size);
    if (!mounted || path != widget.imagePath || size != widget.cacheSize) {
      await waiting.cancel();
      return;
    }
    if (bytes != null && !resized) {
      if (copyReady) {
        await waiting.cancel();
        _load();
        return;
      }
      waiting.onData((_) {
        waiting.cancel();
        if (identical(_waitForResize, waiting)) _waitForResize = null;
        if (mounted) _load();
      });
      _waitForResize = waiting;
    } else {
      await waiting.cancel();
    }
    if (mounted) {
      // Finished after the app left the screen: don't keep it
      if (PictureMemory.released.value) {
        _waitForResize?.cancel();
        _waitForResize = null;
        return;
      }
      if (bytes != null) {
        setState(() => _bytes = bytes);
      } else {
        setState(() => _imageNotFound = true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_bytes != null) {
      return ReleasablePicture(
          child: Image.memory(
        _bytes!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        cacheWidth: widget.cacheSize,
        // Keeps the picture up while it swaps to the small copy
        gaplessPlayback: true,
        errorBuilder: (_, __, ___) {
          return const Center(
            child: Icon(
              Icons.broken_image_rounded,
              size: 36,
            ),
          );
        },
      ));
    } else {
      if (_imageNotFound) {
        // Image not found
        return const Center(
          child: Icon(
            Icons.image_search_rounded,
            size: 36,
          ),
        );
      } else {
        // Placeholder while image loads
        return const SizedBox.expand();
      }
    }
  }
}
