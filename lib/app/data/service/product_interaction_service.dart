import 'dart:convert';

import 'package:atelyam/app/data/service/auth_service.dart';
import 'package:atelyam/app/data/models/product_model.dart';
import 'package:atelyam/app/modules/auth_view/controllers/auth_controller.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class ProductInteractionService {
  Future<List<ProductModel>?> fetchFavorites() async {
    final token = await Auth().getToken();
    if (token == null || token.isEmpty) {
      return null;
    }
    try {
      final base = Get.find<AuthController>().ipAddress.value;
      final response = await http.get(
        Uri.parse('$base/mobile/my/favorites/'),
        headers: {'Authorization': 'Bearer $token'},
      ).timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) {
        return null;
      }
      final items = jsonDecode(utf8.decode(response.bodyBytes)) as List<dynamic>;
      return items.map((item) => ProductModel.fromJson(item as Map<String, dynamic>)).toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> recordView(int productId) => _send(productId, {'action': 'view'});

  Future<void> setFavorite(int productId, bool favorite) =>
      _send(productId, {'action': 'favorite', 'favorite': favorite});

  Future<void> _send(int productId, Map<String, Object> body) async {
    final token = await Auth().getToken();
    if (token == null || token.isEmpty || productId < 1) {
      return;
    }
    try {
      final base = Get.find<AuthController>().ipAddress.value;
      await http.post(
        Uri.parse('$base/mobile/products/$productId/interaction/'),
        headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 8));
    } catch (_) {
      // Product browsing and favorites remain usable when telemetry is offline.
    }
  }
}
