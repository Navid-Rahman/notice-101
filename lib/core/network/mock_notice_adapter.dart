import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:notice_101/core/debug/debug_controls.dart';
import 'package:notice_101/core/storage/read_state_storage.dart';

/// Dio [HttpClientAdapter] serving mock notice endpoints from local JSON
/// with in-memory state, local storage persistence, and debug failure hooks.
class MockNoticeAdapter implements HttpClientAdapter {
  MockNoticeAdapter({
    required this.storage,
    required this.debugControls,
    this.fetchDelay = const Duration(seconds: 5),
    this.saveDelay = const Duration(milliseconds: 350),
    Future<String> Function()? loadAssetJson,
  }) : _loadAssetJson =
           loadAssetJson ??
           (() => rootBundle.loadString('assets/mock/notices.json'));

  final ReadStateStorage storage;
  final DebugControls debugControls;
  final Duration fetchDelay;
  final Duration saveDelay;
  final Future<String> Function() _loadAssetJson;

  List<Map<String, dynamic>>? _inMemoryNotices;

  Future<List<Map<String, dynamic>>> _ensureLoaded() async {
    if (_inMemoryNotices != null) return _inMemoryNotices!;

    final raw = await _loadAssetJson();
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final list = (decoded['notices'] as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();

    final overrides = storage.loadOverrides();
    for (final notice in list) {
      final id = notice['id'] as String;
      if (overrides.containsKey(id)) {
        notice['is_read'] = overrides[id];
      }
    }

    _inMemoryNotices = list;
    return _inMemoryNotices!;
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.path;
    final method = options.method.toUpperCase();

    if (method == 'GET' && path == '/notices') {
      await Future<void>.delayed(fetchDelay);

      if (debugControls.consumeFailNextLoad()) {
        return _jsonResponse(503, {'error': 'simulated_load_failure'});
      }

      if (debugControls.returnEmptyList) {
        return _jsonResponse(200, {
          'server_time': DateTime.now().toIso8601String(),
          'notices': <Map<String, dynamic>>[],
        });
      }

      final notices = await _ensureLoaded();
      final unreadOnly = options.queryParameters['filter'] == 'unread';
      final result = unreadOnly
          ? notices.where((n) => n['is_read'] == false).toList()
          : notices;

      return _jsonResponse(200, {
        'server_time': DateTime.now().toIso8601String(),
        'notices': result.map((n) => Map<String, dynamic>.from(n)).toList(),
      });
    }

    if (method == 'POST' && path == '/notices/read-all') {
      await Future<void>.delayed(saveDelay);

      if (debugControls.consumeFailNextSave()) {
        return _jsonResponse(500, {'error': 'simulated_save_failure'});
      }

      final notices = await _ensureLoaded();
      var updated = 0;
      final overrides = <String, bool>{};

      for (final notice in notices) {
        if (notice['is_read'] == false) {
          notice['is_read'] = true;
          overrides[notice['id'] as String] = true;
          updated++;
        }
      }
      if (overrides.isNotEmpty) {
        await storage.saveOverrides(overrides);
      }

      return _jsonResponse(200, {'updated': updated});
    }

    if (method == 'POST' && path == '/notices/reset') {
      await storage.clear();
      _inMemoryNotices = null;
      return _jsonResponse(200, {'reset': true});
    }

    final singleReadMatch = RegExp(r'^/notices/([^/]+)/(read|unread)$')
        .firstMatch(path);
    if (method == 'POST' && singleReadMatch != null) {
      await Future<void>.delayed(saveDelay);

      if (debugControls.consumeFailNextSave()) {
        return _jsonResponse(500, {'error': 'simulated_save_failure'});
      }

      final id = singleReadMatch.group(1)!;
      final isRead = singleReadMatch.group(2) == 'read';
      final notices = await _ensureLoaded();

      final index = notices.indexWhere((n) => n['id'] == id);
      if (index == -1) {
        return _jsonResponse(404, {'error': 'notice_not_found'});
      }

      notices[index]['is_read'] = isRead;
      await storage.saveOverride(id, isRead);

      return _jsonResponse(200, {'id': id, 'is_read': isRead});
    }

    return _jsonResponse(404, {'error': 'route_not_found'});
  }

  ResponseBody _jsonResponse(int statusCode, Map<String, dynamic> body) {
    return ResponseBody.fromString(
      jsonEncode(body),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
