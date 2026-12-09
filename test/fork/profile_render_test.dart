import 'dart:io';
import 'dart:ui';

import 'package:daily_you/fork/profile_photos.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('crop fills the output with the photo, no blank edges', () async {
    final src = img.Image(width: 1200, height: 900);
    img.fill(src, color: img.ColorRgb8(200, 30, 30));
    final f = File('${Directory.systemTemp.path}/src.jpg')
      ..writeAsBytesSync(img.encodeJpg(src));
    for (final turns in [0, 1]) {
      final out = await ProfilePhotos.renderForTest(
          f.path, const Rect.fromLTWH(0.1, 0.1, 0.6, 0.6), turns, 400, 400);
      final d = img.decodeJpg(out!)!;
      for (final (x, y) in [
        (2, 2),
        (200, 2),
        (2, 200),
        (398, 398),
        (200, 200)
      ]) {
        final p = d.getPixel(x, y);
        expect(p.r, greaterThan(180), reason: 'turns $turns at ($x, $y)');
        expect(p.g, lessThan(60), reason: 'turns $turns at ($x, $y)');
      }
    }
  });
}
