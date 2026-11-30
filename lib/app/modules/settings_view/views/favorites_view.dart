import 'dart:async';

import 'package:atelyam/app/modules/settings_view/controllers/settings_controller.dart';
import 'package:atelyam/app/modules/settings_view/components/profile_app_bar.dart';
import 'package:atelyam/app/product/custom_widgets/index.dart';
import 'package:atelyam/app/product/custom_widgets/product_tile.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:atelyam/app/utils/adaptive_layout.dart';

class FavoritesView extends StatefulWidget {
  const FavoritesView({super.key});

  @override
  State<FavoritesView> createState() => _FavoritesViewState();
}

class _FavoritesViewState extends State<FavoritesView> {
  final NewSettingsPageController settingsController = Get.put(NewSettingsPageController());

  @override
  void initState() {
    super.initState();
    unawaited(settingsController.syncFavoriteProducts());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstants.whiteMainColor,
      appBar: ProfileAppBar(title: 'favorites'.tr),
      body: AdaptiveLayout.centeredContent(
        child: Obx(() {
          if (settingsController.favoriteProducts.isEmpty) {
            return Center(child: EmptyStates().noFavoritesFound());
          }

          return LayoutBuilder(
            builder: (context, constraints) => MasonryGridView.builder(
              gridDelegate: SliverSimpleGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: AdaptiveLayout.gridColumns(
                  constraints.maxWidth,
                  horizontalPadding: 20,
                ),
              ),
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 24),
              itemCount: settingsController.favoriteProducts.length,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              itemBuilder: (BuildContext context, int index) {
                final product = settingsController.favoriteProducts[index];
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
        }),
      ),
    );
  }
}
