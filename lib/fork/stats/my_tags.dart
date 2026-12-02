// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

import 'dart:convert';

import 'package:daily_you/config_provider.dart';
import 'package:daily_you/database/app_database.dart';
import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';

/// Statistics › My tags (3.7.0.76): your own list of tag tiles.
///
/// Kept in the app's settings and, when the journal syncs, also as
/// `daily_you.stats.json` in the sync folder, so the phone and PC share
/// one list. Whichever copy was changed last wins. Tag ids come from the
/// synced journal, so they match on both devices.
class MyTags {
  MyTags._();

  static const fileName = 'daily_you.stats.json';
  static final _logger = Logger('MyTags');

  /// Tag ids, in order; null until you customise for the first time.
  static final ValueNotifier<List<int>?> tags = ValueNotifier(_load().$1);

  /// "mostUsed" or "mine": which tiles Statistics shows.
  static final ValueNotifier<String> mode =
      ValueNotifier(ConfigProvider.instance.get(Settings.statsTagTiles));

  static (List<int>?, int) _load() =>
      _parse(ConfigProvider.instance.get(Settings.statsMyTags));

  static (List<int>?, int) _parse(String text) {
    if (text.isEmpty) return (null, 0);
    try {
      final json = jsonDecode(text) as Map<String, dynamic>;
      return (
        [for (final id in json['tags'] as List) (id as num).toInt()],
        (json['updated'] as num?)?.toInt() ?? 0,
      );
    } catch (_) {
      return (null, 0);
    }
  }

  static Future<void> setMode(String value) async {
    mode.value = value;
    await ConfigProvider.instance.set(Settings.statsTagTiles, value);
  }

  static Future<void> save(List<int> ids) async {
    final text = jsonEncode({
      'tags': ids,
      'updated': DateTime.now().millisecondsSinceEpoch,
    });
    tags.value = List.unmodifiable(ids);
    await ConfigProvider.instance.set(Settings.statsMyTags, text);
    final store = AppDatabase.instance.externalStore;
    if (store == null) return;
    try {
      await store.write(fileName, utf8.encode(text));
    } catch (error, stackTrace) {
      _logger.warning(
          'Could not save My tags to the sync folder', error, stackTrace);
    }
  }

  /// Takes the sync folder's list when it's newer than this device's.
  static Future<void> pull() async {
    final store = AppDatabase.instance.externalStore;
    if (store == null) return;
    try {
      if (!await store.exists(fileName)) return;
      final bytes = await store.read(fileName);
      if (bytes == null) return;
      final text = utf8.decode(bytes);
      final (theirs, theirTime) = _parse(text);
      if (theirs == null || theirTime <= _load().$2) return;
      await ConfigProvider.instance.set(Settings.statsMyTags, text);
      tags.value = List.unmodifiable(theirs);
    } catch (error, stackTrace) {
      _logger.warning(
          'Could not read My tags from the sync folder', error, stackTrace);
    }
  }

  @visibleForTesting
  static void reset() {
    tags.value = _load().$1;
    mode.value = ConfigProvider.instance.get(Settings.statsTagTiles);
  }
}
