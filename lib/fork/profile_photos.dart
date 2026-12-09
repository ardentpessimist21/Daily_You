// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:daily_you/config_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

enum ProfilePhotoKind { picture, cover }

/// One saved photo: the small cropped copy the header shows, the original it
/// was cropped from (so Adjust stays sharp), and how it was cropped.
class ProfilePhoto {
  const ProfilePhoto({
    required this.file,
    required this.original,
    required this.crop,
    required this.turns,
    this.lightTopLeft = false,
    this.lightTopRight = false,
  });

  final String file;
  final String original;

  /// The kept part of the (rotated) original, from 0 to 1 on each side.
  final Rect crop;

  /// Quarter turns clockwise.
  final int turns;

  /// Whether the cover's top corners are light, so the icons there go dark.
  final bool lightTopLeft;
  final bool lightTopRight;

  Map<String, dynamic> toJson() => {
        'file': file,
        'original': original,
        'crop': [crop.left, crop.top, crop.width, crop.height],
        'turns': turns,
        'lightTopLeft': lightTopLeft,
        'lightTopRight': lightTopRight,
      };

  static ProfilePhoto? fromJson(Object? json) {
    if (json is! Map) return null;
    final crop = json['crop'];
    if (json['file'] is! String || json['original'] is! String) return null;
    if (crop is! List || crop.length != 4) return null;
    final values = [for (final v in crop) (v as num).toDouble()];
    return ProfilePhoto(
      file: json['file'] as String,
      original: json['original'] as String,
      crop: Rect.fromLTWH(values[0], values[1], values[2], values[3]),
      turns: (json['turns'] as num?)?.toInt() ?? 0,
      lightTopLeft: json['lightTopLeft'] == true,
      lightTopRight: json['lightTopRight'] == true,
    );
  }
}

/// 3.7.0.80: the Home header's profile picture and cover photo. They live in
/// their own folder next to the journal, go into backups, and only the small
/// cropped copies are ever shown, to keep graphics memory low.
class ProfilePhotos {
  static const String folderName = 'Profile';

  /// The cover's shape (width / height); the header shows the middle of it.
  static const double coverAspect = 4 / 3;
  static const int coverWidth = 1080;
  static const int pictureSize = 400;

  /// Share of the cover's height that the compact header still shows.
  static const double compactBand = 0.6;

  /// Bumped whenever a photo changes, so the header reloads it.
  static final ValueNotifier<int> revision = ValueNotifier(0);

  static String? _folder;

  /// Finds the folder once; call before reading [fileFor].
  static Future<void> init() async {
    if (_folder != null) return;
    final base = await getApplicationSupportDirectory();
    final dir = Directory(p.join(base.path, folderName));
    if (!dir.existsSync()) dir.createSync(recursive: true);
    _folder = dir.path;
    revision.value++;
  }

  static Future<String> folder() async {
    await init();
    return _folder!;
  }

