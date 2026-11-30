import 'package:atelyam/app/data/service/auth_service.dart';
import 'package:atelyam/app/data/service/notification_service.dart';
import 'package:atelyam/app/modules/auth_view/views/otp_view.dart';
import 'package:atelyam/app/modules/home_view/controllers/home_controller.dart';
import 'package:atelyam/app/modules/home_view/views/bottom_nav_bar_view.dart';
import 'package:atelyam/app/modules/settings_view/controllers/settings_controller.dart';
import 'package:atelyam/app/product/custom_widgets/widgets.dart';
import 'package:atelyam/app/product/initialize/firebase_analytics_service.dart';
import 'package:atelyam/app/product/initialize/app_activity_tracker.dart';
import 'package:atelyam/app/product/theme/color_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AuthController extends GetxController {
  // Override for local testing with --dart-define=ATELYAM_API_BASE_URL=http://localhost:8000
  final RxString ipAddress = const String.fromEnvironment(
    'ATELYAM_API_BASE_URL',
    defaultValue: 'http://216.250.11.255:7000',
  ).replaceAll(RegExp(r'/$'), '').obs;
  final RxBool justLoggedIn = false.obs;

  // Country code selection: TM = +993 (8 digits), UZ = +998 (9 digits)
  final RxString selectedCountryCode = '+993'.obs;
  final RxInt phoneMaxLength = 8.obs;

  void setCountry({required String code, required int maxLength}) {
    selectedCountryCode.value = code;
    phoneMaxLength.value = maxLength;
  }

  Future<void> handleAuthAction({
    required String phoneController,
    required String usernameController,
    required bool isSignUp,
  }) async {
    final phoneNumber = phoneController;
    final signInService = SignInService();

    try {
      final response = isSignUp
          ? await signInService.register(
              phoneNumber: phoneNumber,
              name: usernameController,
            )
          : await signInService.login(phone: phoneNumber);

      if (response == 200) {
        if (isSignUp) {
          await FirebaseAnalyticsService.instance().logSignUp(method: 'phone');
        }
        final settings = Get.find<NewSettingsPageController>();
        final savedName = settings.phoneNumber.value == phoneNumber
            ? settings.username.value
            : '';
        await Get.to(
          () => OTPView(
            phoneNumber: phoneNumber,
            userName: isSignUp
                ? usernameController
                : (savedName.isEmpty ? phoneNumber : savedName),
          ),
        );
      } else if (response == 409 && isSignUp) {
        showSnackBar('error', 'userExistsLogin', ColorConstants.redColor);
      }
    } catch (_) {
      showSnackBar('error', 'errorLogin', ColorConstants.redColor);
    }
  }

  Future<void> verifyOTP({
    required String phoneNumber,
    required String otp,
    required String username,
  }) async {
    if (otp.length == 4) {
      final response =
          await SignInService().otpCheck(phoneNumber: phoneNumber, otp: otp);
      if (response == 200) {
        final homeController = Get.find<HomeController>();
        final settingsController = Get.find<NewSettingsPageController>();
        homeController.selectedIndex.value = 0;
        await settingsController.saveUserData(username, phoneNumber);
        settingsController.loadFavoriteProducts();
        await settingsController.syncFavoriteProducts();
        showSnackBar('success', 'successOTP', ColorConstants.kSecondaryColor);
        await NotificationService().sendDeviceToken(force: true);
        // Analytics: OTP doğrulandı = giriş tamamlandı
        await FirebaseAnalyticsService.instance().logLogin(method: 'phone_otp');
        await AppActivityTracker.instance.onAuthenticated();

        await Get.offAll(() => BottomNavBar());
        // Trigger settings refresh AFTER the new BottomNavBar's widgets are built
        WidgetsBinding.instance.addPostFrameCallback((_) {
          justLoggedIn.value = true;
        });
      } else {
        showSnackBar('error', 'errorOTP', Colors.red);
      }
    } else {
      showSnackBar('error', 'errorOTP', Colors.red);
    }
  }
}
