// ignore_for_file: deprecated_member_use

import 'package:atelyam/app/data/models/business_category_model.dart';
import 'package:atelyam/app/modules/home_view/components/business_category_view/all_business_users_view.dart';
import 'package:atelyam/app/modules/home_view/controllers/business_category_controller.dart';
import 'package:atelyam/app/modules/home_view/views/widgets/home_shimmer.dart';
import 'package:atelyam/app/product/custom_widgets/index.dart';
import 'package:atelyam/app/product/custom_widgets/product_tile.dart';

/// İşletme türleri: yuvarlak görsel + altında isim.
class BusinessCategoryView extends GetView<BusinessCategoryController> {
  final double screenWidth;
  final Future<List<BusinessCategoryModel>?> categoriesFuture;
  BusinessCategoryView({
    required this.screenWidth,
    required this.categoriesFuture,
    super.key,
  });
  final AuthController authController = Get.find();

  static const double _avatarSize = 70;
  static const double _itemWidth = 86;

  /// Her kategoriye farklı pastel degrade verilir.
  static const List<List<Color>> _tints = [
    [Color(0xFFE3F6DC), Color(0xFFB6F1A7)],
    [Color(0xFFFFE9E1), Color(0xFFFFC9B5)],
    [Color(0xFFE5EBFF), Color(0xFFC3CFFF)],
    [Color(0xFFFFF3D6), Color(0xFFFFDE8F)],
    [Color(0xFFF3E4FF), Color(0xFFDDBBFF)],
    [Color(0xFFDDF4F5), Color(0xFFA9E3E6)],
  ];
  static const Map<int, String> _categoryIcons = {
    2: 'assets/image/business_categories/fashion_house.png',
    4: 'assets/image/business_categories/beauty_salon.png',
    6: 'assets/image/business_categories/wedding_dresses.png',
    7: 'assets/image/business_categories/shoes.png',
    8: 'assets/image/business_categories/bags.png',
    9: 'assets/image/business_categories/jewelry.png',
    10: 'assets/image/business_categories/makeup.png',
    12: 'assets/image/business_categories/ready_made.png',
    13: 'assets/image/business_categories/fabrics.png',
    14: 'assets/image/business_categories/sewing_supplies.png',
    15: 'assets/image/business_categories/sewing.png',
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListviewTopNameAndIcon(text: 'types_of_business', icon: false, onTap: () {}),
        SizedBox(
          height: 118,
          child: FutureBuilder<List<BusinessCategoryModel>?>(
            future: categoriesFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const CategoryShimmer();
              } else if (snapshot.hasError || snapshot.data == null) {
                return EmptyStates().errorData(snapshot.error.toString());
              }
              final List<BusinessCategoryModel> categories = snapshot.data!;
              return ListView.builder(
                itemCount: categories.length,
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                itemBuilder: (BuildContext context, int index) => _item(categories[index], index),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _item(BusinessCategoryModel category, int index) {
    final iconAsset = _categoryIcons[category.id];
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        Get.to(() => AllBusinessUsersView(categoryId: category.id));
        controller.setSelectedIndex(index);
      },
      child: SizedBox(
        width: _itemWidth,
        child: Column(
          children: [
            Container(
              width: _avatarSize,
              height: _avatarSize,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: _tints[index % _tints.length],
                ),
                boxShadow: [
                  BoxShadow(
                    color: _tints[index % _tints.length].last.withOpacity(.55),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: CachedNetworkImage(
                  imageUrl: Uri.parse('${authController.ipAddress.value}/')
                      .resolve(category.img)
                      .toString(),
                  fit: BoxFit.cover,
                  fadeInCurve: Curves.ease,
                  placeholder: (context, url) => const ImagePlaceholder(),
                  errorWidget: (context, url, error) => iconAsset != null
                      ? Image.asset(iconAsset, fit: BoxFit.cover)
                      : const ImagePlaceholder(failed: true),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                category.localizedName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                  height: 1.2,
                  color: ColorConstants.kPrimaryColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
