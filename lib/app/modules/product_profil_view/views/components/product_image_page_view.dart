import 'package:atelyam/app/product/custom_widgets/atelyam_shimmer.dart';
import 'package:atelyam/app/product/custom_widgets/index.dart';
import 'package:atelyam/app/product/custom_widgets/product_tile.dart';

/// Yatay kaydırmalı galeri; altta küçük önizleme şeridi.
class ProductImagePageView extends StatelessWidget {
  const ProductImagePageView({
    required this.controller,
    required this.pageController,
    this.bottomInset = 0,
    super.key,
  });

  final ProductProfilController controller;
  final PageController pageController;

  /// Üstüne binen kartın kapatacağı alan kadar önizlemeyi yukarı iter.
  final double bottomInset;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const ColoredBox(color: ColorConstants.surfaceColor, child: AtelyamShimmerBox());
      }
      final images = controller.productImages;
      return Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            controller: pageController,
            physics: const BouncingScrollPhysics(),
            itemCount: images.length,
            onPageChanged: controller.updateSelectedImageIndex,
            itemBuilder: (context, index) => GestureDetector(
              onTap: () => Get.to(() => PhotoViewPage(images: images, initialIndex: index)),
              child: CachedNetworkImage(
                imageUrl: images[index],
                fit: BoxFit.cover,
                placeholder: (_, __) => const AtelyamShimmerBox(),
                errorWidget: (_, __, ___) => const ImagePlaceholder(failed: true),
              ),
            ),
          ),
          const IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x59000000), Color(0x00000000), Color(0x00000000), Color(0x59000000)],
                  stops: [0, .22, .7, 1],
                ),
              ),
            ),
          ),
          if (images.length > 1)
            Positioned(
              left: 0,
              right: 0,
              bottom: 16 + bottomInset,
              child: SizedBox(
                height: 54,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: images.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) => Obx(() {
                    final selected = controller.selectedImageIndex.value == index;
                    return GestureDetector(
                      onTap: () => controller.updateSelectedImageIndex(index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 54,
                        height: 54,
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: selected ? Colors.white : const Color(0x66FFFFFF), width: selected ? 2 : 1),
                        ),
                        child: Opacity(
                          opacity: selected ? 1 : .7,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(13),
                            child: CachedNetworkImage(
                              imageUrl: images[index],
                              fit: BoxFit.cover,
                              placeholder: (_, __) => const AtelyamShimmerBox(),
                              errorWidget: (_, __, ___) => const ImagePlaceholder(failed: true),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
        ],
      );
    });
  }
}
