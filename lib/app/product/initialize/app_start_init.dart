import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:image_picker_android/image_picker_android.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import '../../modules/business_view/views/orders/services/deadline_storage.dart';
import '../custom_widgets/index.dart';
import 'firebase_analytics_service.dart';

class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)..badCertificateCallback = (X509Certificate cert, String host, int port) => true;
  }
}

@immutable
class AppStartInit {
  static Future<void> init() async {
    WidgetsFlutterBinding.ensureInitialized();
    final imagePicker = ImagePickerPlatform.instance;
    if (imagePicker is ImagePickerAndroid) {
      // Use Photo Picker on older Android versions too, with the system
      // document picker as the fallback when Photo Picker is unavailable.
      imagePicker.useAndroidPhotoPicker = true;
    }
    HttpOverrides.global = MyHttpOverrides();
    await GetStorage.init();
    await DeadlineStorage.init();
    Get.put(AuthController());

    // Initialize Firebase only if not already initialized
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }

    // Layout previews on a simulator can opt out of native permission prompts.
    // Device builds keep the existing notification setup.
    if (!const bool.fromEnvironment('ATELYAM_SKIP_NOTIFICATIONS')) {
      final localNotificationsService = LocalNotificationsService.instance();
      await localNotificationsService.init();

      final firebaseMessagingService = FirebaseMessagingService.instance();
      await firebaseMessagingService.init(
        localNotificationsService: localNotificationsService,
      );
    }

    final firebaseAnalyticsService = FirebaseAnalyticsService.instance();
    await firebaseAnalyticsService.init();
    // Older app versions used a phone number as Analytics user ID. Replace it
    // with the opaque database ID returned by the authenticated activity API.
    await firebaseAnalyticsService.setUserId(null);

    // Test event - Analytics çalışıyor mu kontrol et
    await firebaseAnalyticsService.logEvent(
      name: 'app_started',
      parameters: {
        'platform': Platform.isAndroid ? 'android' : 'ios',
        'timestamp': DateTime.now().toIso8601String(),
      },
    );

    final isIPad = Platform.isIOS && (await DeviceInfoPlugin().iosInfo).model.toLowerCase().contains('ipad');
    await SystemChrome.setPreferredOrientations(
      isIPad ? DeviceOrientation.values : [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown],
    );

    await _hideSystemNavigationBar();
  }

  /// Android sistem gezinme çubuğunu (geri/ana sayfa/son uygulamalar) gizler,
  /// durum çubuğu görünür kalır. Kullanıcı alttan çekip çubuğu açarsa kısa süre
  /// sonra tekrar gizlenir.
  static Future<void> _hideSystemNavigationBar() async {
    if (!Platform.isAndroid) return;
    await SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: [SystemUiOverlay.top],
    );
    SystemChrome.setSystemUIChangeCallback((systemOverlaysAreVisible) async {
      if (!systemOverlaysAreVisible) return;
      await Future<void>.delayed(const Duration(seconds: 2));
      await SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.manual,
        overlays: [SystemUiOverlay.top],
      );
    });
  }
}
