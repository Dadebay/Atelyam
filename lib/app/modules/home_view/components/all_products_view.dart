import 'package:atelyam/app/product/custom_widgets/index.dart';
import 'package:atelyam/app/product/custom_widgets/product_tile.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:atelyam/app/utils/adaptive_layout.dart';

class AllProductsView extends StatefulWidget {
  final String title;
  final int id;
  const AllProductsView({required this.title, required this.id, super.key});

  @override
  State<AllProductsView> createState() => _AllProductsViewState();
}

class _AllProductsViewState extends State<AllProductsView> {
  final HomeController _homeController = Get.find<HomeController>();

  /// Genişlik/yükseklik oranları; sırayla tekrarlanarak düzensiz (staggered) ızgara yapar.
  static const List<double> _ratios = [0.72, 0.92, 0.82, 0.68, 0.98, 0.78];

  @override
  void initState() {
    super.initState();
    _homeController.initializeProducts(widget.id);
    _homeController.isFilterExpanded.value = false;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: true,
      top: false,
      child: Scaffold(
        backgroundColor: ColorConstants.whiteMainColor,
        body: AdaptiveLayout.centeredContent(
          child: Obx(() {
            return Stack(
              children: [
                if (_homeController.isLoadingProducts.value)
                  EmptyStates().loadingData()
                else if (_homeController.allProducts.isEmpty)
                  Positioned.fill(
                    child: EmptyStates().noDataAvailablePage(
                      textColor: ColorConstants.whiteMainColor,
                    ),
                  )
                else
                  _buildProductGrid(),
                _buildFilterContainer(context),
                _appBar(),
              ],
            );
          }),
        ),
      ),
    );
  }

  Container _appBar() {
    return Container(
      height: kToolbarHeight + 40,
      padding: const EdgeInsets.only(left: 15, right: 15, top: 35),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 45,
            child: ElevatedButton(
              onPressed: () {
                Get.back();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: ColorConstants.surfaceColor,
                elevation: 0,
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadii.borderRadius15,
                  side: const BorderSide(color: ColorConstants.lineColor),
                ),
              ),
              child: const Icon(
                IconlyLight.arrow_left_2,
                color: ColorConstants.kPrimaryColor,
              ),
            ),
          ),
          Expanded(
            child: Text(
              widget.title.tr,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: ColorConstants.kPrimaryColor,
                fontSize: AppFontSizes.fontSize20 + 2,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SizedBox(
            width: 50,
          ),
        ],
      ),
    );
  }

  Widget _buildProductGrid() {
    return Positioned.fill(
      child: SmartRefresher(
        controller: _homeController.refreshController,
        enablePullUp: true,
        scrollDirection: Axis.vertical,
        onRefresh: () => _homeController.refreshProducts(widget.id),
        onLoading: () => _homeController.loadMoreProducts(widget.id),
        child: Container(
          margin: const EdgeInsets.only(top: kToolbarHeight + 40),
          child: LayoutBuilder(
            builder: (context, constraints) => MasonryGridView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 100),
              gridDelegate: SliverSimpleGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: AdaptiveLayout.gridColumns(
                  constraints.maxWidth,
                  horizontalPadding: 20,
                ),
              ),
              itemCount: _homeController.allProducts.length,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              itemBuilder: (context, index) {
                final product = _homeController.allProducts[index];
                // Kartlar farklı yüksekliklerde olduğu için gerçek staggered görünüm oluşur.
                return AspectRatio(
                  aspectRatio: _ratios[index % _ratios.length],
                  child: ProductTile(
                    key: ValueKey(product.id),
                    product: product,
                    width: double.infinity,
                    borderRadius: 22,
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterContainer(BuildContext context) {
    return Obx(() {
      return Align(
        alignment: Alignment.bottomCenter,
        child: GestureDetector(
          onTap: () {
            _homeController.isFilterExpanded.toggle();
          },
          child: AnimatedContainer(
            height: _homeController.isFilterExpanded.value ? MediaQuery.of(context).size.height * 0.42 : 60,
            margin: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            alignment: Alignment.topCenter,
            decoration: BoxDecoration(
              color: ColorConstants.whiteMainColor,
              borderRadius: BorderRadii.borderRadius20,
            ),
            duration: const Duration(milliseconds: 400),
            transformAlignment: Alignment.bottomCenter,
            child: _homeController.isFilterExpanded.value
                ? ListView(
                    physics: NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.only(top: 10),
                    children: [
                      radioListTileButton(
                        text: 'last',
                        value: FilterOption.last,
                      ),
                      radioListTileButton(
                        text: 'first',
                        value: FilterOption.first,
                      ),
                      radioListTileButton(
                        text: 'viewcount',
                        value: FilterOption.viewCount,
                      ),
                      radioListTileButton(
                        text: 'LowPrice',
                        value: FilterOption.lowPrice,
                      ),
                      radioListTileButton(
                        text: 'HighPrice',
                        value: FilterOption.highPrice,
                      ),
                      TextButton(
                        onPressed: () {
                          _homeController.isFilterExpanded.toggle();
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
                  )
                : Center(
                    child: Text(
                      'filter'.tr,
                      style: TextStyle(
                        color: ColorConstants.darkMainColor,
                        fontSize: AppFontSizes.fontSize20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
          ),
        ),
      );
    });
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
            fontWeight: _homeController.selectedFilter.value == value ? FontWeight.bold : FontWeight.w300,
          ),
        ),
        value: value,
        groupValue: _homeController.selectedFilter.value,
        onChanged: (FilterOption? value) {
          if (value != null) {
            _homeController.selectedFilter.value = value;
            _homeController.activeFilter.value = text.toString();
            _homeController.allProducts.clear();
            _homeController.loadProducts(widget.id);
            _homeController.currentPage.value = 1;
            _homeController.isFilterExpanded.toggle();
          }
        },
      ),
    );
  }
}
