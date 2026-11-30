// ignore_for_file: deprecated_member_use

import 'package:atelyam/app/data/service/visit_tracker.dart';

import 'package:atelyam/app/modules/home_view/controllers/brands_controller.dart';
import 'package:atelyam/app/modules/map_view/views/business_location_map_page.dart';
import 'package:atelyam/app/product/custom_widgets/index.dart';
import 'package:atelyam/app/product/custom_widgets/product_tile.dart';
import 'package:atelyam/app/product/initialize/firebase_analytics_service.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:hugeicons/hugeicons.dart';

class BusinessUserProfileView extends StatefulWidget {
  final BusinessUserModel businessUserModelFromOutside;
  final int categoryID;
  final String whichPage;
  const BusinessUserProfileView({
    required this.businessUserModelFromOutside,
    required this.categoryID,
    required this.whichPage,
    super.key,
  });
  @override
  State<BusinessUserProfileView> createState() => _BusinessUserProfileViewState();
}

class _BusinessUserProfileViewState extends State<BusinessUserProfileView> {
  final BrandsController _homeController = Get.put<BrandsController>(BrandsController());
  final AuthController authController = Get.find<AuthController>();
  bool _isDescriptionExpanded = false;

  @override
  void initState() {
    super.initState();
    VisitTracker.instance.record('business', widget.businessUserModelFromOutside.id);
    FirebaseAnalyticsService.instance().logViewStore(
      storeId: widget.businessUserModelFromOutside.id.toString(),
      storeName: widget.businessUserModelFromOutside.businessName,
    );
    FirebaseAnalyticsService.instance().logScreenView(
      screenName: 'store_profile',
      screenClass: 'BusinessUserProfileView',
    );
    _homeController.fetchBusinessUserData(
      businessUserModelFromOutside: widget.businessUserModelFromOutside,
      categoryID: widget.categoryID,
      whichPage: widget.whichPage,
    );
  }

