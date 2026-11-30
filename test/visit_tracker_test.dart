import 'dart:convert';

import 'package:atelyam/app/data/service/visit_tracker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

String token(int user) => 'header.${base64Url.encode(
      utf8.encode(
        jsonEncode({
          'user_id': user,
        }),
      ),
    )}.signature';

void main() {
  test(
      'guest identity survives restart and guest queue stays anonymous after login',
      () async {
    var queue = <Map<String, dynamic>>[];
    String? identity;
    String? currentToken;
    var available = false;
    final sent = <http.Request>[];
    VisitTracker create() => VisitTracker(
          readToken: () async => currentToken,
          baseUrl: () => 'http://test.local',
          readQueue: () => queue,
          writeQueue: (items) async => queue = items,
          readVisitorId: () => identity,
          writeVisitorId: (id) async => identity = id,
          client: MockClient((request) async {
            sent.add(request);
            return http.Response('{}', available ? 200 : 503);
          }),
        );
    final guest = create();
    await guest.record('business', 1);
    await guest.flush();
    final guestIdentity = identity;
    final eventId = queue.single['event_id'];
    expect(guestIdentity, matches(r'^[a-f0-9]{32}$'));
    expect(sent.last.headers.containsKey('authorization'), isFalse);
    guest.close();
    final restarted = create();
    addTearDown(restarted.close);
    currentToken = token(5);
    await restarted.record('product', 10);
    await restarted.flush();
    expect(queue.length, 2);
    expect(queue.map((e) => e['visitor_id']).toSet(), {guestIdentity});
    sent.clear();
    available = true;
    await restarted.flush();
    expect(queue, isEmpty);
    expect(sent.length, 2);
    expect(sent.first.headers.containsKey('authorization'), isFalse);
    expect(jsonDecode(sent.first.body)['events'][0]['event_id'], eventId);
    expect(sent.last.headers['authorization'], 'Bearer $currentToken');
  });

  test(
      'expired login records anonymous visits without sending expired credentials',
      () async {
    var queue = <Map<String, dynamic>>[];
    final tracker = VisitTracker(
      readToken: () async => 'header.${base64Url.encode(utf8.encode(jsonEncode({
            'user_id': 2,
            'exp': 1,
          }),),)}.signature',
      baseUrl: () => 'http://test.local',
      readQueue: () => queue,
      writeQueue: (items) async => queue = items,
      client: MockClient((request) async {
        expect(request.headers.containsKey('authorization'), isFalse);
        expect(jsonDecode(request.body)['events'][0]['visitor_id'], isNotNull);
        return http.Response('{}', 200);
      }),
    );
    addTearDown(tracker.close);
    await tracker.record('category', 3);
    await tracker.flush();
    expect(queue, isEmpty);
  });

  test('retry keeps event ids; true repeat visits receive separate ids',
      () async {
    var queue = <Map<String, dynamic>>[];
    var available = false;
    final payloads = <List<dynamic>>[];
    final tracker = VisitTracker(
      readToken: () async => token(1),
      baseUrl: () => 'http://test.local',
      readQueue: () => queue,
      writeQueue: (items) async => queue = items,
      client: MockClient((request) async {
        expect(request.url.path, '/mobile/visits/');
        expect(request.followRedirects, isFalse);
        final events = jsonDecode(request.body)['events'] as List<dynamic>;
        expect(events.first.containsKey('_owner'), isFalse);
        payloads.add(events);
        return http.Response('{}', available ? 200 : 503);
      }),
    );
    addTearDown(tracker.close);
    await tracker.record('product', 10);
    await tracker.flush();
    final first = queue.single['event_id'];
    await tracker.record('product', 10);
    await tracker.flush();
    expect(queue.length, 2);
    expect(queue.last['event_id'], isNot(first));
    available = true;
    await tracker.flush();
    expect(queue, isEmpty);
    expect(payloads.last.first['event_id'], first);
  });

  test('queued visits never cross account or server boundaries', () async {
    var queue = <Map<String, dynamic>>[];
    String? currentToken = token(1);
    var server = 'http://first.local';
    final sent = <Map<String, dynamic>>[];
    final tracker = VisitTracker(
      readToken: () async => currentToken,
      baseUrl: () => server,
      readQueue: () => queue,
      writeQueue: (items) async => queue = items,
      client: MockClient((request) async {
        sent.add(jsonDecode(request.body));
        return http.Response('{}', 503);
      }),
    );
    addTearDown(tracker.close);
    await tracker.record('business', 1);
    await tracker.flush();
    currentToken = token(2);
    await tracker.record('business', 2);
    await tracker.flush();
    expect(queue.single['target_id'], 2);
    expect((sent.last['events'] as List).single['target_id'], 2);
    server = 'http://second.local';
    await tracker.record('category', 3);
    await tracker.flush();
    expect(queue.single['target_id'], 3);
    currentToken = null;
    final count = sent.length;
    await tracker.record('product', 4);
    await tracker.flush();
    expect(sent.length, greaterThan(count));
    expect(queue.single['_owner'], 'guest');
  });

  test('expired records are removed and simultaneous records are not lost',
      () async {
    var queue = <Map<String, dynamic>>[];
    var now = DateTime.utc(2026, 11, 29);
    final tracker = VisitTracker(
      readToken: () async => token(1),
      baseUrl: () => 'http://test.local',
      readQueue: () => queue,
      writeQueue: (items) async => queue = items,
      now: () => now,
      client: MockClient((_) async => http.Response('{}', 503)),
    );
    addTearDown(tracker.close);
    await Future.wait(
      List.generate(10, (i) => tracker.record('product', i + 1)),
    );
    await tracker.flush();
    expect(queue.length, 10);
    now = now.add(const Duration(days: 8));
    await tracker.record('business_category', 15);
    await tracker.flush();
    expect(queue.length, 1);
    expect(queue.single['kind'], 'business_category');
  });
}
