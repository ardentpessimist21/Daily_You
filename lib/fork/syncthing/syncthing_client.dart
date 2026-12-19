// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

// Syncthing (3.7.0.86): talks to the Syncthing on this device through its
// own REST API (the same one its web page uses). Only this device's
// Syncthing, only on 127.0.0.1 / localhost, with the API key from
// Syncthing › Settings › General.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

class SyncthingFolder {
  const SyncthingFolder(this.id, this.label, this.path, this.deviceIds);

  final String id;
  final String label;
  final String path;
  final List<String> deviceIds;
}

class SyncthingDevice {
  const SyncthingDevice(this.id, this.name);

  final String id;
  final String name;
}

class SyncthingFolderStatus {
  const SyncthingFolderStatus({
    required this.state,
    required this.needFiles,
    required this.needBytes,
    required this.globalFiles,
  });

  /// idle, scanning, syncing, sync-preparing, error, …
  final String state;
  final int needFiles;
  final int needBytes;
  final int globalFiles;

  bool get upToDate => needFiles == 0 && state == 'idle';
}

class SyncthingException implements Exception {
  const SyncthingException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Wrong or missing API key.
class SyncthingUnauthorized extends SyncthingException {
  const SyncthingUnauthorized() : super('The API key was not accepted');
}

class SyncthingClient {
  SyncthingClient(String address, this.apiKey)
      : _bases = _candidates(address);

  final String apiKey;
  final List<Uri> _bases;
  Uri? _working;

  static const timeout = Duration(seconds: 4);

  /// "127.0.0.1:8384" tries https first (Syncthing-Fork) then http.
  static List<Uri> _candidates(String address) {
    var a = address.trim();
    if (a.isEmpty) a = '127.0.0.1:8384';
    if (a.endsWith('/')) a = a.substring(0, a.length - 1);
    if (a.startsWith('http://') || a.startsWith('https://')) {
      return [Uri.parse(a)];
    }
    return [Uri.parse('https://$a'), Uri.parse('http://$a')];
  }

  static bool isLoopback(String host) =>
      host == '127.0.0.1' || host == 'localhost' || host == '::1';

  HttpClient _client() {
    final client = HttpClient()..connectionTimeout = timeout;
    // Syncthing's own certificate is self-signed; trust it only on this
    // device
    client.badCertificateCallback = (cert, host, port) => isLoopback(host);
    return client;
  }

  Future<dynamic> _request(String method, String path,
      [Map<String, String>? query]) async {
    final bases = _working != null ? [_working!] : _bases;
    Object? lastError;
    for (final base in bases) {
      if (!isLoopback(base.host)) {
        throw const SyncthingException(
            'Only Syncthing on this device (127.0.0.1) can be used');
      }
      final client = _client();
      try {
        final uri = base.replace(
            path: '${base.path}$path',
            queryParameters: query == null || query.isEmpty ? null : query);
        final request = await client.openUrl(method, uri).timeout(timeout);
        request.headers.set('X-API-Key', apiKey);
        final response = await request.close().timeout(timeout);
        final body =
            await response.transform(utf8.decoder).join().timeout(timeout);
        if (response.statusCode == 401 || response.statusCode == 403) {
          throw const SyncthingUnauthorized();
        }
        if (response.statusCode >= 400) {
          throw SyncthingException('Syncthing answered ${response.statusCode}');
        }
        _working = base;
        if (body.trim().isEmpty) return null;
        return jsonDecode(body);
      } on SyncthingUnauthorized {
        _working = base;
        rethrow;
      } catch (error) {
        lastError = error;
      } finally {
        client.close(force: true);
      }
    }
    _working = null;
    if (lastError is SyncthingException) throw lastError;
    throw SyncthingException('Syncthing is not running ($lastError)');
  }

  Future<String> myId() async {
    final json = await _request('GET', '/rest/system/status') as Map;
    return json['myID'] as String;
  }