  // ─── Yardımcılar ──────────────────────────────────────────────────────────
  String _formatPhone(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty || trimmed.startsWith('+')) {
      return trimmed;
    }
    final digits = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length == 8 && digits.startsWith('6')) {
      return '+993$digits';
    }
    if (digits.length == 9 && digits.startsWith('9')) {
      return '+998$digits';
    }
    if (digits.startsWith('998') || digits.startsWith('993') || digits.startsWith('90') || digits.startsWith('994') || digits.startsWith('7')) {
      return '+$digits';
    }
    return trimmed;
  }

  String _socialUrl(String platform, String value) {
    final v = value.trim();
    if (v.startsWith('http://') || v.startsWith('https://')) {
      return v;
    }
    final handle = v.startsWith('@') ? v.substring(1) : v;
    switch (platform) {
      case 'instagram':
        return 'https://www.instagram.com/$handle';
      case 'tiktok':
        return 'https://www.tiktok.com/@$handle';
      case 'youtube':
        return 'https://www.youtube.com/@$handle';
      default:
        return 'https://$v';
    }
  }

  Future<void> _open(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      showSnackBar('url_error'.tr, 'url_error_message'.tr, ColorConstants.darkMainColor);
    }
  }

  void _openMap(BusinessUserModel user) {
    final lat = user.lat;
    final long = user.long;
    if (lat != null && lat != 0 && long != null && long != 0) {
      Get.to(() => BusinessLocationMapPage(business: user));
    } else {
      showSnackBar('location'.tr, 'location_not_on_map'.tr, ColorConstants.darkMainColor);
    }
  }

  // ─── Build ────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Obx(() {
        if (_homeController.isLoadingBrandsProfile.value) {
          return Stack(
            children: [
              EmptyStates().loadingData(),
              _backButton(onImage: false),
            ],
          );
        }
        final user = _homeController.businessUser.value;
        if (user == null) {
          return const SizedBox.shrink();
        }
        return CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _hero(user)),
            SliverToBoxAdapter(child: _productsSection()),
          ],
        );
      }),
    );
  }

  Widget _backButton({bool onImage = true}) {
    return Positioned(
      top: 0,
      left: 0,
      child: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 0, 0),
        child: Material(
          color: onImage ? const Color(0x66000000) : ColorConstants.surfaceColor,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => Get.back(),
            child: SizedBox(
              width: 34,
              height: 34,
              child: Icon(
                HugeIcons.strokeRoundedArrowLeft01,
                color: onImage ? Colors.white : ColorConstants.kPrimaryColor,
                size: 18,
              ),
            ),
          ),
        ),
      ),
    ),
    );
  }

  // ─── Üst bölüm ────────────────────────────────────────────────────────────
  Widget _hero(BusinessUserModel user) {
    final baseUrl = authController.ipAddress.value;
    final cover = user.images?.isNotEmpty == true ? user.images!.first : user.backPhoto;
    final phone = _formatPhone(user.businessPhone);
    final description = user.description.trim();
    final bool longDescription = description.length > 110;

    final socials = <({String platform, String value, IconData icon})>[
      if (user.instagram?.isNotEmpty == true) (platform: 'instagram', value: user.instagram!, icon: HugeIcons.strokeRoundedInstagram),
      if (user.tiktok?.isNotEmpty == true) (platform: 'tiktok', value: user.tiktok!, icon: HugeIcons.strokeRoundedTiktok),
      if (user.youtube?.isNotEmpty == true) (platform: 'youtube', value: user.youtube!, icon: HugeIcons.strokeRoundedYoutube),
      if (user.website?.isNotEmpty == true) (platform: 'website', value: user.website!, icon: HugeIcons.strokeRoundedGlobe02),
    ];

    return Column(
      children: [
        // Kapak
        SizedBox(
          height: 270,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CachedNetworkImage(
                imageUrl: baseUrl + cover,
                fit: BoxFit.cover,
                placeholder: (_, __) => const ImagePlaceholder(),
                errorWidget: (_, __, ___) => Image.asset(Assets.backgorundPattern3, fit: BoxFit.cover),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x59000000), Color(0x00000000), Color(0x40092104)],
                    stops: [0, .45, 1],
                  ),
                ),
              ),
              _backButton(),
            ],
          ),
        ),
        // Beyaz kart (kapağın üstüne biner)
        Transform.translate(
          offset: const Offset(0, -34),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Transform.translate(
                  offset: const Offset(0, -36),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        width: 84,
                        height: 84,
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: const [BoxShadow(color: Color(0x33092104), blurRadius: 14, offset: Offset(0, 6))],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: CachedNetworkImage(
                            imageUrl: baseUrl + user.backPhoto,
                            fit: BoxFit.cover,
                            placeholder: (_, __) => const ImagePlaceholder(),
                            errorWidget: (_, __, ___) => const ImagePlaceholder(failed: true),
                          ),
                        ),
                      ),
                      const Spacer(),
                    ],
                  ),
                ),
                Transform.translate(
                  offset: const Offset(0, -22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.businessName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: ColorConstants.kPrimaryColor,
                          fontSize: 25,
                          height: 1.1,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                      if (user.address?.isNotEmpty == true) ...[
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: () => _openMap(user),
                          child: Row(
                            children: [
                              const Icon(HugeIcons.strokeRoundedLocation01, size: 16, color: ColorConstants.kSecondaryColor),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  user.address!,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: ColorConstants.mutedTextColor,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      _statsRow(user),
                      if (description.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        AnimatedSize(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOut,
                          alignment: Alignment.topCenter,
                          child: Text(
                            description,
                            maxLines: _isDescriptionExpanded ? null : 3,
                            overflow: _isDescriptionExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
                            style: TextStyle(
                              color: ColorConstants.darkMainColor.withOpacity(.72),
                              fontSize: 14.5,
                              height: 1.45,
                            ),
                          ),
                        ),
                        if (longDescription)
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => setState(() => _isDescriptionExpanded = !_isDescriptionExpanded),
                            child: Padding(
                              padding: const EdgeInsets.only(top: 6, bottom: 2),
                              child: Text(
                                _isDescriptionExpanded ? 'show_less'.tr : 'show_more'.tr,
                                style: const TextStyle(
                                  color: ColorConstants.kSecondaryColor,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13.5,
                                ),
                              ),
                            ),
                          ),
                      ],
                      if (phone.isNotEmpty || socials.isNotEmpty || (user.lat ?? 0) != 0) ...[
                        const SizedBox(height: 14),
                        _ContactPill(
                          label: 'call'.tr,
                          onTap: () => _showContactSheet(user, phone, socials),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _compact(int n) {
    if (n >= 1000000) {
      return '${(n / 1000000).toStringAsFixed(1)}M';
    }
    if (n >= 1000) {
      return '${(n / 1000).toStringAsFixed(1)}K';
    }
    return '$n';
  }

  Widget _statsRow(BusinessUserModel user) {
    return Obx(
      () => FutureBuilder<List<ProductModel>?>(
        future: _homeController.productsFuture.value,
        builder: (context, snapshot) {
          final products = snapshot.data;
          final int productCount = products?.length ?? user.productCount ?? 0;
          final int viewCount = products?.fold<int>(0, (sum, p) => sum + p.viewCount) ?? 0;
          return Row(
            children: [
              _StatInline(icon: HugeIcons.strokeRoundedGridView, value: _compact(productCount), label: 'posts'.tr),
              Container(
                width: 1,
                height: 14,
                margin: const EdgeInsets.symmetric(horizontal: 12),
                color: ColorConstants.lineColor,
              ),
              _StatInline(icon: HugeIcons.strokeRoundedView, value: _compact(viewCount), label: 'view_count'.tr),
            ],
          );
        },
      ),
    );
  }

  void _showContactSheet(
    BusinessUserModel user,
    String phone,
    List<({String platform, String value, IconData icon})> socials,
  ) {
    Widget row({required IconData icon, required String title, required String subtitle, required VoidCallback onTap}) {
      return Material(
        color: ColorConstants.surfaceColor,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () {
            Get.back();
            onTap();
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: ColorConstants.kThirdColor.withOpacity(.5),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(icon, size: 20, color: ColorConstants.kPrimaryColor),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(fontSize: 12, color: ColorConstants.mutedTextColor, fontWeight: FontWeight.w600),
                      ),
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          color: ColorConstants.kPrimaryColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(HugeIcons.strokeRoundedArrowRight01, size: 18, color: ColorConstants.mutedTextColor),
              ],
            ),
          ),
        ),
      );
    }

    Get.bottomSheet(
      SafeArea(
        child: Container(
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          constraints: BoxConstraints(maxHeight: Get.height * .75),
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: ColorConstants.lineColor, borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(left: 4, bottom: 12),
                  child: Text(
                    user.businessName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: ColorConstants.kPrimaryColor, fontSize: 19, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  physics: const BouncingScrollPhysics(),
                  children: [
                    if (phone.isNotEmpty) ...[
                      row(
                        icon: HugeIcons.strokeRoundedCall02,
                        title: 'phone_number'.tr,
                        subtitle: phone,
                        onTap: () => _homeController.makePhoneCall(phone),
                      ),
                      const SizedBox(height: 8),
                    ],
                    if ((user.lat ?? 0) != 0 && (user.long ?? 0) != 0) ...[
                      row(
                        icon: HugeIcons.strokeRoundedMaping,
                        title: 'location'.tr,
                        subtitle: user.address?.isNotEmpty == true ? user.address! : 'select_location'.tr,
                        onTap: () => _openMap(user),
                      ),
                      const SizedBox(height: 8),
                    ],
                    ...socials.map(
                      (s) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: row(
                          icon: s.icon,
                          title: s.platform.tr,
                          subtitle: _chipLabel(s.platform, s.value),
                          onTap: () => _open(_socialUrl(s.platform, s.value)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
    );
  }

  String _chipLabel(String platform, String value) {
    final v = value.trim();
    if (platform == 'website') {
      return Uri.tryParse(v)?.host.isNotEmpty == true ? Uri.parse(v).host : v;
    }
    if (v.startsWith('http')) {
      final cleaned = v.split('/').where((p) => p.isNotEmpty).last;
      return cleaned.startsWith('@') ? cleaned : '@$cleaned';
    }
    return v.startsWith('@') ? v : '@$v';
  }

  // ─── Ürünler ──────────────────────────────────────────────────────────────
  Widget _productsSection() {
    return Transform.translate(
      offset: const Offset(0, -34),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: Text(
              'tab2'.tr,
              style: const TextStyle(
                color: ColorConstants.kPrimaryColor,
                fontSize: 20,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
          ),
          Obx(
            () => FutureBuilder<List<ProductModel>?>(
              future: _homeController.productsFuture.value,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Padding(padding: const EdgeInsets.symmetric(vertical: 40), child: EmptyStates().loadingData());
                } else if (snapshot.hasError) {
                  return EmptyStates().errorData(snapshot.error.toString());
                } else if (snapshot.data == null || snapshot.data!.isEmpty) {
                  return Padding(padding: const EdgeInsets.symmetric(vertical: 30), child: EmptyStates().noDataAvailable());
                }
                final products = snapshot.data!;
                return LayoutBuilder(
                  builder: (context, constraints) => MasonryGridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                    gridDelegate: SliverSimpleGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: ((constraints.maxWidth - 5) / 220).floor().clamp(2, 5),
                    ),
                    itemCount: products.length,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    itemBuilder: (context, index) {
                      final product = products[index];
                      return AspectRatio(
                        aspectRatio: ProductTile.staggerRatio(index),
                        child: ProductTile(
                          key: ValueKey(product.id),
                          product: product,
                          width: double.infinity,
                          borderRadius: 22,
                          businessUserID: widget.businessUserModelFromOutside.userID.toString(),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactPill extends StatelessWidget {
  const _ContactPill({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ColorConstants.surfaceColor,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(HugeIcons.strokeRoundedCall02, size: 17, color: ColorConstants.kSecondaryColor),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: ColorConstants.kPrimaryColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 6),
              const Icon(HugeIcons.strokeRoundedArrowUp01, size: 16, color: ColorConstants.mutedTextColor),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatInline extends StatelessWidget {
  const _StatInline({required this.icon, required this.value, required this.label});
  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: ColorConstants.kSecondaryColor),
        const SizedBox(width: 6),
        Text(
          value,
          style: const TextStyle(color: ColorConstants.kPrimaryColor, fontSize: 15, fontWeight: FontWeight.w800),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(color: ColorConstants.mutedTextColor, fontSize: 13.5, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}
