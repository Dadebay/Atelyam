import 'package:atelyam/app/modules/discovery_view/controllers/discovery_controller.dart';
import 'package:atelyam/app/product/custom_widgets/index.dart';
import 'package:atelyam/app/product/custom_widgets/product_tile.dart';
import 'package:atelyam/app/product/initialize/firebase_analytics_service.dart';
import 'package:atelyam/app/utils/adaptive_layout.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class DiscoveryView extends StatefulWidget {
  DiscoveryView({super.key});

  @override
  State<DiscoveryView> createState() => _DiscoveryViewState();
}

class _DiscoveryViewState extends State<DiscoveryView> {
  late final DiscoveryController controller;
  late final RefreshController _refreshController;
  final ScrollController _scrollController = ScrollController();
  int _categorySelectionVersion = 0;
  final HomeController _homeController = Get.find<HomeController>();

  // Üstteki yüzen başlığın bölümleri: başlık satırı, arama alanı, kategori çipleri.
  static const double _titleHeight = 56;
  static const double _searchHeight = 62;
  static const double _chipsHeight = 46;
  static const double _collapsibleHeight = _titleHeight + _searchHeight;
  static const double _headerHeight = _collapsibleHeight + _chipsHeight;

  // Aynı genişlikte, farklı yükseklikte kartlar sütunları boşluksuz doldurur.
  static const List<double> _tileAspectRatios = [4 / 5, 2 / 3, 3 / 4, 4 / 5, 2 / 3, 3 / 4];

  @override
  void initState() {
    super.initState();
    _refreshController = RefreshController(initialRefresh: false);
    // Controller zaten varsa kullan, yoksa oluştur ve permanent yap
    if (Get.isRegistered<DiscoveryController>()) {
      controller = Get.find<DiscoveryController>();
    } else {
      controller = Get.put(DiscoveryController(), permanent: true);
    }
  }

