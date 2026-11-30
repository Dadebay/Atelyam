// ignore_for_file: deprecated_member_use

import 'dart:convert';

import 'package:atelyam/app/data/models/banner_model.dart';
import 'package:atelyam/app/data/models/product_model.dart';
import 'package:atelyam/app/data/service/business_user_service.dart';
import 'package:atelyam/app/modules/auth_view/controllers/auth_controller.dart';
import 'package:atelyam/app/modules/home_view/components/banners_view/banners_profile_view.dart';
import 'package:atelyam/app/modules/home_view/components/business_users/business_user_profile_view.dart';
import 'package:atelyam/app/modules/product_profil_view/views/product_profil_view.dart';
import 'package:atelyam/app/product/custom_widgets/product_tile.dart';
import 'package:atelyam/app/product/theme/theme.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class BannerCard extends StatelessWidget {
  BannerCard({
    required this.banner,
    this.enableTap = true,
    this.margin = const EdgeInsets.symmetric(horizontal: 16),
    this.elevated = false,
    super.key,
  });
  final BannerModel banner;
  final bool enableTap;
  final EdgeInsets margin;

  /// Ana sayfa carousel'inde gölge ve alt degrade ile daha derin görünüm.
  final bool elevated;

  Future<void> _openBanner() async {
    if (banner.targetProduct != null) {
      try {
        final response = await http.get(
          Uri.parse(
            '${authController.ipAddress.value}/mobile/product/${banner.targetProduct}/',
          ),
        );
        if (response.statusCode == 200) {
          final product = ProductModel.fromJson(
            jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>,
          );
          await Get.to(() => ProductProfilView(productModel: product));
          return;
        }
      } catch (_) {
        /* Show the banner details when the target is unavailable. */
      }
    } else if (banner.targetBusiness != null) {
      final business = await BusinessUserService()
          .fetchBusinessAccountByID(banner.targetBusiness!);
      if (business != null && business.status == 'active') {
        await Get.to(
          () => BusinessUserProfileView(
            businessUserModelFromOutside: business,
            categoryID: (business.userID ?? 0) > 0 ? business.userID! : business.user,
            whichPage: 'popular',
          ),
        );
        return;
      }
    }
    await Get.to(() => BannersProfile(banner: banner));
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;
    return GestureDetector(
      onTap: enableTap ? _openBanner : null,
      child: _buildBannerContainer(size),
    );
  }

  final AuthController authController = Get.find();

  Widget _buildBannerContainer(Size size) {
    final radius = elevated ? BorderRadius.circular(26) : BorderRadii.borderRadius20;
    return Container(
      margin: margin,
      width: size.width,
      decoration: elevated
          ? BoxDecoration(
              borderRadius: radius,
              boxShadow: const [BoxShadow(color: Color(0x2E092104), blurRadius: 14, offset: Offset(0, 6))],
            )
          : null,
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CachedNetworkImage(
              fadeInCurve: Curves.ease,
              imageUrl: authController.ipAddress.value + (banner.img),
              fit: BoxFit.cover,
              placeholder: (context, url) => const ImagePlaceholder(),
              errorWidget: (context, url, error) => const ImagePlaceholder(failed: true),
            ),
            if (elevated)
              const IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.center,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x00000000), Color(0x40092104)],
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
