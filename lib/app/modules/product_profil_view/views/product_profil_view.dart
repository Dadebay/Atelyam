import 'dart:async';

import 'package:atelyam/app/data/service/product_interaction_service.dart';
import 'package:atelyam/app/data/service/visit_tracker.dart';
import 'package:atelyam/app/modules/product_profil_view/views/components/app_bar_actions_widget.dart';
import 'package:atelyam/app/modules/product_profil_view/views/components/business_user_card.dart';
import 'package:atelyam/app/modules/product_profil_view/views/components/product_description_section.dart';
import 'package:atelyam/app/modules/product_profil_view/views/components/product_image_page_view.dart';
import 'package:atelyam/app/modules/virtual_tryon/views/virtual_tryon_view.dart';
import 'package:atelyam/app/product/custom_widgets/index.dart';
import 'package:atelyam/app/product/custom_widgets/product_tile.dart';
import 'package:atelyam/app/utils/adaptive_layout.dart';
import 'package:hugeicons/hugeicons.dart';

class ProductProfilView extends StatefulWidget {
  const ProductProfilView({
    required this.productModel,
    super.key,
    this.businessUserID,
  });
  final ProductModel productModel;
  final String? businessUserID;
  @override
  State<ProductProfilView> createState() => _ProductProfilViewState();
}

class _ProductProfilViewState extends State<ProductProfilView> {
  final ProductProfilController controller = Get.put(ProductProfilController());
  BusinessUserModel? outSideBusinessuserModel;
  late Future<BusinessUserModel?> _businessUserFuture;
  late PageController _pageController;

  static const double _sheetOverlap = 24;

  @override
  void initState() {
    super.initState();
    unawaited(VisitTracker.instance.record('product', widget.productModel.id));
    unawaited(ProductInteractionService().recordView(widget.productModel.id));
    controller.fetchImages(widget.productModel.id, widget.productModel.img);
    controller.fetchViewCount(widget.productModel.id);
    _pageController = PageController(initialPage: controller.selectedImageIndex.value);

    _businessUserFuture = BusinessUserService().fetchBusinessAccountKICI(widget.productModel.user.toInt());
    _businessUserFuture.then((model) {
      if (mounted) {
        setState(() => outSideBusinessuserModel = model);
      }
    }).catchError((_) {});

    ever(controller.selectedImageIndex, (int index) {
      if (_pageController.hasClients && _pageController.page?.round() != index) {
        _pageController.animateToPage(
          index,
          duration: const Duration(milliseconds: 300),
          curve: Curves.ease,
        );
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  String _compact(int n) {
    if (n >= 1000000) {
      return '${(n / 1000000).toStringAsFixed(n >= 10000000 ? 0 : 1)}M';
    }
    if (n >= 1000) {
      return '${(n / 1000).toStringAsFixed(n >= 10000 ? 0 : 1)}K';
    }
    return '$n';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstants.whiteMainColor,
      bottomNavigationBar: _bottomBar(),
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (AdaptiveLayout.isTablet(constraints.maxWidth)) {
            return _tabletBody();
          }
          return _phoneBody(constraints.maxHeight);
        },
      ),
    );
  }

  // ─── Telefon ──────────────────────────────────────────────────────────────
  Widget _phoneBody(double height) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          SizedBox(
            height: height * 0.7,
            width: double.infinity,
            child: _gallery(),
          ),
          Transform.translate(
            offset: const Offset(0, -_sheetOverlap),
            child: _detailsSheet(),
          ),
        ],
      ),
    );
  }

  Widget _gallery() {
    return Stack(
      fit: StackFit.expand,
      children: [
        ProductImagePageView(
          controller: controller,
          pageController: _pageController,
          bottomInset: _sheetOverlap,
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Material(
                  color: const Color(0xB3FFFFFF),
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => Get.back(),
                    child: const SizedBox(
                      width: 40,
                      height: 40,
                      child: Icon(HugeIcons.strokeRoundedArrowLeft01, color: ColorConstants.kPrimaryColor, size: 20),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Obx(
                  () => Container(
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: const Color(0x66000000),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(HugeIcons.strokeRoundedView, size: 16, color: Colors.white),
                        const SizedBox(width: 6),
                        Text(
                          _compact(controller.viewCount.value),
                          maxLines: 1,
                          softWrap: false,
                          style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                AppBarActionsWidget(
                  productModel: widget.productModel,
                  phoneNumber: outSideBusinessuserModel?.businessPhone ?? '',
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _detailsSheet() {
    final price = productPriceLabel(widget.productModel);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
      decoration: const BoxDecoration(
        color: ColorConstants.whiteMainColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: ColorConstants.lineColor, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            widget.productModel.name,
            style: const TextStyle(
              color: ColorConstants.kPrimaryColor,
              fontSize: 21,
              height: 1.15,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),
          if (price != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: ColorConstants.kThirdColor.withOpacity(.5),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                price,
                style: const TextStyle(
                  color: ColorConstants.kPrimaryColor,
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          _businessSection(),
          const SizedBox(height: 16),
          ProductDescriptionSection(productModel: widget.productModel),
        ],
      ),
    );
  }

  Widget _businessSection() {
    return FutureBuilder<BusinessUserModel?>(
      future: _businessUserFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            height: 62,
            decoration: BoxDecoration(color: ColorConstants.surfaceColor, borderRadius: BorderRadius.circular(22)),
          );
        }
        if (snapshot.hasData && snapshot.data != null) {
          return BusinessUserCard(
            businessUserModel: snapshot.data!,
            productModel: widget.productModel,
            businessUserID: widget.businessUserID,
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  // ─── Alt çubuk: fiyat + ara ───────────────────────────────────────────────
  Widget? _bottomBar() {
    final phone = outSideBusinessuserModel?.businessPhone ?? '';
    if (phone.isEmpty) {
      return null;
    }
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: ColorConstants.lineColor)),
      ),
      child: SafeArea(
        top: false,
        child: Material(
          color: ColorConstants.kPrimaryColor,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              HapticFeedback.selectionClick();
              makeProductPhoneCall(phone);
            },
            child: Container(
              height: 48,
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(HugeIcons.strokeRoundedCall02, color: ColorConstants.kThirdColor, size: 20),
                  const SizedBox(width: 10),
                  Text(
                    'call'.tr,
                    style: const TextStyle(color: Colors.white, fontSize: 15.5, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ─── Tablet ───────────────────────────────────────────────────────────────
  Widget _tabletBody() {
    return SafeArea(
      child: AdaptiveLayout.centeredContent(
        maxWidth: 1240,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Expanded(
                flex: 6,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: _gallery(),
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                flex: 5,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: _detailsSheet(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Virtual Try-On Butonu
  // ignore: unused_element
  Widget _buildTryOnButton() {
    final authController = Get.find<AuthController>();
    final garmentImageUrl = authController.ipAddress.value + widget.productModel.img;

    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ColorConstants.whiteMainColor,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade300,
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {
                  Get.to(
                    () => VirtualTryOnView(
                      productModel: widget.productModel,
                      garmentImageUrl: garmentImageUrl,
                    ),
                  );
                },
                icon: Icon(Icons.checkroom_rounded, size: 24),
                label: Text(
                  'Üzerimde Dene (AI)',
                  style: TextStyle(
                    fontSize: AppFontSizes.fontSize18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorConstants.kPrimaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadii.borderRadius20,
                  ),
                  elevation: 2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