  Future<void> _selectHashtag(HashtagModel? hashtag) async {
    FocusScope.of(context).unfocus();
    final version = ++_categorySelectionVersion;
    final headerOffset = _scrollController.hasClients
        ? _scrollController.position.pixels.clamp(0.0, _collapsibleHeight)
        : 0.0;
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(headerOffset);
    }
    await controller.selectHashtag(hashtag);
    if (!mounted || version != _categorySelectionVersion) {
      return;
    }
    await WidgetsBinding.instance.endOfFrame;
    if (mounted && version == _categorySelectionVersion && _scrollController.hasClients) {
      _scrollController.jumpTo(headerOffset.clamp(0.0, _scrollController.position.maxScrollExtent));
    }
  }

  @override
  void dispose() {
    _refreshController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _buildGridView(
        title: _buildTitleRow(),
        search: _buildSearchBar(),
        chips: _buildCategoryChips(),
      );

  Widget _headerAction({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: IconButton(
        onPressed: onPressed,
        tooltip: tooltip,
        style: IconButton.styleFrom(
          backgroundColor: ColorConstants.surfaceColor,
          fixedSize: const Size(40, 40),
        ),
        icon: HugeIcon(icon: icon, size: 20, color: ColorConstants.kPrimaryColor),
      ),
    );
  }

  /// Gözleg başlığı: ad, yenile ve iletişim düğmeleri. Burada çizilir
  /// ki kaydırınca solup kaybolabilsin.
  Widget _buildTitleRow() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.only(left: 16, right: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'discovery'.tr,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 24,
                letterSpacing: -0.4,
                color: ColorConstants.kPrimaryColor,
              ),
            ),
          ),
          _headerAction(
            icon: HugeIcons.strokeRoundedRefresh,
            tooltip: 'refresh'.tr,
            onPressed: () => controller.fetchProducts(isRefresh: true),
          ),
          _headerAction(
            icon: HugeIcons.strokeRoundedCall02,
            tooltip: 'call'.tr,
            onPressed: () => _homeController.showPhoneSheet?.call(),
          ),
          const SizedBox(width: 8),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    OutlineInputBorder border(Color color) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: color, width: 1.2),
        );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
      child: SizedBox(
        height: 48,
        child: TextField(
          controller: controller.textEditingController,
          textInputAction: TextInputAction.search,
          cursorColor: ColorConstants.kSecondaryColor,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: ColorConstants.kPrimaryColor,
          ),
          decoration: InputDecoration(
            hintText: '${'discovery'.tr}...',
            hintStyle: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: ColorConstants.mutedTextColor,
            ),
            prefixIcon: const Icon(
              IconlyLight.search,
              size: 20,
              color: ColorConstants.mutedTextColor,
            ),
            suffixIcon: Obx(() {
              if (controller.isSearching.value) {
                return const Padding(
                  padding: EdgeInsets.all(15),
                  child: SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: ColorConstants.kSecondaryColor,
                    ),
                  ),
                );
              }
              if (controller.query.value.isEmpty) {
                return const SizedBox.shrink();
              }
              return IconButton(
                icon: const Icon(
                  Icons.close_rounded,
                  size: 20,
                  color: ColorConstants.mutedTextColor,
                ),
                onPressed: controller.clearSearch,
              );
            }),
            filled: true,
            fillColor: ColorConstants.surfaceColor,
            border: border(Colors.transparent),
            enabledBorder: border(Colors.transparent),
            focusedBorder: border(ColorConstants.kSecondaryColor),
            contentPadding: EdgeInsets.zero,
          ),
          onSubmitted: (value) {
            if (value.trim().isNotEmpty) {
              // Analytics: arama terimi gönderildi
              FirebaseAnalyticsService.instance().logSearch(searchTerm: value.trim());
            }
            controller.searchProducts(value);
          },
        ),
      ),
    );
  }

  /// Kategorilere tek dokunuşla geçiş için yatay çipler.
  Widget _buildCategoryChips() {
    return Obx(() {
      // Seçimi burada oku: Obx yalnız kendi build'i sırasında okunanları izler.
      final selectedId = controller.selectedHashtag.value?.id;
      return FutureBuilder<List<HashtagModel>>(
        future: _homeController.hashtagsFuture.value,
        builder: (context, snapshot) {
          final hashtags = (snapshot.data ?? const <HashtagModel>[]).where((h) => h.count > 0).toList();
          if (hashtags.isEmpty) {
            return const SizedBox.shrink();
          }
          return SizedBox(
            height: 46,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              itemCount: hashtags.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final hashtag = hashtags[index];
                final selected = hashtag.id == selectedId;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOut,
                  clipBehavior: Clip.antiAlias,
                  decoration: ShapeDecoration(
                    color: selected ? ColorConstants.kSecondaryColor : Colors.white,
                    shape: StadiumBorder(
                      side: BorderSide(
                        color: selected ? ColorConstants.kSecondaryColor : ColorConstants.lineColor,
                      ),
                    ),
                  ),
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      onTap: () => _selectHashtag(hashtag),
                      child: Padding(
                        padding: EdgeInsets.only(left: 14, right: selected ? 6 : 14),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 200),
                              style: TextStyle(
                                fontFamily: Fonts.gilroy,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: selected ? Colors.white : ColorConstants.kPrimaryColor,
                              ),
                              child: Text(hashtag.localizedName),
                            ),
                            // Seçiliyken çarpı belirir; dokununca seçim kalkar.
                            AnimatedSize(
                              duration: const Duration(milliseconds: 200),
                              curve: Curves.easeOut,
                              alignment: Alignment.centerLeft,
                              child: selected
                                  ? GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () => _selectHashtag(null),
                                      child: const Padding(
                                        padding: EdgeInsets.only(left: 4, right: 2),
                                        child: Icon(
                                          Icons.close_rounded,
                                          size: 18,
                                          color: Colors.white,
                                        ),
                                      ),
                                    )
                                  : const SizedBox(height: 0),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      );
    });
  }

  Widget _buildGridView({required Widget title, required Widget search, required Widget chips}) {
    final bottomInset = MediaQuery.paddingOf(context).bottom + 16;

    return LayoutBuilder(
      builder: (context, constraints) => Obx(() {
        final products = controller.products.toList();
        final columns = AdaptiveLayout.gridColumns(constraints.maxWidth);
        final loading = products.isEmpty && controller.hasMore;
        final Widget content;
        if (products.isEmpty && !loading) {
          content = SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(32, 72, 32, 32),
              child: Column(
                children: [
                  const Icon(IconlyLight.search, size: 44, color: ColorConstants.lineColor),
                  const SizedBox(height: 16),
                  Text(
                    'no_data_available'.tr,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: ColorConstants.kPrimaryColor),
                  ),
                ],
              ),
            ),
          );
        } else {
          content = SliverPadding(
            padding: EdgeInsets.fromLTRB(16, 2, 16, bottomInset),
            sliver: SliverMasonryGrid.count(
              crossAxisCount: columns,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childCount: loading ? columns * 4 : products.length,
              itemBuilder: (context, index) => AspectRatio(
                aspectRatio: _tileAspectRatios[index % _tileAspectRatios.length],
                child: loading
                    ? ClipRRect(borderRadius: BorderRadius.circular(16), child: const ImagePlaceholder())
                    : DiscoveryCard(productModel: products[index], homePageStyle: false),
              ),
            ),
          );
        }

        return SmartRefresher(
          controller: _refreshController,
          enablePullUp: products.isNotEmpty && controller.hasMore,
          physics: const BouncingScrollPhysics(),
          header: MaterialClassicHeader(offset: _headerHeight),
          onRefresh: () async {
            final text = controller.textEditingController.text.trim();
            if (text.isEmpty) {
              await controller.fetchProducts(isRefresh: true);
            } else {
              await controller.searchProducts(text);
            }
            _refreshController.refreshCompleted();
          },
          onLoading: () async {
            await controller.fetchProducts();
            _refreshController.loadComplete();
          },
          child: CustomScrollView(
            controller: _scrollController,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverPersistentHeader(
                pinned: true,
                delegate: _DiscoveryHeaderDelegate(title: title, search: search, chips: chips),
              ),
              content,
            ],
          ),
        );
      }),
    );
  }
}