  static Map<String, dynamic> _all() {
    try {
      final decoded =
          json.decode(ConfigProvider.instance.get(Settings.profilePhotos));
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {}
    return {};
  }

  static ProfilePhoto? info(ProfilePhotoKind kind) =>
      ProfilePhoto.fromJson(_all()[kind.name]);

  /// The small cropped copy, or null when none is set (or not found yet).
  static File? fileFor(ProfilePhotoKind kind) {
    final folder = _folder;
    final photo = info(kind);
    if (folder == null || photo == null) return null;
    final file = File(p.join(folder, photo.file));
    return file.existsSync() ? file : null;
  }

  static Future<void> _save(ProfilePhotoKind kind, ProfilePhoto? photo) async {
    final all = _all();
    if (photo == null) {
      all.remove(kind.name);
    } else {
      all[kind.name] = photo.toJson();
    }
    await ConfigProvider.instance.set(Settings.profilePhotos, json.encode(all));
    revision.value++;
  }

  static Future<void> _deleteQuietly(String folder, String? name) async {
    if (name == null) return;
    try {
      final file = File(p.join(folder, name));
      if (await file.exists()) await file.delete();
    } catch (_) {}
  }

  static String _stamp() => DateTime.now().millisecondsSinceEpoch.toString();

  /// Pick a photo, crop it, and use it. Returns false when cancelled.
  static Future<bool> choose(
      BuildContext context, ProfilePhotoKind kind) async {
    final picked = await ImagePicker()
        .pickImage(source: ImageSource.gallery, requestFullMetadata: false);
    if (picked == null || !context.mounted) return false;
    final dir = await folder();
    final ext = p.extension(picked.path).toLowerCase();
    final originalName =
        '${kind.name}_original_${_stamp()}${ext.isEmpty ? '.jpg' : ext}';
    final original = File(p.join(dir, originalName));
    await File(picked.path).copy(original.path);
    if (!context.mounted) {
      await _deleteQuietly(dir, originalName);
      return false;
    }
    final done = await _cropAndSave(context, kind, original, null, 0);
    if (!done) {
      await _deleteQuietly(dir, originalName);
      return false;
    }
    return true;
  }

  /// Re-crop the current photo from its original.
  static Future<bool> adjust(
      BuildContext context, ProfilePhotoKind kind) async {
    final photo = info(kind);
    if (photo == null) return false;
    final original = File(p.join(await folder(), photo.original));
    if (!await original.exists() || !context.mounted) return false;
    return _cropAndSave(context, kind, original, photo.crop, photo.turns);
  }

  /// Deletes the photo and its original.
  static Future<void> remove(ProfilePhotoKind kind) async {
    final photo = info(kind);
    final dir = await folder();
    await _save(kind, null);
    await _deleteQuietly(dir, photo?.file);
    await _deleteQuietly(dir, photo?.original);
  }

  static Future<bool> _cropAndSave(BuildContext context, ProfilePhotoKind kind,
      File original, Rect? crop, int turns) async {
    final result = await Navigator.of(context).push<(Rect, int)>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => ProfilePhotoCropPage(
            original: original, kind: kind, crop: crop, turns: turns),
      ),
    );
    if (result == null) return false;
    final (newCrop, newTurns) = result;
    final cover = kind == ProfilePhotoKind.cover;
    final outW = cover ? coverWidth : pictureSize;
    final outH = cover ? (coverWidth / coverAspect).round() : pictureSize;
    final rendered =
        await _render(original.path, newCrop, newTurns, outW, outH);
    if (rendered == null) return false;

    final dir = await folder();
    final old = info(kind);
    final name = '${kind.name}_${_stamp()}.jpg';
    await File(p.join(dir, name)).writeAsBytes(rendered.jpg, flush: true);
    await _save(
      kind,
      ProfilePhoto(
        file: name,
        original: p.basename(original.path),
        crop: newCrop,
        turns: newTurns,
        lightTopLeft: rendered.lightTopLeft,
        lightTopRight: rendered.lightTopRight,
      ),
    );
    // Old cropped copy, and the old original when a new photo replaced it
    if (old != null) {
      await _deleteQuietly(dir, old.file);
      if (old.original != p.basename(original.path)) {
        await _deleteQuietly(dir, old.original);
      }
    }
    return true;
  }

  /// Cuts [crop] out of the original (turned [turns] times) at [outW]×[outH],
  /// using the engine's decoder so photo orientation matches what was shown.
  @visibleForTesting
  static Future<Uint8List?> renderForTest(
          String path, Rect crop, int turns, int outW, int outH) async =>
      (await _render(path, crop, turns, outW, outH))?.jpg;

  static Future<_Rendered?> _render(
      String path, Rect crop, int turns, int outW, int outH) async {
    try {
      final bytes = await File(path).readAsBytes();
      final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
      final codec =
          await ui.instantiateImageCodecWithSize(buffer, getTargetSize: (w, h) {
        final scale = math.min(1.0, 2400 / math.max(w, h));
        return ui.TargetImageSize(
            width: (w * scale).round(), height: (h * scale).round());
      });
      final frame = await codec.getNextFrame();
      codec.dispose();
      final image = frame.image;
      final iw = image.width.toDouble();
      final ih = image.height.toDouble();
      final odd = turns.isOdd;
      final rw = odd ? ih : iw;
      final rh = odd ? iw : ih;
      final cx = crop.left * rw;
      final cy = crop.top * rh;
      final cw = crop.width * rw;
      final ch = crop.height * rh;

      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.scale(outW / cw, outH / ch);
      canvas.translate(-cx, -cy);
      switch (turns % 4) {
        case 1:
          canvas.translate(ih, 0);
          canvas.rotate(math.pi / 2);
        case 2:
          canvas.translate(iw, ih);
          canvas.rotate(math.pi);
        case 3:
          canvas.translate(0, iw);
          canvas.rotate(3 * math.pi / 2);
      }
      canvas.drawImage(
          image, Offset.zero, Paint()..filterQuality = FilterQuality.high);
      final picture = recorder.endRecording();
      final out = await picture.toImage(outW, outH);
      picture.dispose();
      image.dispose();
      final raw = await out.toByteData(format: ui.ImageByteFormat.rawRgba);
      out.dispose();
      if (raw == null) return null;
      return await compute(_encode, (raw.buffer.asUint8List(), outW, outH));
    } catch (_) {
      return null;
    }
  }
}

