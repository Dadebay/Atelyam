import 'dart:async';
import 'dart:convert';

import 'package:atelyam/app/data/models/product_model.dart';
import 'package:atelyam/app/data/service/product_interaction_service.dart';
import 'package:atelyam/app/product/custom_widgets/dialogs.dart';
import 'package:atelyam/app/product/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class NewSettingsPageController extends GetxController {
  RxInt selectedAvatarIndex = 0.obs;
  final _box = GetStorage();
  final Dialogs dialogs = Dialogs();
  RxBool isLoginView = false.obs;
  final RxList<ProductModel> favoriteProducts = <ProductModel>[].obs;
  int _favoriteMutationVersion = 0;
  final RxString username = ''.obs;
  final RxString phoneNumber = ''.obs;

  final List<Map<String, String>> appLanguages = [
    {'name': 'Türkmen', 'code': 'tm', 'icon': Assets.turkmenLangIcon},
    {'name': 'Русский', 'code': 'ru', 'icon': Assets.russianLangIcon},
    {'name': 'English', 'code': 'en', 'icon': Assets.englishLangIcon},
    {'name': 'Türkçe', 'code': 'tr', 'icon': Assets.turkLangIcon},
    {'name': '中文', 'code': 'ch', 'icon': Assets.chinaLangIcon},
    {'name': 'O\'zbek', 'code': 'uz', 'icon': Assets.uzbekLangIcon},
  ];

  @override
  void onInit() {
    super.onInit();

    loadSelectedAvatar();
    loadFavoriteProducts();
    unawaited(syncFavoriteProducts());
    loadUserData(); // Load user data when the controller initializes
  }

  final List<String> avatars = List.generate(12, (index) => 'assets/icons/user${index + 1}.png');

  Future<void> saveSelectedAvatar(int index) async {
    selectedAvatarIndex.value = index;
    await _box.write('selectedAvatar', index);
  }

  Future<void> loadSelectedAvatar() async {
    final int? index = _box.read('selectedAvatar');
    if (index != null) {
      selectedAvatarIndex.value = index;
    }
  }

  Future<void> saveLanguage(String langCode) async {
    await _box.write('langCode', langCode);
  }

  void showLanguageDialog(BuildContext context) {
    dialogs.showLanguageDialog();
  }

  void loadFavoriteProducts() {
    final List<dynamic>? storedFavorites = _box.read(_favoritesStorageKey());
    favoriteProducts.value = storedFavorites?.map((json) => ProductModel.fromJson(json)).toList() ?? [];
  }

  String _favoritesStorageKey() {
    final token = _box.read<String>('AccessToken');
    if (token == null) {
      return 'favoriteProducts:guest';
    }
    try {
      final parts = token.split('.');
      final payload = jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(parts[1])))) as Map<String, dynamic>;
      final userId = payload['user_id'];
      if (userId is int && userId > 0) {
        return 'favoriteProducts:user:$userId';
      }
    } catch (_) {
      // An unreadable token must not expose another account's local favorites.
    }
    return 'favoriteProducts:guest';
  }

  void _saveFavoriteProducts() {
    final List<Map<String, dynamic>> favoritesJson = favoriteProducts.map((product) => product.toJson()).toList();
    _box.write(_favoritesStorageKey(), favoritesJson);
  }

  Future<void> syncFavoriteProducts() async {
    final storageKey = _favoritesStorageKey();
    final version = _favoriteMutationVersion;
    final products = await ProductInteractionService().fetchFavorites();
    if (products == null || storageKey != _favoritesStorageKey() || version != _favoriteMutationVersion) {
      return;
    }
    favoriteProducts.value = products;
    _saveFavoriteProducts();
  }

  void toggleFavoriteProduct(ProductModel product) {
    _favoriteMutationVersion++;
    final nowFavorite = !favoriteProducts.any((p) => p.id == product.id);
    if (favoriteProducts.any((p) => p.id == product.id)) {
      favoriteProducts.removeWhere((p) => p.id == product.id); // Remove product
    } else {
      favoriteProducts.add(product); // Add product
    }
    _saveFavoriteProducts(); // Save changes
    unawaited(ProductInteractionService().setFavorite(product.id, nowFavorite));
  }

  void clearFavorites() {
    _favoriteMutationVersion++;
    final previous = favoriteProducts.toList();
    favoriteProducts.clear(); // Clear the list
    _box.remove(_favoritesStorageKey());
    for (final product in previous) {
      unawaited(ProductInteractionService().setFavorite(product.id, false));
    }
  }

  bool isProductFavorite(ProductModel product) {
    return favoriteProducts.any((p) => p.id == product.id);
  }

  Future<void> logout() async {
    await _box.remove('token'); // Remove token
    isLoginView.value = false; // Update login status
  }

  Future<void> saveUserData(String newUsername, String newPhoneNumber) async {
    username.value = newUsername;
    phoneNumber.value = newPhoneNumber;
    await _box.write('username', newUsername);
    await _box.write('phoneNumber', newPhoneNumber);
  }

  void loadUserData() {
    final String? storedUsername = _box.read('username');
    final String? storedPhoneNumber = _box.read('phoneNumber');
    if (storedUsername != null) {
      username.value = storedUsername;
    }
    if (storedPhoneNumber != null) {
      phoneNumber.value = storedPhoneNumber;
    }
  }

  Future<void> clearUserData() async {
    username.value = '';
    phoneNumber.value = '';
    await _box.remove('username');
    await _box.remove('phoneNumber');
  }
}
