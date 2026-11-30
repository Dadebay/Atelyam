import 'package:atelyam/app/data/models/product_model.dart';
import 'package:atelyam/app/product/custom_widgets/product_tile.dart';
import 'package:flutter/material.dart';

/// Keşfet ve kategori listelerinde ana sayfayla aynı ürün kartını kullanır.
class DiscoveryCard extends StatelessWidget {
  const DiscoveryCard({
    required this.productModel,
    required this.homePageStyle,
    this.businessUserID,
    this.showFavButton = true,
    this.borderRadius = 16,
    this.index,
    super.key,
  });

  final ProductModel productModel;
  final bool homePageStyle;
  final bool showFavButton;
  final double borderRadius;
  final String? businessUserID;
  final int? index;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: homePageStyle ? const EdgeInsets.only(left: 15, top: 10, bottom: 10) : EdgeInsets.zero,
      child: ProductTile(
        product: productModel,
        width: double.infinity,
        businessUserID: businessUserID,
        showFavButton: showFavButton,
        borderRadius: borderRadius,
      ),
    );
  }
}