/// Başlığın kapladığı alanı listeyle birlikte hesaplar; filtre sonrası boşluk bırakmaz.
class _DiscoveryHeaderDelegate extends SliverPersistentHeaderDelegate {
  _DiscoveryHeaderDelegate({required this.title, required this.search, required this.chips});

  final Widget title;
  final Widget search;
  final Widget chips;

  @override
  double get minExtent => _DiscoveryViewState._chipsHeight;

  @override
  double get maxExtent => _DiscoveryViewState._headerHeight;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    final collapsed = shrinkOffset.clamp(0.0, _DiscoveryViewState._collapsibleHeight);
    final opacity = 1 - collapsed / _DiscoveryViewState._collapsibleHeight;
    final shift = Offset(0, -collapsed);
    return ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: _DiscoveryViewState._collapsibleHeight,
            child: Transform.translate(
              offset: shift,
              child: IgnorePointer(
                ignoring: opacity < 0.5,
                child: ExcludeSemantics(
                  excluding: opacity < 0.5,
                  child: Opacity(
                    opacity: opacity,
                    child: ColoredBox(
                      color: Colors.white,
                      child: Column(
                        children: [
                          SizedBox(height: _DiscoveryViewState._titleHeight, child: title),
                          SizedBox(height: _DiscoveryViewState._searchHeight, child: search),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: _DiscoveryViewState._collapsibleHeight,
            left: 0,
            right: 0,
            height: _DiscoveryViewState._chipsHeight,
            child: Transform.translate(
              offset: shift,
              child: ColoredBox(color: Colors.white, child: chips),
            ),
          ),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(_DiscoveryHeaderDelegate oldDelegate) =>
      title != oldDelegate.title || search != oldDelegate.search || chips != oldDelegate.chips;
}
