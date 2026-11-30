import 'package:atelyam/app/data/service/banner_service.dart';
import 'package:atelyam/app/modules/settings_view/controllers/settings_controller.dart';
import 'package:atelyam/app/modules/category_view/views/category_view.dart';
import 'package:atelyam/app/modules/discovery_view/controllers/discovery_controller.dart';
import 'package:atelyam/app/modules/discovery_view/views/discovery_view.dart';
import 'package:atelyam/app/modules/home_view/views/home_view.dart';
import 'package:atelyam/app/modules/settings_view/views/settings_view.dart';
import 'package:atelyam/app/product/custom_widgets/atelyam_dock.dart';
import 'package:atelyam/app/product/custom_widgets/index.dart';
import 'package:atelyam/app/product/custom_widgets/offline_indicator.dart';
import 'package:atelyam/app/product/initialize/firebase_analytics_service.dart';
import 'package:atelyam/app/utils/adaptive_layout.dart';
import 'package:atelyam/app/product/custom_widgets/app_update_alert.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:upgrader/upgrader.dart';

class BottomNavBar extends StatefulWidget {
  BottomNavBar({super.key});

  @override
  State<BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  final Upgrader _upgrader = Upgrader();
  final HomeController homeController = Get.put<HomeController>(HomeController(), permanent: true);
  late final PageController _pageController = PageController(initialPage: homeController.selectedIndex.value);
  late final Worker _selectedTabWorker;
  List phoneNumbers = [];
  dynamic getPhoneNumber() async {
    phoneNumbers = await BannerService().fetchPhoneNumbers();
    setState(() {});
  }

  late final List<Widget> pages = [
    HomeView(),
    DiscoveryView(),
    const CategoryView(),
    SettingsView(),
  ];

  final List<String> pageTitles = ['home', 'discovery', 'categories', 'profil'];

  @override
  void initState() {
    super.initState();
    if (!Get.isRegistered<NewSettingsPageController>()) {
      Get.put(NewSettingsPageController(), permanent: true);
    }
    _selectedTabWorker = ever<int>(homeController.selectedIndex, _showSelectedPage);
    homeController.showPhoneSheet = () {
      if (phoneNumbers.isNotEmpty) {
        _showPhoneBottomSheet(context);
      }
    };
    getPhoneNumber();
    _showLanguageDialogIfFirstLaunch();
  }

