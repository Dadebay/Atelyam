import 'dart:convert';
import 'dart:io';

import 'package:atelyam/app/data/service/auth_service.dart';
import 'package:atelyam/app/modules/auth_view/controllers/auth_controller.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

class NotificationService {
  final GetStorage _storage = GetStorage();
  final AuthController authController = Get.find();

  static const String deviceIdEndpoint = '/notifications/deviceid/';
  static const String removeDeviceIdEndpoint = '/notifications/deviceid/remove/';

  Future<void> sendDeviceToken({bool force = false}) async {
    final Auth _auth = Auth();

    try {
      final String? token = await FirebaseMessaging.instance.getToken();
      final String? bearerToken = await _auth.getToken();

      if (token != null && token.isNotEmpty && bearerToken != null && bearerToken.isNotEmpty) {
        final deviceData = <String, String>{'platform': 'other', 'model': '', 'os_version': ''};
        try {
          final info = DeviceInfoPlugin();
          if (Platform.isAndroid) {
            final android = await info.androidInfo;
            deviceData['platform'] = 'android';
            deviceData['model'] = '${android.manufacturer} ${android.model}'.trim();
            deviceData['os_version'] = android.version.release;
          } else if (Platform.isIOS) {
            final ios = await info.iosInfo;
            deviceData['platform'] = 'ios';
            deviceData['model'] = ios.modelName.isNotEmpty ? ios.modelName : ios.model;
            deviceData['os_version'] = ios.systemVersion;
          }
        } catch (_) {
          // Token registration can continue without device details.
        }
        try {
          final response = await http.post(
            Uri.parse('${authController.ipAddress.value}${deviceIdEndpoint}'),
            headers: {
              HttpHeaders.contentTypeHeader: 'application/json; charset=UTF-8',
              HttpHeaders.authorizationHeader: 'Bearer $bearerToken',
            },
            body: jsonEncode(<String, String>{
              'device_id': token,
              'platform': deviceData['platform']!,
              'model': deviceData['model']!.length > 128 ? deviceData['model']!.substring(0, 128) : deviceData['model']!,
              'os_version': deviceData['os_version']!.length > 64 ? deviceData['os_version']!.substring(0, 64) : deviceData['os_version']!,
            }),
          ).timeout(const Duration(seconds: 8));
          if (response.statusCode == 201 || response.statusCode == 200) {
            await _storage.write('fcm_token', token);
          }
        } catch (e) {
          print('❌ POST hatası: $e');
        }
      }
    } catch (e) {
      print('❌ sendDeviceToken hatası: $e');
    }
  }

  Future<void> removeDeviceToken() async {
    final token = _storage.read<String>('fcm_token');
    final bearerToken = await Auth().getToken();
    if (token == null || bearerToken == null) {
      return;
    }
    try {
      final response = await http.post(
        Uri.parse('${authController.ipAddress.value}$removeDeviceIdEndpoint'),
        headers: {
          HttpHeaders.contentTypeHeader: 'application/json; charset=UTF-8',
          HttpHeaders.authorizationHeader: 'Bearer $bearerToken',
        },
        body: jsonEncode({'device_id': token}),
      ).timeout(const Duration(seconds: 8));
      if (response.statusCode == 200) {
        await _storage.remove('fcm_token');
      }
    } catch (_) {
      // Keep the token locally so it can be retried after a network failure.
    }
  }
}
