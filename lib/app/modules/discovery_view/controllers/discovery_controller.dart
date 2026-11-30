import 'dart:math';

import 'package:atelyam/app/data/models/hashtag_model.dart';
import 'package:atelyam/app/data/models/product_model.dart';
import 'package:atelyam/app/data/service/hashtag_service.dart';
import 'package:atelyam/app/data/service/product_service.dart';
import 'package:atelyam/app/product/custom_widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DiscoveryController extends GetxController {
  final TextEditingController textEditingController = TextEditingController();
  final RxList<ProductModel> products = <ProductModel>[].obs;
  int page = 1;
  final int size = 15;
  int _feedSeed = Random().nextInt(1 << 31);
  int _feedGeneration = 0;
  bool hasMore = true;

  /// Arama kutusundaki metin; yazarken gecikmeli arama için izlenir.
  final RxString query = ''.obs;
  final RxBool isSearching = false.obs;

  /// Seçili kategori çipi. Doluysa liste yalnız o kategorinin ürünlerini gösterir.
  final Rxn<HashtagModel> selectedHashtag = Rxn<HashtagModel>();
  String _lastSearched = '';

  @override
  void onInit() {
    super.onInit();
    fetchProducts();
    textEditingController.addListener(() => query.value = textEditingController.text.trim());
    debounce<String>(
      query,
      (value) {
        if (value != _lastSearched) searchProducts(value);
      },
      time: const Duration(milliseconds: 450),
    );
  }

  @override
  void onClose() {
    textEditingController.dispose();
    super.onClose();
  }

  Future<void> fetchProducts({bool isRefresh = false}) async {
    if (isRefresh) {
      _feedGeneration++;
      _feedSeed = Random().nextInt(1 << 31);
      page = 1;
      hasMore = true;
      products.clear();
    }

    if (!hasMore) {
      return;
    }
    final generation = _feedGeneration;

    try {
      final tag = selectedHashtag.value;
      final newProducts = tag == null
          ? await ProductService().fetchPopularProducts(page: page, size: size, seed: _feedSeed)
          : await HashtagService().fetchProductsByHashtagId(hashtagId: tag.id, page: page, size: size);
      if (generation != _feedGeneration) {
        return;
      }
      if (newProducts != null && newProducts.isNotEmpty) {
        products.addAll(newProducts);
        page++;
      } else {
        hasMore = false;
      }
    } catch (e) {
      if (generation != _feedGeneration) {
        return;
      }
      print(e);
      showSnackBar('networkError'.tr, 'noInternet'.tr, Colors.red);
    }
  }

  Future<void> searchProducts(String name) async {
    name = name.trim();
    _lastSearched = name;
    if (name.isEmpty) {
      await fetchProducts(isRefresh: true);
      return;
    }
    // Arama yapılınca seçili çip bırakılır; sonuçlar tüm ürünler arasından gelir.
    selectedHashtag.value = null;
    // Eski bir isteğin sonucu yeni aramanın üzerine yazmasın.
    final generation = ++_feedGeneration;
    isSearching.value = true;
    try {
      final newProducts = await ProductService().searchProducts(name: Uri.encodeQueryComponent(name));
      if (generation != _feedGeneration) {
        return;
      }
      hasMore = false;
      if (newProducts != null && newProducts.isNotEmpty) {
        products.assignAll(newProducts);
      } else {
        products.clear();
      }
    } catch (e) {
      print(e);
      showSnackBar('networkError'.tr, 'noInternet'.tr, Colors.red);
    } finally {
      if (generation == _feedGeneration) {
        isSearching.value = false;
      }
    }
  }

  /// Çipe dokununca listeyi o kategoriyle değiştirir; aynı çipe ya da çarpıya
  /// ([tag] null) dokununca seçim kalkar ve akış baştan yüklenir.
  Future<void> selectHashtag(HashtagModel? tag) async {
    final bool clear = tag == null || selectedHashtag.value?.id == tag.id;
    selectedHashtag.value = clear ? null : tag;
    // Arama metni varsa temizle; temizlerken eski aramayı tetiklemesin.
    _lastSearched = '';
    if (textEditingController.text.isNotEmpty) {
      textEditingController.clear();
    }
    isSearching.value = false;
    await fetchProducts(isRefresh: true);
  }

  void clearSearch() {
    textEditingController.clear();
    _lastSearched = '';
    isSearching.value = false;
    fetchProducts(isRefresh: true);
  }
}