class _Rendered {
  const _Rendered(this.jpg, this.lightTopLeft, this.lightTopRight);
  final Uint8List jpg;
  final bool lightTopLeft;
  final bool lightTopRight;
}

_Rendered _encode((Uint8List, int, int) args) {
  final (rgba, w, h) = args;
  final image = img.Image.fromBytes(
      width: w,
      height: h,
      bytes: rgba.buffer,
      numChannels: 4,
      order: img.ChannelOrder.rgba);

  // How light the corners behind the top icons are
  bool light(int x0, int x1) {
    var total = 0.0;
    var count = 0;
    final y1 = (h * 0.2).round();
    for (var y = 0; y < y1; y += 2) {
      for (var x = x0; x < x1; x += 2) {
        final i = (y * w + x) * 4;
        total += 0.2126 * rgba[i] + 0.7152 * rgba[i + 1] + 0.0722 * rgba[i + 2];
        count++;
      }
    }
    return count > 0 && total / count > 150;
  }

  final corner = (w * 0.18).round();
  return _Rendered(
    Uint8List.fromList(img.encodeJpg(image, quality: 88)),
    light(0, corner),
    light(w - corner, w),
  );
}

/// Pinch and drag a photo inside a circle (picture) or the header's shape
/// (cover); ⟳ turns it a quarter. Returns the kept part and the turns.
class ProfilePhotoCropPage extends StatefulWidget {
  const ProfilePhotoCropPage({
    super.key,
    required this.original,
    required this.kind,
    this.crop,
    this.turns = 0,
  });

  final File original;
  final ProfilePhotoKind kind;
  final Rect? crop;
  final int turns;

  @override
  State<ProfilePhotoCropPage> createState() => _ProfilePhotoCropPageState();
}

class _ProfilePhotoCropPageState extends State<ProfilePhotoCropPage> {
  ImageStream? _stream;
  ImageStreamListener? _listener;
  ImageInfo? _info;
  bool _failed = false;
  bool _saving = false;

  late int _turns = widget.turns;
  Rect? _pendingCrop;

  // Image size (after turning), scale and top-left inside the frame
  double _scale = 1;
  Offset _offset = Offset.zero;
  Size _frame = Size.zero;
  bool _placed = false;

  double _startScale = 1;
  Offset _startOffset = Offset.zero;
  Offset _startFocal = Offset.zero;

  bool get _isCover => widget.kind == ProfilePhotoKind.cover;
  double get _aspect => _isCover ? ProfilePhotos.coverAspect : 1;

  @override
  void initState() {
    super.initState();
    _pendingCrop = widget.crop;
    final provider = ResizeImage(FileImage(widget.original),
        width: 1600, height: 1600, policy: ResizeImagePolicy.fit);
    _stream = provider.resolve(ImageConfiguration.empty);
    _listener = ImageStreamListener((info, _) {
      if (!mounted) {
        info.dispose();
        return;
      }
      setState(() {
        _info?.dispose();
        _info = info;
      });
    }, onError: (_, __) {
      if (mounted) setState(() => _failed = true);
    });
    _stream!.addListener(_listener!);
  }

  @override
  void dispose() {
    if (_listener != null) _stream?.removeListener(_listener!);
    _info?.dispose();
    super.dispose();
  }

  Size get _turned {
    final image = _info!.image;
    final w = image.width.toDouble();
    final h = image.height.toDouble();
    return _turns.isOdd ? Size(h, w) : Size(w, h);
  }

  double get _minScale {
    final size = _turned;
    return math.max(_frame.width / size.width, _frame.height / size.height);
  }

  Offset _clamp(Offset offset, double scale) {
    final size = _turned * scale;
    return Offset(
      offset.dx.clamp(_frame.width - size.width, 0.0),
      offset.dy.clamp(_frame.height - size.height, 0.0),
    );
  }

  void _place() {
    final size = _turned;
    final crop = _pendingCrop;
    _pendingCrop = null;
    if (crop != null && crop.width > 0) {
      _scale = math.max(_minScale, _frame.width / (crop.width * size.width));
      _offset = _clamp(
          Offset(-crop.left * size.width * _scale,
              -crop.top * size.height * _scale),
          _scale);
    } else {
      _scale = _minScale;
      _offset = Offset((_frame.width - size.width * _scale) / 2,
          (_frame.height - size.height * _scale) / 2);
    }
    _placed = true;
  }

  void _zoom(double scale, Offset focal) {
    final next = scale.clamp(_minScale, _minScale * 8);
    final point = (focal - _offset) / _scale;
    setState(() {
      _offset = _clamp(focal - point * next, next);
      _scale = next;
    });
  }

