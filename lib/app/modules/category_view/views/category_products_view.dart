import 'package:atelyam/app/modules/category_view/components/category_hero_image.dart';
import 'package:atelyam/app/data/service/visit_tracker.dart';
import 'package:atelyam/app/modules/category_view/controllers/category_controller.dart';
import 'package:atelyam/app/product/custom_widgets/index.dart';
import 'package:atelyam/app/product/custom_widgets/product_tile.dart';
import 'package:atelyam/app/product/custom_widgets/transparent_app_bar.dart';
import 'package:atelyam/app/utils/adaptive_layout.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class CategoryProductView extends StatefulWidget {
  final CategoryModel categoryModel;

  const CategoryProductView({required this.categoryModel, super.key});

  @override
  State<CategoryProductView> createState() => _CategoryProductViewState();
}

class _CategoryProductViewState extends State<CategoryProductView> {
  final CategoryController _categoryController = Get.put(CategoryController());
  final AuthController authController = Get.find();
  @override
  void initState() {
    super.initState();
    VisitTracker.instance.record('category', widget.categoryModel.id);
    _categoryController.initializeProducts(widget.categoryModel.id);
  }

  @override
  Widget build(BuildContext context) {
    final headerHeight = MediaQuery.sizeOf(context).height * 0.15;
    return WillPopScope(
      onWillPop: () async {
        print('🔴 CategoryProductView: WillPop - Clearing focus');
        // Klavyeyi kapat ve focus'u temizle
        FocusScope.of(context).unfocus();
        return true;
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: AdaptiveLayout.centeredContent(
          child: Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: _imagePart(headerHeight),
              ),
              TransparentAppBar(
                title: widget.categoryModel.localizedName,
                removeLeading: false,
                color: ColorConstants.whiteMainColor,
                actions: [
                  Obx(
                    () => Container(
                      margin: EdgeInsets.only(right: 16),
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white30,
                        borderRadius: BorderRadii.borderRadius10,
                        border: Border.all(
                          color: ColorConstants.whiteMainColor,
                          width: 1,
                        ),
                      ),
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        iconSize: 26,
                        icon: Icon(
                          _categoryController.isFilterExpanded.value
                              ? Icons.close
                              : IconlyLight.filter,
                          color: ColorConstants.whiteMainColor,
                        ),
                        onPressed: () {
                          _showFilterBottomSheet(context);
                        },
                      ),
                    ),
                  ),
                ],
              ),
              Positioned(
                top: headerHeight,
                bottom: 0,
                left: 0,
                right: 0,
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    decoration: BoxDecoration(
                      color: ColorConstants.whiteMainColor,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                    ),
                    child: Obx(
                      () {
                        if (_categoryController.isLoadingProducts.value) {
                          return EmptyStates().loadingData();
                        } else if (_categoryController.allProducts.isEmpty) {
                          return EmptyStates().noDataAvailablePage(
                            textColor: ColorConstants.darkMainColor,
                          );
                        } else {
                          return _buildProductGrid();
                        }
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  SizedBox _imagePart(double headerHeight) {
    final logo = widget.categoryModel.logo;
    final hasLogo = logo != null && logo.isNotEmpty && logo != 'null';
    return SizedBox(
      height: headerHeight,
      child: CategoryHeroImage(
        categoryId: widget.categoryModel.id,
        imageUrl: hasLogo ? '${authController.ipAddress.value}$logo' : null,
        borderRadius: BorderRadii.borderRadius30,
      ),
    );
  }

  Widget _buildProductGrid() {
    return SmartRefresher(
      controller: _categoryController.refreshController,
      enablePullUp: true,
      scrollDirection: Axis.vertical,
      onRefresh: () =>
          _categoryController.refreshProducts(widget.categoryModel.id),
      onLoading: () {
        print('🔵 Loading more products...');
        _categoryController.loadMoreProducts(widget.categoryModel.id);
      },
      child: LayoutBuilder(
        builder: (context, constraints) => MasonryGridView.builder(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            1,
            18,
            1,
            MediaQuery.paddingOf(context).bottom + 16,
          ),
          gridDelegate: SliverSimpleGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: AdaptiveLayout.gridColumns(
              constraints.maxWidth,
              horizontalPadding: 0,
            ),
          ),
          itemCount: _categoryController.allProducts.length,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          itemBuilder: (context, index) {
            return AspectRatio(
              aspectRatio: ProductTile.aspectRatio,
              child: DiscoveryCard(
                productModel: _categoryController.allProducts[index],
                homePageStyle: false,
              ),
            );
          },
        ),
      ),
    );
  }

  void _showFilterBottomSheet(BuildContext context) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.only(top: 15, right: 8, left: 8, bottom: 40),
        decoration: BoxDecoration(
          color: ColorConstants.whiteMainColor,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'filter'.tr,
              style: TextStyle(
                color: ColorConstants.darkMainColor,
                fontSize: AppFontSizes.fontSize20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            radioListTileButton(text: 'last', value: FilterOption.last),
            radioListTileButton(text: 'first', value: FilterOption.first),
            radioListTileButton(
              text: 'viewcount',
              value: FilterOption.viewCount,
            ),
            radioListTileButton(text: 'LowPrice', value: FilterOption.lowPrice),
            radioListTileButton(
              text: 'HighPrice',
              value: FilterOption.highPrice,
            ),
            TextButton(
              onPressed: () {
                Get.back();
              },
              child: Text(
                'cancel'.tr,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: AppFontSizes.fontSize20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget radioListTileButton({
    required String text,
    required FilterOption value,
  }) {
    return Obx(
      () => RadioListTile(
        title: Text(
          text.tr,
          maxLines: 1,
          style: TextStyle(
            color: ColorConstants.darkMainColor,
            fontSize: AppFontSizes.fontSize16,
            fontWeight: _categoryController.selectedFilter.value == value
                ? FontWeight.bold
                : FontWeight.w400,
          ),
        ),
        value: value,
        activeColor: ColorConstants.kSecondaryColor,
        groupValue: _categoryController.selectedFilter.value,
        onChanged: (FilterOption? value) {
          if (value != null) {
            _categoryController.selectedFilter.value = value;
            _categoryController.activeFilter.value = text.toString();
            _categoryController.initializeProducts(widget.categoryModel.id);
            Get.back();
          }
        },
      ),
    );
  }
}
