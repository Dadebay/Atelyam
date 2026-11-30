import 'dart:async';
import 'dart:io';

import 'package:atelyam/app/data/models/banner_model.dart';
import 'package:atelyam/app/data/models/business_category_model.dart';
import 'package:atelyam/app/data/models/hashtag_model.dart';
import 'package:atelyam/app/modules/auth_view/controllers/auth_controller.dart';
import 'package:atelyam/app/modules/home_view/components/business_category_view/all_business_users_view.dart';
import 'package:atelyam/app/modules/home_view/components/business_category_view/business_category_view.dart';
import 'package:atelyam/app/modules/home_view/controllers/business_category_controller.dart';
import 'package:atelyam/app/modules/home_view/controllers/home_controller.dart';
import 'package:atelyam/app/modules/home_view/views/home_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class _Home extends HomeController {
  // Keep unrelated requests pending instead of starting real network calls.
  @override
  // ignore: must_call_super
  void onInit() {
    bannersFuture = Completer<List<BannerModel>>().future.obs;
    hashtagsFuture = Completer<List<HashtagModel>>().future.obs;
    categoriesFuture = Future<List<BusinessCategoryModel>?>.value([
      BusinessCategoryModel(
        id: 15,
        name: 'Tikinçilik',
        place: 1,
        created: '',
        img: '',
      ),
      BusinessCategoryModel(
        id: 13,
        name: 'Matalar',
        place: 2,
        created: '',
        img: '',
      ),
    ]).obs;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Home shows business types while banners and products still load',
      (tester) async {
    Get.testMode = true;
    final storage = Directory.systemTemp.createTempSync('home-business-test-');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => storage.path,
    );
    await tester
        .runAsync(() => GetStorage('GetStorage', storage.path).initStorage);
    addTearDown(() async {
      Get.reset();
      await tester.binding.setSurfaceSize(null);
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      storage.deleteSync(recursive: true);
    });
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(414, 896);
    await tester.binding.setSurfaceSize(const Size(414, 896));
    Get.put(AuthController()).ipAddress.value = 'http://home.test';
    Get.put<HomeController>(_Home());
    Get.put(BusinessCategoryController());
    await tester
        .pumpWidget(const GetMaterialApp(home: Scaffold(body: HomeView())));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(BusinessCategoryView), findsOneWidget);
    expect(find.text('Tikinçilik'), findsOneWidget);
    expect(find.text('Matalar'), findsOneWidget);
    expect(tester.getBottomLeft(find.text('Tikinçilik')).dy, lessThan(896));
    await tester.tap(find.text('Tikinçilik'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(AllBusinessUsersView), findsOneWidget);
    expect(
      tester
          .widget<AllBusinessUsersView>(find.byType(AllBusinessUsersView))
          .categoryId,
      15,
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