  void _showSelectedPage(int index) {
    if (_pageController.hasClients) {
      _pageController.jumpToPage(index);
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _pageController.hasClients) {
        _pageController.jumpToPage(homeController.selectedIndex.value);
      }
    });
  }

  @override
  void dispose() {
    _upgrader.dispose();
    _selectedTabWorker.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _showLanguageDialogIfFirstLaunch() {
    final storage = GetStorage();
    if (storage.read('hasShownLanguageDialog') != true) {
      storage.write('hasShownLanguageDialog', true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!Get.isRegistered<NewSettingsPageController>()) {
          Get.put(NewSettingsPageController());
        }
        Dialogs().showLanguageDialog();
      });
    }
  }

  Future<void> makePhoneCall(String phoneNumber) async {
    print(phoneNumber);
    final Uri launchUri = Uri.parse('tel:$phoneNumber');

    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    } else {
      showSnackBar('error', 'phone_call_error'.tr, ColorConstants.redColor);
    }
  }

  void _showPhoneBottomSheet(BuildContext context) {
    Get.bottomSheet(
      Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: EdgeInsets.only(
          top: 16,
          left: 16,
          right: 16,
          bottom: MediaQuery.of(context).padding.bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Başlık
            Row(
              children: [
                HugeIcon(
                  icon: HugeIcons.strokeRoundedCall02,
                  size: 20,
                  color: ColorConstants.kPrimaryColor,
                ),
                const SizedBox(width: 8),
                Text(
                  'Telefon Numaraları',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: ColorConstants.kPrimaryColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(height: 1),
            // Numara listesi
            ...phoneNumbers.map((phone) {
              final String phoneStr = phone.toString();
              String flag;
              String label;
              if (phoneStr.startsWith('+998')) {
                flag = '🇺🇿';
                label = 'Özbekistan';
              } else if (phoneStr.startsWith('+993')) {
                flag = '🇹🇲';
                label = 'Türkmenistan';
              } else {
                flag = '📞';
                label = '';
              }

              return Column(
                children: [
                  InkWell(
                    onTap: () {
                      Get.back();
                      makePhoneCall(phoneStr);
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 8,
                      ),
                      child: Row(
                        children: [
                          Text(flag, style: const TextStyle(fontSize: 28)),
                          const SizedBox(width: 14),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (label.isNotEmpty)
                                Text(
                                  label,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                              Text(
                                phoneStr,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: ColorConstants.kPrimaryColor,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Icon(
                            Icons.call_rounded,
                            color: ColorConstants.kSecondaryColor,
                            size: 22,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                ],
              );
            }),
          ],
        ),
      ),
      isScrollControlled: true,
      ignoreSafeArea: false,
    );
  }

  void _onTabSelected(int index) {
    if (homeController.selectedIndex.value == index) {
      return;
    }
    FocusScope.of(context).unfocus();
    homeController.selectedIndex.value = index;
    // Analytics: hangi sekmeye geçildi
    FirebaseAnalyticsService.instance().logTabSwitch(
      tabIndex: index,
      tabName: pageTitles[index],
    );
    FirebaseAnalyticsService.instance().logScreenView(
      screenName: pageTitles[index],
    );
  }

  Widget _appBarAction({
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

  AppBar _buildAppBar() {
    return AppBar(
      centerTitle: false,
      titleSpacing: 16,
      automaticallyImplyLeading: false,
      title: Text(
        homeController.selectedIndex.value == 0 ? Assets.appName : pageTitles[homeController.selectedIndex.value].tr,
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 24,
          letterSpacing: -0.4,
          color: ColorConstants.kPrimaryColor,
        ),
      ),
      backgroundColor: ColorConstants.whiteMainColor,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0.0,
      actions: [
        if (homeController.selectedIndex.value == 1)
          _appBarAction(
            icon: HugeIcons.strokeRoundedRefresh,
            tooltip: 'refresh'.tr,
            onPressed: () {
              if (Get.isRegistered<DiscoveryController>()) {
                Get.find<DiscoveryController>().fetchProducts(isRefresh: true);
              }
            },
          ),
        _appBarAction(
          icon: HugeIcons.strokeRoundedCall02,
          tooltip: 'call'.tr,
          onPressed: () {
            if (phoneNumbers.isNotEmpty) {
              _showPhoneBottomSheet(context);
            }
          },
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  /// Üstteki başlık çubuğu. Gözleg kendi başlığını çizer (kaydırınca yumuşakça
  /// solup kaybolması için), bu yüzden orada yalnız durum çubuğu boşluğu kalır.
  Widget _topBar() {
    final index = homeController.selectedIndex.value;
    if (index == 3) {
      return const SizedBox.shrink();
    }
    if (index == 1) {
      return SizedBox(height: MediaQuery.paddingOf(context).top);
    }
    return _buildAppBar();
  }

  Widget _tabletRail({required bool extended, required int selected}) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: ColorConstants.whiteMainColor,
        border: Border(right: BorderSide(color: ColorConstants.lineColor)),
      ),
      child: SafeArea(
        top: true,
        bottom: true,
        child: NavigationRail(
          backgroundColor: ColorConstants.whiteMainColor,
          extended: extended,
          minWidth: 82,
          minExtendedWidth: 204,
          labelType: extended ? NavigationRailLabelType.none : NavigationRailLabelType.all,
          groupAlignment: -0.55,
          selectedIndex: selected,
          onDestinationSelected: _onTabSelected,
          useIndicator: true,
          indicatorColor: const Color(0xFFDCECCF),
          selectedIconTheme: const IconThemeData(
            color: ColorConstants.kPrimaryColor,
            size: 25,
          ),
          unselectedIconTheme: const IconThemeData(
            color: ColorConstants.mutedTextColor,
            size: 24,
          ),
          selectedLabelTextStyle: const TextStyle(
            color: ColorConstants.kPrimaryColor,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
          unselectedLabelTextStyle: const TextStyle(
            color: ColorConstants.mutedTextColor,
            fontSize: 12,
          ),
          leading: Padding(
            padding: const EdgeInsets.fromLTRB(12, 20, 12, 28),
            child: extended
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(Assets.logoBlack, width: 44, height: 44),
                      const SizedBox(width: 10),
                      Text(
                        Assets.appName,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          color: ColorConstants.kPrimaryColor,
                        ),
                      ),
                    ],
                  )
                : Image.asset(Assets.logoBlack, width: 44, height: 44),
          ),
          destinations: [
            NavigationRailDestination(
              icon: const Icon(IconlyLight.home),
              selectedIcon: const Icon(IconlyBold.home),
              label: Text(pageTitles[0].tr),
            ),
            NavigationRailDestination(
              icon: const Icon(IconlyLight.discovery),
              selectedIcon: const Icon(IconlyBold.discovery),
              label: Text(pageTitles[1].tr),
            ),
            NavigationRailDestination(
              icon: const Icon(IconlyLight.category),
              selectedIcon: const Icon(IconlyBold.category),
              label: Text(pageTitles[2].tr),
            ),
            NavigationRailDestination(
              icon: const Icon(IconlyLight.profile),
              selectedIcon: const Icon(IconlyBold.profile),
              label: Text(pageTitles[3].tr),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppUpdateAlert(
      upgrader: _upgrader,
      child: Obx(() {
        final selectedIndex = homeController.selectedIndex.value;
        return LayoutBuilder(
          builder: (context, constraints) {
            final isTablet = AdaptiveLayout.isTablet(constraints.maxWidth);
            final pageContent = Column(
              children: [
                _topBar(),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: pages.length,
                    itemBuilder: (context, index) => _PersistentTab(
                      key: ValueKey(index),
                      index: index,
                      selectedIndex: homeController.selectedIndex,
                      child: pages[index],
                    ),
                  ),
                ),
                if (isTablet) OfflineIndicator(),
              ],
            );
            return Scaffold(
              resizeToAvoidBottomInset: false,
              // The phone keeps its floating dock; tablets use a persistent rail.
              extendBody: !isTablet,
              body: isTablet
                  ? Row(
                      children: [
                        _tabletRail(
                          extended: constraints.maxWidth >= 1050,
                          selected: selectedIndex,
                        ),
                        Expanded(
                          child: AdaptiveLayout.centeredContent(child: pageContent),
                        ),
                      ],
                    )
                  : pageContent,
              bottomNavigationBar: isTablet
                  ? null
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        OfflineIndicator(),
                        AtelyamDock(
                          selectedIndex: selectedIndex,
                          labels: [for (final title in pageTitles) title.tr],
                          onTabSelected: _onTabSelected,
                        ),
                      ],
                    ),
            );
          },
        );
      }),
    );
  }
}

class _PersistentTab extends StatefulWidget {
  const _PersistentTab({
    required this.index,
    required this.selectedIndex,
    required this.child,
    super.key,
  });

  final int index;
  final RxInt selectedIndex;
  final Widget child;

  @override
  State<_PersistentTab> createState() => _PersistentTabState();
}

class _PersistentTabState extends State<_PersistentTab> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Obx(
      () => TickerMode(
        enabled: widget.selectedIndex.value == widget.index,
        child: RepaintBoundary(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: widget.index != 3,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
