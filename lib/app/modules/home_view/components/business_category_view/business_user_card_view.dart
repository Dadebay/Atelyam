// ignore_for_file: deprecated_member_use

import 'package:atelyam/app/data/models/business_user_model.dart';
import 'package:atelyam/app/modules/auth_view/controllers/auth_controller.dart';
import 'package:atelyam/app/modules/home_view/components/business_users/business_user_profile_view.dart';
import 'package:atelyam/app/product/custom_widgets/product_tile.dart';
import 'package:atelyam/app/product/theme/color_constants.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Kategori sayfasındaki işletme kartı: kapak görseli, üstüne binen logo,
/// isim, kısa açıklama ve ürün sayısı.
class BusinessUsersCardView extends StatelessWidget {
  BusinessUsersCardView({
    required this.category,
    required this.categoryID,
    super.key,
  });
  final BusinessUserModel category;
  final int categoryID;
  final AuthController authController = Get.find();

  @override
  Widget build(BuildContext context) {
    final baseUrl = authController.ipAddress.value;
    final cover = category.images?.isNotEmpty == true ? category.images!.first : category.backPhoto;
    final count = category.productCount ?? 0;

    return GestureDetector(
      onTap: () => Get.to(
        () => BusinessUserProfileView(
          businessUserModelFromOutside: category,
          categoryID: categoryID,
          whichPage: '',
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: ColorConstants.lineColor),
          boxShadow: const [BoxShadow(color: Color(0x14092104), blurRadius: 14, offset: Offset(0, 6))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 11,
                child: Stack(
                  clipBehavior: Clip.none,
                  fit: StackFit.expand,
                  children: [
                    CachedNetworkImage(
                      imageUrl: baseUrl + cover,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => const ImagePlaceholder(),
                      errorWidget: (_, __, ___) => const ImagePlaceholder(failed: true),
                    ),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.center,
                          end: Alignment.bottomCenter,
                          colors: [Color(0x00000000), Color(0x40092104)],
                        ),
                      ),
                    ),
                    if (count > 0)
                      Positioned(
                        top: 10,
                        right: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                          decoration: BoxDecoration(
                            color: const Color(0x66000000),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.grid_view_rounded, size: 12, color: Colors.white),
                              const SizedBox(width: 4),
                              Text(
                                '$count',
                                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                flex: 9,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Transform.translate(
                        offset: const Offset(0, -20),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              padding: const EdgeInsets.all(2.5),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: const [BoxShadow(color: Color(0x26092104), blurRadius: 8, offset: Offset(0, 3))],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(13),
                                child: CachedNetworkImage(
                                  imageUrl: baseUrl + category.backPhoto,
                                  fit: BoxFit.cover,
                                  placeholder: (_, __) => const ImagePlaceholder(),
                                  errorWidget: (_, __, ___) => const ImagePlaceholder(failed: true),
                                ),
                              ),
                            ),
                            const Spacer(),
                            Container(
                              width: 30,
                              height: 30,
                              decoration: const BoxDecoration(color: ColorConstants.kPrimaryColor, shape: BoxShape.circle),
                              child: const Icon(Icons.arrow_outward_rounded, size: 16, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                      Transform.translate(
                        offset: const Offset(0, -12),
                        child: Text(
                          category.businessName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: ColorConstants.kPrimaryColor,
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Transform.translate(
                          offset: const Offset(0, -8),
                          child: Text(
                            category.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: ColorConstants.mutedTextColor,
                              fontSize: 12.5,
                              height: 1.3,
                            ),
                          ),
                        ),
                      ),
                    ],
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
