import 'package:atelyam/app/data/models/category_model.dart';
import 'package:atelyam/app/modules/auth_view/controllers/auth_controller.dart';
import 'package:atelyam/app/product/theme/color_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'category_hero_image.dart';

/// Kategori listesi kartı: görsel, altta isim ve ürün sayısı.
class CategoryCard extends StatelessWidget {
  final VoidCallback onTap;
  final CategoryModel categoryModel;

  const CategoryCard({
    required this.onTap,
    required this.categoryModel,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final logo = categoryModel.logo;
    final hasLogo = logo != null && logo.isNotEmpty && logo != 'null';

    return GestureDetector(
      onTap: onTap,
      child: Material(
        color: ColorConstants.kSecondaryColor,
        borderRadius: BorderRadius.circular(28),
        elevation: 5,
        shadowColor: const Color(0x330B2414),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: CategoryHeroImage(
                categoryId: categoryModel.id,
                imageUrl: hasLogo
                    ? '${Get.find<AuthController>().ipAddress.value}$logo'
                    : null,
                parallax: true,
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.2, 0.55, 1],
                  colors: [
                    Color(0x00000000),
                    Color(0x22000000),
                    Color(0xD9000000),
                  ],
                ),
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: const Color(0x33FFFFFF)),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 16,
              right: 16,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0x3D000000),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0x55FFFFFF)),
                ),
                child: const Icon(
                  Icons.north_east_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
            Positioned(
              left: 18,
              right: 18,
              bottom: 18,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    categoryModel.localizedName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      height: 1.15,
                      letterSpacing: -0.4,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0x33FFFFFF),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0x44FFFFFF)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      child: Text(
                        '${categoryModel.count} ${'count'.tr}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
