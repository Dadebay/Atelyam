import 'dart:io';
import 'dart:ui' as ui;

import 'package:atelyam/app/data/models/category_model.dart';
import 'package:atelyam/app/data/models/product_model.dart';
import 'package:atelyam/app/modules/auth_view/controllers/auth_controller.dart';
import 'package:atelyam/app/modules/category_view/components/category_card.dart';
import 'package:atelyam/app/modules/category_view/components/category_hero_image.dart';
import 'package:atelyam/app/modules/category_view/controllers/category_controller.dart';
import 'package:atelyam/app/modules/category_view/views/category_products_view.dart';
import 'package:atelyam/app/modules/settings_view/controllers/settings_controller.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class _Categories extends CategoryController {
  @override
  void initializeProducts(int hashtagId) {
    allProducts.assignAll([
      ProductModel.fromJson({
        'id': 1,
        'name': 'Category product',
        'img': '/hero.png',
        'price': '100',
      }),
    ]);
  }
}

class _Settings extends NewSettingsPageController {
  // Skip account/network initialization in this navigation test.
  @override
  // ignore: must_call_super
  void onInit() {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
      'Category Hero preserves crop and lands above products on push/pop',
      (tester) async {
    Get.testMode = true;
    final storage = Directory.systemTemp.createTempSync('category-hero-test-');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => storage.path,
    );
    await tester.runAsync(() async {
      await GetStorage('GetStorage', storage.path).initStorage;
    });
    addTearDown(() async {
      Get.reset();
      await tester.binding.setSurfaceSize(null);
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      storage.deleteSync(recursive: true);
    });

    final auth = Get.put(AuthController());
    auth.ipAddress.value = 'http://category.test';
    Get.put<CategoryController>(_Categories(), permanent: true);
    Get.put<NewSettingsPageController>(_Settings());
    await tester.runAsync(() async {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.drawRect(
        const Rect.fromLTWH(0, 0, 600, 1000),
        Paint()..color = Colors.green,
      );
      canvas.drawRect(
        const Rect.fromLTWH(0, 300, 600, 200),
        Paint()..color = Colors.orange,
      );
      final picture = recorder.endRecording();
      final image = await picture.toImage(600, 1000);
      picture.dispose();
      PaintingBinding.instance.imageCache.putIfAbsent(
        const CachedNetworkImageProvider('http://category.test/hero.png'),
        () => OneFrameImageStreamCompleter(
          Future.value(ImageInfo(image: image)),
        ),
      );
    });

    for (final width in [414.0, 768.0]) {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 896);
      await tester.binding.setSurfaceSize(Size(width, 896));
      final navigator = GlobalKey<NavigatorState>();
      final scroll = ScrollController();
      final category = CategoryModel(
        id: 7,
        name: 'Köýnekler',
        count: 24,
        logo: '/hero.png',
      );
      await tester.pumpWidget(
        GetMaterialApp(
          key: ValueKey(width),
          navigatorKey: navigator,
          home: Scaffold(
            body: ListView(
              controller: scroll,
              padding: const EdgeInsets.all(16),
              children: [
                const SizedBox(height: 250),
                SizedBox(
                  height: 200,
                  child: CategoryCard(
                    categoryModel: category,
                    onTap: () {
                      navigator.currentState!.push(
                        PageRouteBuilder<void>(
                          transitionDuration: const Duration(milliseconds: 360),
                          reverseTransitionDuration:
                              const Duration(milliseconds: 360),
                          pageBuilder: (_, __, ___) =>
                              CategoryProductView(categoryModel: category),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 900),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      scroll.jumpTo(120);
      await tester.pump();
      final sourceImage = find.descendant(
        of: find.byType(CategoryCard),
        matching: find.byType(CachedNetworkImage),
      );
      final cropBefore = tester.getRect(sourceImage);

      await tester.tap(find.byType(CategoryCard));
      await tester.pump();
      await tester.pump();
      final flight = find.byKey(const ValueKey('category-hero-flight'));
      expect(flight, findsOneWidget, reason: 'Hero remains enabled');
      expect(
        find.descendant(of: flight, matching: find.byType(Text)),
        findsNothing,
        reason: 'Card labels do not fly over the product grid',
      );
      expect(
        find.descendant(of: flight, matching: find.byType(Flow)),
        findsNothing,
        reason: 'Parallax does not follow the list in flight',
      );
      final flyingImage = find.descendant(
        of: flight,
        matching: find.byType(CachedNetworkImage),
      );
      final cropAtStart = tester.getRect(flyingImage);
      expect(cropAtStart.top, closeTo(cropBefore.top, 1));
      expect(cropAtStart.height, closeTo(cropBefore.height, 1));
      for (var frame = 0; frame < 11; frame++) {
        await tester.pump(const Duration(milliseconds: 40));
        expect(
          tester.takeException(),
          isNull,
          reason: 'Push frame $frame at width $width',
        );
      }
      await tester.pump();
      expect(flight, findsNothing);
      expect(find.text('Category product'), findsOneWidget);
      final target = find.byType(CategoryHeroImage);
      final header = tester.getRect(target);
      expect(
        header.height,
        closeTo(896 * 0.15, 1),
        reason: 'Hero matches the visible header, not an occluded image',
      );
      final productTop = tester.getTopLeft(find.text('Category product')).dy;
      expect(header.bottom, lessThan(productTop));

      navigator.currentState!.pop();
      await tester.pump();
      await tester.pump();
      expect(flight, findsOneWidget);
      for (var frame = 0; frame < 11; frame++) {
        await tester.pump(const Duration(milliseconds: 40));
        expect(
          tester.takeException(),
          isNull,
          reason: 'Pop frame $frame at width $width',
        );
      }
      await tester.pump();
      final cropAfter = tester.getRect(sourceImage);
      expect(cropAfter.top, closeTo(cropBefore.top, 1));
      expect(cropAfter.height, closeTo(cropBefore.height, 1));
      await tester.pumpWidget(const SizedBox.shrink());
      scroll.dispose();
    }
  });
}
