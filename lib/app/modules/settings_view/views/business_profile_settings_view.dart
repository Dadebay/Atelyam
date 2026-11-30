// ignore_for_file: deprecated_member_use

import 'package:atelyam/app/product/custom_widgets/atelyam_shimmer.dart';
import 'package:atelyam/app/data/service/product_service.dart';
import 'package:atelyam/app/modules/business_view/views/business_splash_view.dart';
import 'package:atelyam/app/modules/settings_view/controllers/settings_controller.dart';
import 'package:atelyam/app/modules/settings_view/views/product_components/create_product.view.dart';
import 'package:atelyam/app/modules/settings_view/views/product_components/edit_product_view.dart';
import 'package:atelyam/app/product/custom_widgets/index.dart';
import 'package:atelyam/app/product/initialize/firebase_analytics_service.dart';
import 'package:atelyam/app/product/custom_widgets/product_tile.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:hugeicons/hugeicons.dart';

class BusinessProfileSettingsView extends StatefulWidget {
  final GetMyStatusModel businessUser;
  const BusinessProfileSettingsView({required this.businessUser, super.key});

  @override
  State<BusinessProfileSettingsView> createState() => _BusinessProfileSettingsViewState();
}

class _BusinessProfileSettingsViewState extends State<BusinessProfileSettingsView> with SingleTickerProviderStateMixin {
  final AuthController authController = Get.find<AuthController>();
  final NewSettingsPageController settingsController = Get.put(NewSettingsPageController());

  late final TabController _tabController;
  List<ProductModel>? _products;
  bool _loading = true;
  int _totalViewCount = 0;
  int _productCount = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadProducts();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadProducts() async {
    final result = await ProductService().getMyProducts();
    if (mounted && result != null) {
      setState(() {
        _products = result['products'] as List<ProductModel>? ?? [];
        _totalViewCount = result['totalviewcount'] as int? ?? 0;
        _productCount = result['productcount'] as int? ?? 0;
        _loading = false;
      });
    } else if (mounted) {
      setState(() {
        _products = [];
        _totalViewCount = 0;
        _productCount = 0;
        _loading = false;
      });
    }
  }