  void _turn() => setState(() {
        _turns = (_turns + 1) % 4;
        _place();
      });

  Rect get _result {
    final size = _turned * _scale;
    return Rect.fromLTWH(
      -_offset.dx / size.width,
      -_offset.dy / size.height,
      _frame.width / size.width,
      _frame.height / size.height,
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = _isCover ? 'Crop cover photo' : 'Crop profile picture';
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(title),
        actions: [
          IconButton(
            tooltip: 'Rotate',
            icon: const Icon(Icons.rotate_90_degrees_cw_rounded),
            onPressed: _info == null ? null : _turn,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(child: _buildCanvas()),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              child: Text(
                _isCover
                    ? 'Pinch and drag. The dashed lines show what the compact header keeps.'
                    : 'Pinch and drag to place your face in the circle.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(foregroundColor: Colors.white),
                    child: Text(
                        MaterialLocalizations.of(context).cancelButtonLabel),
                  ),
                  const Spacer(),
                  FilledButton(
                    onPressed: _info == null || _saving
                        ? null
                        : () {
                            setState(() => _saving = true);
                            Navigator.of(context).pop((_result, _turns));
                          },
                    child: const Text('Done'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCanvas() {
    if (_failed) {
      return const Center(
        child: Text("This photo couldn't be opened.",
            style: TextStyle(color: Colors.white70)),
      );
    }
    final info = _info;
    if (info == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return LayoutBuilder(builder: (context, constraints) {
      final maxW = constraints.maxWidth - 32;
      final maxH = constraints.maxHeight - 32;
      var fw = maxW;
      var fh = fw / _aspect;
      if (fh > maxH) {
        fh = maxH;
        fw = fh * _aspect;
      }
      final frame = Size(fw, fh);
      if (frame != _frame) {
        final keep = _placed ? _result : null;
        _frame = frame;
        _pendingCrop ??= keep;
        _place();
      } else if (!_placed) {
        _place();
      }
      final frameRect = Rect.fromLTWH((constraints.maxWidth - fw) / 2,
          (constraints.maxHeight - fh) / 2, fw, fh);
      final size = _turned * _scale;

      return Listener(
        onPointerSignal: (event) {
          if (event is PointerScrollEvent) {
            final factor = math.exp(-event.scrollDelta.dy / 400);
            _zoom(_scale * factor, event.localPosition - frameRect.topLeft);
          }
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onScaleStart: (details) {
            _startScale = _scale;
            _startOffset = _offset;
            _startFocal = details.localFocalPoint - frameRect.topLeft;
          },
          onScaleUpdate: (details) {
            final focal = details.localFocalPoint - frameRect.topLeft;
            final next =
                (_startScale * details.scale).clamp(_minScale, _minScale * 8);
            final point = (_startFocal - _startOffset) / _startScale;
            setState(() {
              _scale = next;
              _offset = _clamp(focal - point * next, next);
            });
          },
          child: Stack(
            children: [
              Positioned(
                left: frameRect.left + _offset.dx,
                top: frameRect.top + _offset.dy,
                width: size.width,
                height: size.height,
                child: RotatedBox(
                  quarterTurns: _turns,
                  child: RawImage(image: info.image, fit: BoxFit.fill),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _CropOverlay(
                        frame: frameRect, circle: !_isCover, band: _isCover),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _CropOverlay extends CustomPainter {
  const _CropOverlay(
      {required this.frame, required this.circle, required this.band});

  final Rect frame;
  final bool circle;
  final bool band;

  @override
  void paint(Canvas canvas, Size size) {
    final hole = Path();
    if (circle) {
      hole.addOval(frame);
    } else {
      hole.addRect(frame);
    }
    // Everything outside the frame is dimmed
    final shade = Path.combine(
        PathOperation.difference, Path()..addRect(Offset.zero & size), hole);
    canvas.drawPath(
        shade, Paint()..color = Colors.black.withValues(alpha: 0.6));
    canvas.drawPath(
        hole,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = Colors.white);

    if (band) {
      final gap = frame.height * (1 - ProfilePhotos.compactBand) / 2;
      final paint = Paint()
        ..strokeWidth = 1.5
        ..color = Colors.white.withValues(alpha: 0.85);
      for (final y in [frame.top + gap, frame.bottom - gap]) {
        for (var x = frame.left; x < frame.right; x += 12) {
          canvas.drawLine(
              Offset(x, y), Offset(math.min(x + 6, frame.right), y), paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_CropOverlay old) =>
      old.frame != frame || old.circle != circle || old.band != band;
}
