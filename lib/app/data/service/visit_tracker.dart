import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:atelyam/app/data/service/auth_service.dart';
import 'package:atelyam/app/modules/auth_view/controllers/auth_controller.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

/// Counts screen entries, not widget rebuilds. Retries reuse the same event ID.
class VisitTracker {
  VisitTracker({
    required Future<String?> Function() readToken,
    required String Function() baseUrl,
    required List<dynamic> Function() readQueue,
    required Future<void> Function(List<Map<String, dynamic>>) writeQueue,
    String? Function()? readVisitorId,
    Future<void> Function(String)? writeVisitorId,
    http.Client? client,
    DateTime Function()? now,
  })  : _readToken = readToken,
        _baseUrl = baseUrl,
        _readQueue = readQueue,
        _writeQueue = writeQueue,
        _readVisitorId = readVisitorId,
        _writeVisitorId = writeVisitorId,
        _client = client ?? http.Client(),
        _now = now ?? DateTime.now;

  static final instance = VisitTracker(
    readToken: () => Auth().getToken(),
    baseUrl: () => Get.find<AuthController>().ipAddress.value,
    readQueue: () => GetStorage().read<List<dynamic>>('pendingVisitsV1') ?? [],
    writeQueue: (items) => GetStorage().write('pendingVisitsV1', items),
    readVisitorId: () => GetStorage().read<String>('visitInstallationV1'),
    writeVisitorId: (id) => GetStorage().write('visitInstallationV1', id),
  );
  static const _kinds = {
    'product',
    'business',
    'category',
    'business_category',
  };
  final Future<String?> Function() _readToken;
  final String Function() _baseUrl;
  final List<dynamic> Function() _readQueue;
  final Future<void> Function(List<Map<String, dynamic>>) _writeQueue;
  final String? Function()? _readVisitorId;
  final Future<void> Function(String)? _writeVisitorId;
  String? _visitorId;
  final http.Client _client;
  final DateTime Function() _now;
  final _random = Random.secure();
  Future<void> _storageWork = Future.value();
  Future<void>? _sending;

  String? _user(String? token) {
    try {
      if (token == null) {
        return null;
      }
      final payload = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(token.split('.')[1]))),
      );
      final id = payload['user_id']?.toString();
      final expiry = payload['exp'];
      if (expiry is num && expiry <= _now().millisecondsSinceEpoch / 1000) {
        return null;
      }
      return id != null && int.tryParse(id) != null ? id : null;
    } catch (_) {
      return null;
    }
  }

  Future<T> _edit<T>(Future<T> Function() action) {
    final next = _storageWork.then((_) => action());
    _storageWork =
        next.then<void>((_) {}, onError: (Object _, StackTrace __) {});
    return next;
  }

  List<Map<String, dynamic>> _pending(String owner, String server) {
    final oldest = _now().toUtc().subtract(const Duration(days: 7));
    return _readQueue()
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .where((item) {
      final time = DateTime.tryParse(item['occurred_at']?.toString() ?? '');
      return (item['_owner'] == owner || item['_owner'] == 'guest') &&
          item['_server'] == server &&
          time != null &&
          !time.isBefore(oldest) &&
          _kinds.contains(item['kind']) &&
          item['target_id'] is int &&
          RegExp(r'^[a-f0-9]{32}$')
              .hasMatch(item['event_id']?.toString() ?? '');
    }).toList();
  }

  Future<void> record(String kind, int targetId) async {
    try {
      if (!_kinds.contains(kind) || targetId < 1) {
        return;
      }
      final owner = _user(await _readToken()) ?? 'guest';
      final server = _baseUrl().replaceFirst(RegExp(r'/+$'), '');
      final event = <String, dynamic>{
        'event_id': List.generate(
          16,
          (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
        ).join(),
        'kind': kind,
        'target_id': targetId,
        'occurred_at': _now().toUtc().toIso8601String(),
        '_owner': owner,
        '_server': server,
      };
      await _edit(() async {
        _visitorId ??= _readVisitorId?.call();
        if (!RegExp(r'^[a-f0-9]{32}$').hasMatch(_visitorId ?? '')) {
          _visitorId = List.generate(16,
                  (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),)
              .join();
          await _writeVisitorId?.call(_visitorId!);
        }
        event['visitor_id'] = _visitorId;
        final pending = _pending(owner, server)..add(event);
        await _writeQueue(
          pending.length > 500
              ? pending.sublist(pending.length - 500)
              : pending,
        );
      });
      unawaited(flush());
    } catch (_) {
      // Analytics must never interrupt navigation or expose credentials in logs.
    }
  }

  Future<void> flush() =>
      _sending ??= _flush().whenComplete(() => _sending = null);

  Future<void> _flush() async {
    try {
      for (var page = 0; page < 10; page++) {
        final token = await _readToken();
        final owner = _user(token) ?? 'guest';
        final server = _baseUrl().replaceFirst(RegExp(r'/+$'), '');
        final batch = await _edit(() async {
          final pending = _pending(owner, server);
          await _writeQueue(pending);
          if (pending.isEmpty) {
            return <Map<String, dynamic>>[];
          }
          // Preserve guest status when an offline visitor subsequently signs in.
          return pending
              .where((event) => event['_owner'] == pending.first['_owner'])
              .take(50)
              .toList();
        });
        if (batch.isEmpty) {
          return;
        }
        final request =
            http.Request('POST', Uri.parse('$server/mobile/visits/'))
              ..followRedirects = false
              ..headers.addAll({
                'Content-Type': 'application/json',
                if (batch.first['_owner'] != 'guest')
                  'Authorization': 'Bearer $token',
              })
              ..body = jsonEncode({
                'events': batch
                    .map(
                      (event) => Map.of(event)
                        ..remove('_owner')
                        ..remove('_server'),
                    )
                    .toList(),
              });
        final response = await _client
            .send(request)
            .then(http.Response.fromStream)
            .timeout(const Duration(seconds: 8));
        final acknowledged = response.statusCode == 200;
        // Keep offline/server/auth failures for the next foreground heartbeat.
        // A malformed batch is discarded so later valid visits can still be delivered.
        if (!acknowledged && response.statusCode != 400) {
          return;
        }
        final sentIds = batch.map((e) => e['event_id']).toSet();
        await _edit(() async {
          final remaining = _readQueue()
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .where(
                (e) => !(e['_owner'] == batch.first['_owner'] &&
                    e['_server'] == server &&
                    sentIds.contains(e['event_id'])),
              )
              .toList();
          await _writeQueue(remaining);
        });
      }
    } catch (_) {
      // Retain the same event IDs; the server deduplicates a lost response on retry.
    }
  }

  void close() => _client.close();
}
