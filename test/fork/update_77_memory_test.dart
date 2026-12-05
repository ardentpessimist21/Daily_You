// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

import 'package:daily_you/fork/picture_memory.dart';
import 'dart:convert';

import 'package:daily_you/widgets/local_image_cache.dart';
import 'package:daily_you/widgets/local_image_loader.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('pictures are let go while out of sight, back on return',
      (tester) async {
    PictureMemory.instance.start(android: true);
    expect(PaintingBinding.instance.imageCache.maximumSizeBytes, 40 << 20);
    await tester.pumpWidget(const Directionality(
      textDirection: TextDirection.ltr,
      child: ReleasablePicture(child: Text('photo')),
    ));
    expect(find.text('photo'), findsOneWidget);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    // Frames stop while hidden; the tiles drop their pictures with the
    // next frame Android draws (the snapshot it keeps for Recents)
    expect(PictureMemory.released.value, isTrue);
    expect(PaintingBinding.instance.imageCache.currentSize, 0);

    // Cleared again after 2 and 10 seconds, for photos still loading, and
    // each time Flutter is asked to tidy up
    final trims = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('daily_you/memory'), (call) async {
      trims.add(call.method);
      return null;
    });
    await tester.pump(const Duration(seconds: 11));
    expect(PaintingBinding.instance.imageCache.currentSize, 0);
    expect(trims, ['trim', 'trim']);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(find.text('photo'), findsOneWidget);
  });

  testWidgets('a released picture shows nothing', (tester) async {
    await tester.pumpWidget(const Directionality(
      textDirection: TextDirection.ltr,
      child: ReleasablePicture(child: Text('photo')),
    ));
    PictureMemory.released.value = true;
    await tester.pump();
    expect(find.text('photo'), findsNothing);
    PictureMemory.released.value = false;
    await tester.pump();
    expect(find.text('photo'), findsOneWidget);
  });

  testWidgets('low memory lets go too', (tester) async {
    PictureMemory.released.value = false;
    PictureMemory.instance.didHaveMemoryPressure();
    expect(PictureMemory.released.value, isTrue);
    await tester.pump(const Duration(seconds: 11));
    PictureMemory.released.value = false;
  });

  testWidgets('a photo tile loads nothing while out of sight (78)',
      (tester) async {
    // A tiny photo already in the small-copy cache
    final png = base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==');
    LocalImageCache.instance.imageCache.put(
        LocalImageCache.keyFor('photo.jpg', LocalImageCache.previewWidth), png);
    PictureMemory.released.value = true;
    await tester.pumpWidget(const MaterialApp(
      home: LocalImageLoader(imagePath: 'photo.jpg'),
    ));
    await tester.pump();
    await tester.pump();
    expect(find.byType(Image), findsNothing);

    PictureMemory.released.value = false;
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pump();
    expect(find.byType(Image), findsOneWidget);

    // Leaving again lets go of it
    PictureMemory.released.value = true;
    await tester.pump();
    expect(find.byType(Image), findsNothing);
    PictureMemory.released.value = false;
    LocalImageCache.instance.imageCache.clear();
  });
}
