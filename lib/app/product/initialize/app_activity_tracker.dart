import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:atelyam/app/data/service/auth_service.dart';
import 'package:atelyam/app/data/service/visit_tracker.dart';
import 'package:atelyam/app/modules/auth_view/controllers/auth_controller.dart';
import 'package:atelyam/app/product/initialize/firebase_analytics_service.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

/// Reports cumulative foreground seconds for one app process. Repeated reports
/// use the same session ID, so the server can keep the largest duration safely.
class AppActivityTracker with WidgetsBindingObserver {
  AppActivityTracker._();
  static final AppActivityTracker instance = AppActivityTracker._();

  final Stopwatch _foreground = Stopwatch();
  String? _sessionId;
  Timer? _timer;
  bool _observing = false;
  String? _analyticsUserId;
  String? _currentToken;

  Future<void> start() async {
    if (!_observing) {
      WidgetsBinding.instance.addObserver(this);
      _observing = true;
    }
    await onAuthenticated();
  }

  Future<void> onAuthenticated() async {
    _timer ??= Timer.periodic(
        const Duration(seconds: 30), (_) => unawaited(_report()),);
    unawaited(VisitTracker.instance.flush());
    final token = await Auth().getToken();
    if (token == null || token.isEmpty) {
      return;
    }
    if (_currentToken != token) {
      _currentToken = token;
      _sessionId = null;
      _foreground.reset();
      _analyticsUserId = null;
    }
    _sessionId ??= _newSessionId();
    _foreground.start();
    unawaited(_report());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(onAuthenticated());
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      _foreground.stop();
      _timer?.cancel();
      _timer = null;
      unawaited(_report());
    }
  }

  Future<void> stopForLogout() async {
    _foreground.stop();
    _timer?.cancel();
    _timer = null;
    await _report();
    _sessionId = null;
    _foreground.reset();
    _analyticsUserId = null;
    _currentToken = null;
    await FirebaseAnalyticsService.instance().setUserId(null);
    _timer ??= Timer.periodic(
        const Duration(seconds: 30), (_) => unawaited(_report()),);
  }

  Future<void> _report() async {
    unawaited(VisitTracker.instance.flush());
    final sessionId = _sessionId;
    if (sessionId == null) {
      return;
    }
    final token = await Auth().getToken();
    if (token == null || token.isEmpty) {
      return;
    }
    try {
      final base = Get.find<AuthController>().ipAddress.value;
      final response = await http
          .post(
            Uri.parse('$base/mobile/activity/'),
            headers: {
              HttpHeaders.contentTypeHeader: 'application/json; charset=UTF-8',
              HttpHeaders.authorizationHeader: 'Bearer $token',
            },
            body: jsonEncode({
              'session_id': sessionId,
              'duration_seconds': _foreground.elapsed.inSeconds,
            }),
          )
          .timeout(const Duration(seconds: 8));
      if (response.statusCode == 200 &&
          _currentToken == token &&
          _sessionId == sessionId) {
        final userId = jsonDecode(response.body)['user_id']?.toString();
        if (userId != null && userId != _analyticsUserId) {
          _analyticsUserId = userId;
          await FirebaseAnalyticsService.instance().setUserId(userId);
        }
      }
    } catch (_) {
      // The next heartbeat retries the same cumulative duration.
    }
  }

  String _newSessionId() {
    final random = Random.secure();
    return List<int>.generate(16, (_) => random.nextInt(256))
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();
  }
}
