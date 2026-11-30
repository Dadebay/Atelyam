// ignore_for_file: deprecated_member_use

import 'dart:ui';

import 'package:atelyam/app/data/models/product_model.dart';
import 'package:atelyam/app/modules/auth_view/controllers/auth_controller.dart';
import 'package:atelyam/app/modules/settings_view/components/fav_button.dart';
import 'package:atelyam/app/product/custom_widgets/product_tile.dart';
import 'package:atelyam/app/product/theme/color_constants.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconly/iconly.dart';

/// Ana sayfadaki ürün satırları için üç farklı kart karakteri.
enum HomeCardStyle {
  /// İlk satır: büyük, vitrin hissi veren kart.
  spotlight,

  /// Görsel üstte, bilgi altta, beyaz kart.
  catalog,

  /// Tam görsel + altta buzlu cam bilgi plakası.
  glass;

  static HomeCardStyle forRow(int rowIndex) {
    if (rowIndex == 0) {
      return HomeCardStyle.spotlight;
    }
    return rowIndex.isOdd ? HomeCardStyle.catalog : HomeCardStyle.glass;
  }

  double width(double screenWidth) {
    switch (this) {
      case HomeCardStyle.spotlight:
        return (screenWidth * .70).clamp(236.0, 320.0).toDouble();
      case HomeCardStyle.catalog:
        return (screenWidth * .44).clamp(150.0, 200.0).toDouble();
      case HomeCardStyle.glass:
        return (screenWidth * .50).clamp(166.0, 230.0).toDouble();
    }
  }

  double height(double screenWidth) {
    final w = width(screenWidth);
    switch (this) {
      case HomeCardStyle.spotlight:
        return w * 1.14;
      case HomeCardStyle.catalog:
        return w + 66;
      case HomeCardStyle.glass:
        return w * 1.3;
    }
  }
}

class HomeProductCard extends StatelessWidget {
  const HomeProductCard({
    required this.product,
    required this.style,
    required this.width,
    required this.height,
    this.position = 0,
    super.key,
  });

  final ProductModel product;
  final HomeCardStyle style;
  final double width;
  final double height;

  /// Satır içindeki sıra (spotlight kartında numara rozeti için).
  final int position;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => openProduct(product),
      child: SizedBox(
        width: width,
        height: height,
        child: switch (style) {
          HomeCardStyle.spotlight => _spotlight(),
          HomeCardStyle.catalog => _catalog(),
          HomeCardStyle.glass => _glass(),
        },
      ),
    );
  }

  Widget _image() {
    final baseUrl = Get.find<AuthController>().ipAddress.value;
    return CachedNetworkImage(
      imageUrl: baseUrl + product.img,
      fit: BoxFit.cover,
      placeholder: (_, __) => const ImagePlaceholder(),
      errorWidget: (_, __, ___) => const ImagePlaceholder(failed: true),
    );
  }

  static const List<BoxShadow> _softShadow = [
    BoxShadow(color: Color(0x1A092104), blurRadius: 18, offset: Offset(0, 8)),
  ];

  // ───────────────────────── Spotlight ─────────────────────────
  Widget _spotlight() {
    final price = productPriceLabel(product);
    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(28), boxShadow: _softShadow),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          fit: StackFit.expand,
          children: [
            _image(),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.center,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x00000000), Color(0xD9092104)],
                ),
              ),
            ),
            Positioned(
              top: 12,
              left: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                decoration: BoxDecoration(
                  color: ColorConstants.kThirdColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  (position + 1).toString().padLeft(2, '0'),
                  style: const TextStyle(
                    color: ColorConstants.kPrimaryColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
            Positioned(top: 10, right: 10, child: FavButton(productProfilStyle: false, product: product)),
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: IgnorePointer(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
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
                              fontSize: 18,
                              height: 1.15,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                            ),
                          ),
                          if (price != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              price,
                              maxLines: 1,
                              style: const TextStyle(
                                color: ColorConstants.kThirdColor,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      width: 42,
                      height: 42,
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      child: const Icon(Icons.arrow_outward_rounded, color: ColorConstants.kPrimaryColor, size: 22),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ───────────────────────── Catalog ─────────────────────────
  Widget _catalog() {
    final price = productPriceLabel(product);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: ColorConstants.lineColor),
        boxShadow: _softShadow,
      ),
      padding: const EdgeInsets.all(6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(17),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _image(),
                  Positioned(top: 6, right: 6, child: FavButton(productProfilStyle: false, product: product)),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 9, 6, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: ColorConstants.darkMainColor,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Expanded(
                      child: price != null
                          ? Text(
                              price,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: ColorConstants.kSecondaryColor,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            )
                          : Row(
                              children: [
                                const Icon(IconlyLight.show, size: 14, color: ColorConstants.mutedTextColor),
                                const SizedBox(width: 4),
                                Text(
                                  '${product.viewCount}',
                                  style: const TextStyle(
                                    color: ColorConstants.mutedTextColor,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                    ),
                    Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: ColorConstants.kThirdColor.withOpacity(.55),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.arrow_forward_rounded, size: 15, color: ColorConstants.kPrimaryColor),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ───────────────────────── Glass ─────────────────────────
  Widget _glass() {
    final price = productPriceLabel(product);
    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(26), boxShadow: _softShadow),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Stack(
          fit: StackFit.expand,
          children: [
            _image(),
            Positioned(top: 10, right: 10, child: FavButton(productProfilStyle: false, product: product)),
            Positioned(top: 10, left: 10, child: ProductViewCountBadge(count: product.viewCount)),
            Positioned(
              left: 8,
              right: 8,
              bottom: 8,
              child: IgnorePointer(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(19),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                      decoration: BoxDecoration(
                        color: const Color(0xB8FFFFFF),
                        borderRadius: BorderRadius.circular(19),
                        border: Border.all(color: const Color(0x66FFFFFF)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            product.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: ColorConstants.darkMainColor,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (price != null) ...[
                            const SizedBox(height: 3),
                            Text(
                              price,
                              maxLines: 1,
                              style: const TextStyle(
                                color: ColorConstants.kSecondaryColor,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
