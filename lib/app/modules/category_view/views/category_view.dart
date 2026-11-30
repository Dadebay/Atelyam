import '../../../product/custom_widgets/index.dart';
import 'package:atelyam/app/product/initialize/firebase_analytics_service.dart';
import 'package:atelyam/app/utils/adaptive_layout.dart';

class CategoryView extends StatefulWidget {
  const CategoryView({super.key});
  @override
  State<CategoryView> createState() => CategoryViewState();
}

class CategoryViewState extends State<CategoryView>
    with SingleTickerProviderStateMixin {
  late Future<List<CategoryModel>> _categoriesFuture;
  late final AnimationController _entranceController;
  bool _entranceScheduled = false;

  void refreshCategories() {
    setState(() {
      _categoriesFuture = CategoryService().fetchCategories();
    });
  }

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
    );
    _categoriesFuture = CategoryService().fetchCategories();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  void _open(CategoryModel category) {
    FirebaseAnalyticsService.instance().logViewCategory(
      categoryId: category.id.toString(),
      categoryName: category.name,
    );
    Get.to(
      () => CategoryProductView(categoryModel: category),
      curve: Curves.easeInOutCubic,
      duration: Duration(
        milliseconds: MediaQuery.disableAnimationsOf(context) ? 150 : 360,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<CategoryModel>>(
      future: _categoriesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return EmptyStates().loadingData();
        } else if (snapshot.hasError) {
          return EmptyStates().errorData(snapshot.error.toString());
        } else if (snapshot.hasData) {
          final categories = snapshot.data!;
          if (categories.isEmpty) {
            return EmptyStates().noCategoriesAvailable();
          }
          if (!_entranceScheduled) {
            _entranceScheduled = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                _entranceController.forward();
              }
            });
          }
          return LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final wide = AdaptiveLayout.isTablet(width);
              final reduceMotion = MediaQuery.disableAnimationsOf(context);
              return RefreshIndicator(
                onRefresh: () async {
                  refreshCategories();
                  await _categoriesFuture;
                },
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: EdgeInsets.fromLTRB(
                    16,
                    4,
                    16,
                    MediaQuery.paddingOf(context).bottom + 16,
                  ),
                  itemCount: categories.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    final card = SizedBox(
                      height: wide ? 240 : 200,
                      child: CategoryCard(
                        categoryModel: category,
                        onTap: () => _open(category),
                      ),
                    );
                    if (reduceMotion || index >= 4) {
                      return card;
                    }

                    final reveal = _entranceController.drive(
                      CurveTween(
                        curve: Interval(
                          index * 0.11,
                          0.56 + index * 0.11,
                          curve: Curves.easeOutCubic,
                        ),
                      ),
                    );
                    return FadeTransition(
                      opacity: reveal,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.04),
                          end: Offset.zero,
                        ).animate(reveal),
                        child: card,
                      ),
                    );
                  },
                ),
              );
            },
          );
        } else {
          return EmptyStates().noCategoriesAvailable();
        }
      },
    );
  }
}
