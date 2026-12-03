// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

import 'package:daily_you/fork/picture_memory.dart';
import 'package:flutter/widgets.dart';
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
    PictureMemory.released.value = false;
  });
}