  Future<List<SyncthingFolder>> folders() async {
    final list = await _request('GET', '/rest/config/folders') as List;
    return [
      for (final f in list.cast<Map>())
        SyncthingFolder(
          f['id'] as String,
          (f['label'] as String?) ?? '',
          (f['path'] as String?) ?? '',
          [
            for (final d in ((f['devices'] as List?) ?? const []).cast<Map>())
              d['deviceID'] as String
          ],
        )
    ];
  }

  Future<List<SyncthingDevice>> devices() async {
    final list = await _request('GET', '/rest/config/devices') as List;
    return [
      for (final d in list.cast<Map>())
        SyncthingDevice(d['deviceID'] as String, (d['name'] as String?) ?? '')
    ];
  }

  /// Device IDs Syncthing is connected to right now.
  Future<Set<String>> connected() async {
    final json = await _request('GET', '/rest/system/connections') as Map;
    final connections = (json['connections'] as Map?) ?? const {};
    return {
      for (final entry in connections.entries)
        if ((entry.value as Map)['connected'] == true) entry.key as String
    };
  }

  Future<SyncthingFolderStatus> folderStatus(String folder) async {
    final json =
        await _request('GET', '/rest/db/status', {'folder': folder}) as Map;
    int n(String key) => (json[key] as num?)?.toInt() ?? 0;
    return SyncthingFolderStatus(
      state: (json['state'] as String?) ?? '',
      needFiles: n('needFiles') + n('needDeletes'),
      needBytes: n('needBytes'),
      globalFiles: n('globalFiles'),
    );
  }

  /// How far [device] has caught up with this folder, 0–100.
  Future<double> completion(String folder, String device) async {
    final json = await _request('GET', '/rest/db/completion',
        {'folder': folder, 'device': device}) as Map;
    return (json['completion'] as num?)?.toDouble() ?? 0;
  }

  /// Asks Syncthing to look at the folder now instead of waiting.
  Future<void> rescan(String folder, {String? sub}) =>
      _request('POST', '/rest/db/scan', {
        'folder': folder,
        if (sub != null) 'sub': sub,
      });
}

/// The sync folder as a path Syncthing would report: a plain path on
/// Windows, and on Android the folder behind a storage-access address
/// (content://…/tree/primary%3ADocuments%2FDaily%20You).
String? syncFolderPath(String? location) {
  if (location == null || location.isEmpty) return null;
  if (!location.startsWith('content://')) return location;
  final uri = Uri.parse(location);
  final segments = uri.pathSegments;
  final tree = segments.indexOf('tree');
  if (tree < 0 || tree + 1 >= segments.length) return null;
  final doc = Uri.decodeComponent(segments[tree + 1]);
  final colon = doc.indexOf(':');
  if (colon < 0) return null;
  final volume = doc.substring(0, colon);
  final rest = doc.substring(colon + 1);
  final root =
      volume == 'primary' ? '/storage/emulated/0' : '/storage/$volume';
  return rest.isEmpty ? root : '$root/$rest';
}

String _normalise(String path) {
  var p = path.replaceAll('\\', '/').trim();
  while (p.endsWith('/')) {
    p = p.substring(0, p.length - 1);
  }
  if (p.startsWith('/sdcard')) p = '/storage/emulated/0${p.substring(7)}';
  return p.toLowerCase();
}

/// The Syncthing folder that holds the journal, matched by its path.
SyncthingFolder? matchFolder(List<SyncthingFolder> folders, String? path) {
  if (path == null) return null;
  final want = _normalise(path);
  for (final f in folders) {
    if (_normalise(f.path) == want) return f;
  }
  // Same last two folder names (different mount names for one folder)
  List<String> tail(String p) {
    final parts = p.split('/').where((s) => s.isNotEmpty).toList();
    return parts.length <= 2 ? parts : parts.sublist(parts.length - 2);
  }

  final wantTail = tail(want).join('/');
  final matches = [
    for (final f in folders)
      if (tail(_normalise(f.path)).join('/') == wantTail) f
  ];
  return matches.length == 1 ? matches.first : null;
}
