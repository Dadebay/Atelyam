import 'package:atelyam/app/modules/auth_view/controllers/auth_controller.dart';
import 'package:atelyam/app/modules/auth_view/views/auth_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  testWidgets('Auth panel stays compact and scrolls above the keyboard',
      (tester) async {
    Get.testMode = true;
    Get.put(AuthController());
    addTearDown(() {
      Get.reset();
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.view.resetViewInsets();
    });
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(414, 896);
    await tester.pumpWidget(const GetMaterialApp(home: AuthView()));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final panel = find.byKey(const ValueKey('auth-form-panel'));
    expect(tester.getSize(panel).height, lessThan(896 * 0.6));
    expect(tester.getBottomLeft(panel).dy, closeTo(896, 1));
    expect(
      find.text('register'),
      findsOneWidget,
      reason: 'Registration is available through the top segment only',
    );
    expect(find.byType(FilledButton), findsOneWidget);
    await tester.enterText(find.byType(TextField), '65123456');
    tester.testTextInput.hide();
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    final loginHeight = tester.getSize(panel).height;

    await tester.tap(find.text('register'));
    await tester.pump();
    final openingHeights = <double>[];
    for (var frame = 0; frame < 10; frame++) {
      await tester.pump(const Duration(milliseconds: 30));
      openingHeights.add(tester.getSize(panel).height);
      expect(tester.takeException(), isNull);
      expect(tester.getBottomLeft(panel).dy, closeTo(896, 1));
    }
    final signupHeight = openingHeights.last;
    expect(signupHeight, greaterThan(loginHeight));
    expect(
        openingHeights.any(
            (height) => height > loginHeight + 1 && height < signupHeight - 1,),
        isTrue,
        reason: 'The panel grows progressively rather than snapping',);
    for (var i = 1; i < openingHeights.length; i++) {
      expect(
          openingHeights[i], greaterThanOrEqualTo(openingHeights[i - 1] - 0.5),);
    }
    expect(find.byType(TextField), findsNWidgets(2));
    expect(tester.takeException(), isNull);
    final segment = find.byType(TabBar);
    await tester
        .tap(find.descendant(of: segment, matching: find.text('login')));
    await tester.pump();
    final closingHeights = <double>[];
    for (var frame = 0; frame < 10; frame++) {
      await tester.pump(const Duration(milliseconds: 30));
      closingHeights.add(tester.getSize(panel).height);
      expect(tester.takeException(), isNull);
    }
    expect(closingHeights.last, closeTo(loginHeight, 1));
    expect(
        closingHeights.any(
            (height) => height > loginHeight + 1 && height < signupHeight - 1,),
        isTrue,);
    for (var i = 1; i < closingHeights.length; i++) {
      expect(closingHeights[i], lessThanOrEqualTo(closingHeights[i - 1] + 0.5));
    }
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text,
        '65123456',);

    // Reversing mid-transition starts from the current height.
    await tester
        .tap(find.descendant(of: segment, matching: find.text('register')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    await tester
        .tap(find.descendant(of: segment, matching: find.text('login')));
    await tester.pumpAndSettle();
    expect(tester.getSize(panel).height, closeTo(loginHeight, 1));
    expect(tester.takeException(), isNull);

    for (final size in [const Size(414, 896), const Size(320, 640)]) {
      tester.view.physicalSize = size;
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();
      await tester.showKeyboard(find.byType(TextField));
      await tester.ensureVisible(segment);
      await tester.tap(
        find.descendant(of: segment, matching: find.text('register')),
      );
      await tester.pump();
      for (var frame = 0; frame < 7; frame++) {
        await tester.pump(const Duration(milliseconds: 40));
        expect(tester.takeException(), isNull,
            reason:
                'Mode switch with the keyboard open at width ${size.width}',);
      }
      await tester.ensureVisible(find.byType(FilledButton));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        tester.getBottomLeft(find.byType(FilledButton)).dy,
        lessThanOrEqualTo(size.height - 300),
      );
      tester.view.viewInsets = FakeViewPadding.zero;
      await tester.pumpAndSettle();
      await tester.ensureVisible(segment);
      await tester.tap(
        find.descendant(of: segment, matching: find.text('login')),
      );
      await tester.pumpAndSettle();
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
