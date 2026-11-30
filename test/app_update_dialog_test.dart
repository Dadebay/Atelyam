import 'dart:async';
import 'dart:convert';

import 'package:atelyam/app/product/custom_widgets/app_update_alert.dart';
import 'package:atelyam/app/product/custom_widgets/app_update_dialog.dart';
import 'package:atelyam/app/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upgrader/upgrader.dart';

Widget shell(Widget child, {String language = 'tm', double scale = 1}) =>
    GetMaterialApp(
      locale: Locale(language),
      fallbackLocale: const Locale('en'),
      translations: MyTranslations(),
      theme: ThemeData(fontFamily: 'Gilroy'),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: child,
    );

void main() {
  setUp(() {
    Get.testMode = true;
    SharedPreferences.setMockInitialValues({});
    PackageInfo.setMockInitialValues(
        appName: 'Atelýam',
        packageName: 'com.gurbanow.atelyam',
        version: '9.0.6',
        buildNumber: '18',
        buildSignature: '',);
  });
  tearDown(Get.reset);

  testWidgets(
      'only newer store releases prompt; later snoozes; update opens the listing',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    String? opened;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/url_launcher'),
      (call) async {
        if (call.method == 'launch') {
          opened = (call.arguments as Map)['url'] as String;
        }
        return true;
      },
    );
    Future<Upgrader> store(String? version) async {
      final upgrader = Upgrader(
        upgraderOS: MockUpgraderOS(ios: true),
        client: MockClient((_) async => http.Response(
            jsonEncode({
              'resultCount': 1,
              'results': [
                {
                  'version': version,
                  'trackName': 'Atelýam',
                  'trackViewUrl': 'https://apps.apple.com/app/id123456789',
                  'bundleId': 'com.gurbanow.atelyam',
                }
              ],
            }),
            200,),),
      );
      await tester.runAsync(upgrader.initialize);
      addTearDown(upgrader.dispose);
      return upgrader;
    }

    for (final version in ['9.0.6', '9.0.5', null]) {
      final upgrader = await store(version);
      await tester.pumpWidget(shell(AppUpdateAlert(
          key: UniqueKey(),
          upgrader: upgrader,
          child: const Scaffold(body: Text('catalog')),),),);
      await tester.pumpAndSettle();
      expect(find.byType(AppUpdateDialog), findsNothing);
    }
    final newer = await store('9.0.7');
    await tester.pumpWidget(shell(AppUpdateAlert(
        key: UniqueKey(),
        upgrader: newer,
        child: const Scaffold(body: Text('catalog')),),),);
    await tester.pumpAndSettle();
    expect(find.text('9.0.7'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('app-update-later')));
    await tester.tap(find.byKey(const Key('app-update-later')));
    await tester.pumpAndSettle();
    expect(find.byType(AppUpdateDialog), findsNothing);
    expect(newer.shouldDisplayUpgrade(), isFalse);
    await tester.runAsync(Upgrader.clearSavedSettings);
    final again = await store('9.0.7');
    await tester.pumpWidget(shell(AppUpdateAlert(
        key: UniqueKey(),
        upgrader: again,
        child: const Scaffold(body: Text('catalog')),),),);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('app-update-now')));
    await tester.tap(find.byKey(const Key('app-update-now')));
    await tester.pumpAndSettle();
    expect(opened, 'https://apps.apple.com/app/id123456789');
    expect(find.byType(AppUpdateDialog), findsNothing);
  });

  testWidgets(
      'failed store launch can retry and repeated taps cannot launch twice',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final result = Completer<bool>();
    var calls = 0;
    await tester.pumpWidget(shell(Scaffold(
        body: AppUpdateDialog(
      installedVersion: '9.0.6',
      storeVersion: '9.0.7',
      onLater: () {},
      onUpdate: () {
        calls++;
        return calls == 1 ? result.future : Future.value(true);
      },
    ),),),);
    await tester.ensureVisible(find.byKey(const Key('app-update-now')));
    await tester.tap(find.byKey(const Key('app-update-now')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('app-update-now')));
    await tester.tap(find.byKey(const Key('app-update-now')));
    expect(calls, 1);
    result.complete(false);
    await tester.pumpAndSettle();
    expect(find.text('update_open_error'.tr), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('app-update-now')));
    await tester.tap(find.byKey(const Key('app-update-now')));
    await tester.pumpAndSettle();
    expect(calls, 2);
    expect(find.text('update_open_error'.tr), findsNothing);
  });

  testWidgets(
      'small screens, landscape, tablets and translated large text remain usable',
      (tester) async {
    for (final size in [
      const Size(320, 568),
      const Size(844, 390),
      const Size(820, 1180),
      const Size(1180, 820),
    ]) {
      await tester.binding.setSurfaceSize(size);
      for (final language in ['tm', 'tr', 'ru', 'en', 'ch', 'uz']) {
        unawaited(Get.updateLocale(Locale(language)));
        await tester.pumpWidget(shell(
            Scaffold(
                body: AppUpdateDialog(
              key: UniqueKey(),
              installedVersion: '9.0.6',
              storeVersion: '9.0.7',
              requiredUpdate: true,
              onUpdate: () async => true,
              onLater: () {},
            ),),
            language: language,
            scale: 1.6,),);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$language at $size');
        expect(find.byKey(const Key('app-update-later')), findsNothing);
        await tester.ensureVisible(find.byKey(const Key('app-update-now')));
        expect(find.text('update_title'), findsNothing);
      }
    }
    await tester.binding.setSurfaceSize(null);
  });
}