  // ─── Build ────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: NestedScrollView(
        headerSliverBuilder: (context, _) => [
          _buildSliverHeader(),
        ],
        body: TabBarView(
          controller: _tabController,
          children: [
            // ── Tab 1: My Products ──
            _loading
                ? EmptyStates().loadingData()
                : (_products == null || _products!.isEmpty)
                    ? _buildEmptyProducts()
                    : _buildProductsGrid(),
            // ── Tab 2: Favorites ──
            _buildFavoritesTab(),
          ],
        ),
      ),
    );
  }

  // ─── Sliver header ────────────────────────────────────────────────────────
  SliverToBoxAdapter _buildSliverHeader() {
    final bu = widget.businessUser;
    final String photoUrl = (bu.backPhoto != null && bu.backPhoto!.isNotEmpty) ? authController.ipAddress.value + bu.backPhoto! : '';
    final bool hasAddress = bu.address != null && bu.address!.isNotEmpty;
    final bool hasDescription = bu.description != null && bu.description!.isNotEmpty;

    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Hero card ──
          Container(
            margin: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [ColorConstants.kSecondaryColor, ColorConstants.kPrimaryColor],
              ),
              boxShadow: const [BoxShadow(color: Color(0x33092104), blurRadius: 18, offset: Offset(0, 8))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 74,
                      height: 74,
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(26),
                        color: ColorConstants.kThirdColor,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(23),
                        child: photoUrl.isNotEmpty
                            ? CachedNetworkImage(
                                imageUrl: photoUrl,
                                fit: BoxFit.cover,
                                placeholder: (_, __) => const AtelyamShimmerBox(),
                                errorWidget: (_, __, ___) => _defaultAvatar(),
                              )
                            : _defaultAvatar(),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            bu.businessName ?? '',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 20,
                              height: 1.15,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: -0.3,
                            ),
                          ),
                          if (hasAddress) ...[
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                const Icon(HugeIcons.strokeRoundedMaping, size: 15, color: ColorConstants.kThirdColor),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    bu.address!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 13, color: Color(0xCCFFFFFF), fontWeight: FontWeight.w500),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                if (hasDescription) ...[
                  const SizedBox(height: 14),
                  Text(
                    bu.description!,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13.5, height: 1.35, color: Color(0xCCFFFFFF)),
                  ),
                ],
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: _StatCard(count: _productCount, label: 'posts'.tr, icon: Icons.grid_view_rounded)),
                    const SizedBox(width: 10),
                    Expanded(child: _StatCard(count: _totalViewCount, label: 'view_count'.tr, icon: IconlyLight.show)),
                  ],
                ),
                const SizedBox(height: 14),
                _ActionButton(
                  label: 'atelyam_business'.tr,
                  icon: HugeIcons.strokeRoundedDashboardSquare02,
                  isPrimary: true,
                  onTap: () {
                    FirebaseAnalyticsService.instance().logOpenBusinessSection(
                      businessName: bu.businessName ?? '',
                    );
                    Get.to(
                      () => BusinessSplashView(businessUser: bu),
                      transition: Transition.fadeIn,
                      duration: const Duration(milliseconds: 400),
                    );
                  },
                ),
              ],
            ),
          ),

          // ── Segmented tab bar ──
          Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: ColorConstants.surfaceColor,
              borderRadius: BorderRadius.circular(18),
            ),
            child: TabBar(
              controller: _tabController,
              dividerColor: Colors.transparent,
              indicatorSize: TabBarIndicatorSize.tab,
              splashBorderRadius: BorderRadius.circular(14),
              labelColor: ColorConstants.kPrimaryColor,
              unselectedLabelColor: ColorConstants.mutedTextColor,
              indicator: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: const [BoxShadow(color: Color(0x14092104), blurRadius: 8, offset: Offset(0, 2))],
              ),
              labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
              tabs: [
                Tab(height: 40, text: 'tab2Settings'.tr),
                Tab(height: 40, text: 'favorites'.tr),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Product grid ─────────────────────────────────────────────────────────
  Widget _buildProductsGrid() {
    return LayoutBuilder(
      builder: (context, constraints) => MasonryGridView.builder(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
        physics: const BouncingScrollPhysics(),
        gridDelegate: SliverSimpleGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: ((constraints.maxWidth - 8) / 220).floor().clamp(2, 5),
        ),
        itemCount: _products!.length,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        itemBuilder: (context, index) {
          final product = _products![index];
          return AspectRatio(
            aspectRatio: ProductTile.staggerRatio(index),
            child: ProductTile(
              key: ValueKey(product.id),
              product: product,
              width: double.infinity,
              borderRadius: 22,
              onTap: () async {
                final result = await Get.to(() => UpdateProductView(product: product));
                if (result == true) {
                  _loadProducts();
                }
              },
            ),
          );
        },
      ),
    );
  }

  // ─── Favorites tab (inline) ───────────────────────────────────────────────
  Widget _buildFavoritesTab() {
    return Obx(() {
      final favorites = settingsController.favoriteProducts;
      if (favorites.isEmpty) {
        return SingleChildScrollView(child: EmptyStates().noFavoritesFound());
      }
      return LayoutBuilder(
        builder: (context, constraints) => MasonryGridView.builder(
          gridDelegate: SliverSimpleGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: ((constraints.maxWidth - 8) / 220).floor().clamp(2, 5),
          ),
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
          itemCount: favorites.length,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          itemBuilder: (context, index) {
            final product = favorites[index];
            return AspectRatio(
              aspectRatio: ProductTile.staggerRatio(index),
              child: ProductTile(
                key: ValueKey(product.id),
                product: product,
                width: double.infinity,
                borderRadius: 22,
              ),
            );
          },
        ),
      );
    });
  }

  Widget _buildEmptyProducts() {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          EmptyStates().noDataAvailablePage(textColor: ColorConstants.kPrimaryColor),
          Padding(
            padding: const EdgeInsets.all(16),
            child: AgreeButton(
              onTap: () async {
                final result = await Get.to(() => CreateProductView());
                if (result == true) _loadProducts();
              },
              text: 'add_product',
            ),
          ),
        ],
      ),
    );
  }

  Widget _defaultAvatar() {
    return Container(
      color: Colors.grey.shade200,
      child: const Icon(IconlyLight.profile, size: 40, color: Colors.grey),
    );
  }
}

// ─── Stat card widget ─────────────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final int count;
  final String label;
  final IconData icon;
  const _StatCard({required this.count, required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0x1FFFFFFF),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0x26FFFFFF)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: ColorConstants.kThirdColor),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$count',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: Color(0xB3FFFFFF)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Action button widget ─────────────────────────────────────────────────────
class _ActionButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final bool isPrimary;

  const _ActionButton({
    required this.label,
    required this.onTap,
    this.icon,
    this.isPrimary = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ColorConstants.kThirdColor,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: ColorConstants.kPrimaryColor),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: ColorConstants.kPrimaryColor),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.arrow_forward_rounded, size: 18, color: ColorConstants.kPrimaryColor),
            ],
          ),
        ),
      ),
    );
  }
}
