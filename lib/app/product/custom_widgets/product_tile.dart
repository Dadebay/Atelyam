import 'package:atelyam/app/data/models/product_model.dart';
import 'package:atelyam/app/modules/auth_view/controllers/auth_controller.dart';
import 'package:atelyam/app/modules/product_profil_view/views/product_profil_view.dart';
import 'package:atelyam/app/modules/settings_view/components/fav_button.dart';
import 'package:atelyam/app/product/custom_widgets/atelyam_shimmer.dart';
import 'package:atelyam/app/product/initialize/firebase_analytics_service.dart';
import 'package:atelyam/app/product/theme/color_constants.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:iconly/iconly.dart';

/// Kartlarda gösterilecek fiyat. Fiyat girilmemişse (0) null döner.
String? productPriceLabel(ProductModel product) {
  final raw = product.localizedPrice.trim();
  // Özbekçe kullanan kullanıcıya Özbek fiyatı yoksa TMT'ye düşen fiyat kartta gösterilmez.
  final String langCode = GetStorage().read('langCode') ?? Get.locale?.languageCode ?? 'tm';
  if (langCode == 'uz' && raw == product.price.trim()) {
    return null;
  }
  final value = double.tryParse(raw);
  if (value == null) {
    return raw.isEmpty || raw == 'null' ? null : raw;
  }
  if (value <= 0) {
    return null;
  }
  final text = value == value.roundToDouble() ? value.toStringAsFixed(0) : value.toStringAsFixed(2);
  // Dile özel fiyat başka para biriminde olabilir; yalnızca ana fiyata TMT eklenir.
  return raw == product.price.trim() ? '$text TMT' : text;
}

void openProduct(ProductModel product, {String? businessUserID}) {
  final analytics = FirebaseAnalyticsService.instance();
  analytics.logProductClick(
    productId: product.id.toString(),
    productName: product.name,
    price: product.price,
    categoryId: product.category.toString(),
    businessUserId: businessUserID,
  );
  analytics.logViewItem(
    itemId: product.id.toString(),
    itemName: product.name,
    price: double.tryParse(product.price) ?? 0.0,
    category: product.category.toString(),
  );
  Get.to(() => ProductProfilView(productModel: product, businessUserID: businessUserID));
}

/// Görseller yüklenirken ve hata durumunda gösterilen sade yer tutucu.
class ImagePlaceholder extends StatelessWidget {
  const ImagePlaceholder({this.failed = false, super.key});
  final bool failed;

  @override
  Widget build(BuildContext context) {
    if (!failed) {
      return const AtelyamShimmerBox();
    }
    return const ColoredBox(
      color: ColorConstants.surfaceColor,
      child: Center(child: Icon(IconlyLight.image, color: ColorConstants.lineColor, size: 28)),
    );
  }
}

/// Ürün görselinin üzerinde favori düğmesiyle aynı hizada duran sayaç.
class ProductViewCountBadge extends StatelessWidget {
  const ProductViewCountBadge({required this.count, super.key});

  final int count;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Semantics(
        label: '${'view_count'.tr}: $count',
        excludeSemantics: true,
        child: Container(
          height: 30,
          constraints: const BoxConstraints(maxWidth: 88),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: const Color(0x66000000),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(IconlyLight.show, size: 15, color: Colors.white),
              const SizedBox(width: 4),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    count.toString(),
                    maxLines: 1,
                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ortak ürün kartı: isim ve fiyat dahil tüm içerik görselin üzerinde kalır.
class ProductTile extends StatelessWidget {
  const ProductTile({
    required this.product,
    required this.width,
    this.businessUserID,
    this.showFavButton = true,
    this.borderRadius = 16,
    this.onTap,
    super.key,
  });

  final ProductModel product;
  final double width;
  final String? businessUserID;
  final bool showFavButton;
  final double borderRadius;

  /// Verilirse ürün sayfasını açmak yerine çalışır (ör. düzenleme).
  final VoidCallback? onTap;

  static const double aspectRatio = 3 / 4;

  /// Staggered gridlerde sırayla tekrarlanan genişlik/yükseklik oranları.
  static const List<double> staggerRatios = [0.72, 0.92, 0.82, 0.68, 0.98, 0.78];
  static double staggerRatio(int index) => staggerRatios[index % staggerRatios.length];

  @override
  Widget build(BuildContext context) {
    final price = productPriceLabel(product);
    final baseUrl = Get.find<AuthController>().ipAddress.value;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap ?? () => openProduct(product, businessUserID: businessUserID),
      child: SizedBox(
        width: width,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius),
          child: Stack(
            fit: StackFit.expand,
            children: [
              CachedNetworkImage(
                imageUrl: baseUrl + product.img,
                fit: BoxFit.cover,
                placeholder: (_, __) => const ImagePlaceholder(),
                errorWidget: (_, __, ___) => const ImagePlaceholder(failed: true),
              ),
              const Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 56,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x40000000), Color(0x00000000)],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: IgnorePointer(
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(10, 48, 10, 10),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x00000000), Color(0xC7000000)],
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          product.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            height: 1.2,
                          ),
                        ),
                        if (price != null) ...[
                          const SizedBox(height: 7),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                            decoration: BoxDecoration(
                              color: const Color(0xF2FFFFFF),
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                price,
                                maxLines: 1,
                                style: const TextStyle(
                                  color: ColorConstants.kPrimaryColor,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 8,
                left: 8,
                right: showFavButton ? 46 : 8,
                child: Align(alignment: Alignment.topLeft, child: ProductViewCountBadge(count: product.viewCount)),
              ),
              if (showFavButton) Positioned(top: 8, right: 8, child: FavButton(productProfilStyle: false, product: product)),
            ],
          ),
        ),
      ),
    );
  }
}
