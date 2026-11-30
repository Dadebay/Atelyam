import 'package:atelyam/app/modules/home_view/views/widgets/home_product_card.dart';
import 'package:atelyam/app/product/custom_widgets/product_tile.dart';

import '../../../../product/custom_widgets/index.dart';

class ProductListView extends StatelessWidget {
  final Size size;
  final HashtagModel hashtagModel;
  final int rowIndex;
  final HomeController homeController = Get.find<HomeController>();

  ProductListView({
    required this.size,
    required this.hashtagModel,
    required this.rowIndex,
    super.key,
  });

  HomeCardStyle get _style => HomeCardStyle.forRow(rowIndex);
  double get _cardWidth => _style.width(size.width);
  // Gölge taşmasın diye satıra dikey boşluk eklenir.
  double get _cardHeight => _style.height(size.width);
  double get _rowHeight => _cardHeight + 20;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListviewTopNameAndIcon(
          text: hashtagModel.localizedName,
          icon: true,
          onTap: () => Get.to(() => AllProductsView(title: hashtagModel.localizedName, id: hashtagModel.id)),
        ),
        SizedBox(
          height: _rowHeight,
          child: FutureBuilder<List<ProductModel>>(
            future: homeController.fetchProductsByHashtagId(hashtagModel.id),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return _buildCollection(null);
              } else if (snapshot.hasError) {
                return EmptyStates().errorData(snapshot.hasError.toString());
              } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                return _buildCollection(snapshot.data!);
              } else {
                return EmptyStates().noDataAvailable();
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCollection(List<ProductModel>? products) {
    return ListView.separated(
      key: PageStorageKey('home-products-${hashtagModel.id}'),
      itemCount: products?.length ?? 4,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      clipBehavior: Clip.none,
      physics: products == null ? const NeverScrollableScrollPhysics() : const BouncingScrollPhysics(),
      scrollDirection: Axis.horizontal,
      separatorBuilder: (_, __) => const SizedBox(width: 14),
      itemBuilder: (context, index) => _card(products?[index], index),
    );
  }

  Widget _card(ProductModel? product, int index) {
    if (product == null) {
      return SizedBox(
        width: _cardWidth,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: const ImagePlaceholder(),
        ),
      );
    }
    return HomeProductCard(
      key: ValueKey(product.id),
      product: product,
      style: _style,
      width: _cardWidth,
      height: _cardHeight,
      position: index,
    );
  }
}
