import 'package:atelyam/app/data/service/auth_service.dart';
import 'package:atelyam/app/data/service/notification_service.dart';
import 'package:atelyam/app/product/initialize/app_activity_tracker.dart';
import 'package:atelyam/app/modules/home_view/views/bottom_nav_bar_view.dart';
import 'package:atelyam/app/modules/settings_view/components/form_kit.dart';
import 'package:atelyam/app/modules/settings_view/components/profile_app_bar.dart';
import 'package:atelyam/app/modules/settings_view/components/settings_button.dart';
import 'package:atelyam/app/modules/settings_view/views/all_added_products_view.dart';
import 'package:atelyam/app/modules/settings_view/views/all_business_accounts_view.dart';
import 'package:atelyam/app/modules/settings_view/views/business_profile_settings_view.dart';
import 'package:atelyam/app/product/custom_widgets/index.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:atelyam/app/utils/adaptive_layout.dart';
import '../controllers/settings_controller.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  final NewSettingsPageController settingsController = Get.find<NewSettingsPageController>();

  late Future<List<GetMyStatusModel>?> _bizFuture;
  late Future<String?> _tokenFuture;

  @override
  void initState() {
    super.initState();
    _bizFuture = BusinessUserService().getMyStatus();
    _tokenFuture = Auth().getToken();

    // After a fresh login the new BottomNavBar is built and then justLoggedIn
    // is set to true via postFrameCallback – refresh business status at that point.
    ever(Get.find<AuthController>().justLoggedIn, (bool value) {
      if (value && mounted) {
        _refreshBiz();
        Get.find<AuthController>().justLoggedIn.value = false;
      }
    });
  }

  // ─── Refresh ──────────────────────────────────────────────────────────────
  void _refreshBiz() {
    setState(() {
      _bizFuture = BusinessUserService().getMyStatus();
    });
  }

  // ─── App Bars ─────────────────────────────────────────────────────────────
  PreferredSizeWidget _businessAppBar(GetMyStatusModel bu) {
    return ProfileAppBar(
      title: 'business_accounts_profil'.tr,
      showBack: false,
      centerTitle: false,
      actions: [
        ProfileAppBarAction(
          icon: HugeIcons.strokeRoundedAddCircle,
          highlighted: true,
          onTap: () => Get.to(() => AllProductView()),
        ),
        ProfileAppBarAction(
          icon: HugeIcons.strokeRoundedUserEdit01,
          onTap: () async {
            await Get.to(() => AllBusinessAccountsView());
            _refreshBiz();
          },
        ),
        ProfileAppBarAction(
          icon: IconlyLight.setting,
          onTap: () => Get.to(
            () => _SettingsListPage(
              settingsController: settingsController,
              showBackButton: true,
            ),
          ),
        ),
      ],
    );
  }

  // ─── Scaffolds ────────────────────────────────────────────────────────────
  Widget _loadingScaffold() {
    return Scaffold(
      backgroundColor: ColorConstants.whiteMainColor,
      body: EmptyStates().loadingData(),
    );
  }

  Widget _guestScaffold() {
    return Scaffold(
      backgroundColor: ColorConstants.whiteMainColor,
      appBar: ProfileAppBar(title: 'profil'.tr, showBack: false, centerTitle: false),
      body: _GuestSettingsPage(settingsController: settingsController),
    );
  }

  Widget _businessScaffold(GetMyStatusModel bu) {
    return Scaffold(
      backgroundColor: ColorConstants.whiteMainColor,
      appBar: _businessAppBar(bu),
      body: BusinessProfileSettingsView(businessUser: bu),
    );
  }

  // ─── Build ────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: _tokenFuture,
      builder: (context, tokenSnap) {
        if (tokenSnap.connectionState == ConnectionState.waiting) return _loadingScaffold();

        final bool isLoggedIn = tokenSnap.data != null && tokenSnap.data!.isNotEmpty;
        if (!isLoggedIn) return _guestScaffold();

        return FutureBuilder<List<GetMyStatusModel>?>(
          future: _bizFuture,
          builder: (context, bizSnap) {
            if (bizSnap.connectionState == ConnectionState.waiting) return _loadingScaffold();

            final GetMyStatusModel? bu = bizSnap.data?.isNotEmpty == true ? bizSnap.data!.first : null;
            if (bu != null) return _businessScaffold(bu);

            // Logged in, no business account → settings list
            return _SettingsListPage(
              settingsController: settingsController,
              showBackButton: false,
            );
          },
        );
      },
    );
  }
}

// ── Logged-in settings page (used by both non-business and business settings icon) ──
class _SettingsListPage extends StatelessWidget {
  final NewSettingsPageController settingsController;
  final bool showBackButton;
  const _SettingsListPage({
    required this.settingsController,
    this.showBackButton = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstants.whiteMainColor,
      appBar: showBackButton ? const ProfileAppBar(title: '') : null,
      body: SafeArea(
        bottom: false,
        child: AdaptiveLayout.centeredContent(
        maxWidth: 640,
        child: ListView.builder(
          itemCount: (showBackButton ? loggedInSettingsViewsBusinessaccountHave.length : loggedInSettingsViews.length) + 1,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          physics: const BouncingScrollPhysics(),
          itemBuilder: (context, index) {
            if (index == 0) {
              return _ProfileHero(logged: true, settingsController: settingsController);
            }
            final item = showBackButton ? loggedInSettingsViewsBusinessaccountHave[index - 1] : loggedInSettingsViews[index - 1];
            final bool isLogoutRow = item['name'] == 'logout';

            if (isLogoutRow) {
              return SettingsButton(
                name: 'logout'.tr,
                lang: false,
                destructive: true,
                onTap: () {
                  Get.dialog(
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        margin: const EdgeInsets.symmetric(horizontal: 24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadii.borderRadius20,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 20,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.white,
                          borderRadius: BorderRadii.borderRadius20,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  color: ColorConstants.kSecondaryColor.withOpacity(0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  IconlyLight.logout,
                                  color: ColorConstants.kSecondaryColor,
                                  size: 28,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'logout'.tr,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: ColorConstants.darkMainColor,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'logout_confirm'.tr,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                ),
                              ),
                              const SizedBox(height: 24),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () => Get.back(),
                                      style: OutlinedButton.styleFrom(
                                        side: BorderSide(
                                          color: Colors.grey.shade300,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadii.borderRadius10,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 12,
                                        ),
                                      ),
                                      child: Text(
                                        'no'.tr,
                                        style: const TextStyle(
                                          color: Colors.grey,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () async {
                                        Get.back();
                                        await Future.wait([
                                          AppActivityTracker.instance.stopForLogout(),
                                          NotificationService().removeDeviceToken(),
                                        ]);
                                        await Auth().logout();
                                        settingsController.loadFavoriteProducts();
                                        await Get.offAll(
                                          () => BottomNavBar(),
                                        );
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: ColorConstants.kSecondaryColor,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadii.borderRadius10,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 12,
                                        ),
                                      ),
                                      child: Text(
                                        'yes'.tr,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
                icon: const Icon(IconlyLight.logout),
              );
            }

            return SettingsButton(
              name: '${item['name']}'.tr,
              lang: item['name'] == 'lang',
              onTap: () {
                if (item['name'] == 'lang') {
                  settingsController.showLanguageDialog(context);
                } else {
                  Get.to(item['page']);
                }
              },
              icon: Icon(item['icon']),
            );
          },
        ),
      ),
      ),
    );
  }
}

/// Profil/ayarlar sayfalarının üstündeki koyu yeşil karşılama kartı.
/// Kayıtlı numaranın başına ülke kodu ekler (9 haneli = Özbekistan, diğerleri Türkmenistan).
String _withDialCode(String phone) {
  final digits = phone.trim();
  if (digits.isEmpty || digits.startsWith('+')) {
    return digits;
  }
  return digits.length == 9 ? '+998 $digits' : '+993 $digits';
}

class _ProfileHero extends StatelessWidget {
  const _ProfileHero({required this.logged, required this.settingsController});
  final bool logged;
  final NewSettingsPageController settingsController;

  void _openEditSheet() {
    final nameController = TextEditingController(text: settingsController.username.value);
    Get.bottomSheet(
      SafeArea(
        child: Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(Get.context!).viewInsets.bottom),
          child: Container(
            margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(32)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(color: ColorConstants.lineColor, borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'change_profile'.tr,
                  style: const TextStyle(color: ColorConstants.kPrimaryColor, fontSize: 20, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 18),
                AppTextField(
                  label: 'name'.tr,
                  controller: nameController,
                  icon: IconlyLight.profile,
                ),
                FieldLabel('phone_number'.tr),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
                  decoration: BoxDecoration(
                    color: ColorConstants.surfaceColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const Icon(IconlyLight.call, size: 20, color: ColorConstants.mutedTextColor),
                      const SizedBox(width: 10),
                      Text(
                        _withDialCode(settingsController.phoneNumber.value),
                        style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600, color: ColorConstants.mutedTextColor),
                      ),
                      const Spacer(),
                      const Icon(Icons.lock_outline_rounded, size: 18, color: ColorConstants.mutedTextColor),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ColorConstants.kSecondaryColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    ),
                    onPressed: () async {
                      final name = nameController.text.trim();
                      if (name.isEmpty) {
                        return;
                      }
                      await settingsController.saveUserData(name, settingsController.phoneNumber.value);
                      Get.back();
                      showSnackBar('success', 'change_profile_success'.tr, ColorConstants.greenColor);
                    },
                    child: Text('change_profile'.tr, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [ColorConstants.kSecondaryColor, ColorConstants.kPrimaryColor],
        ),
        boxShadow: const [BoxShadow(color: Color(0x33092104), blurRadius: 18, offset: Offset(0, 8))],
      ),
      child: Row(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: ColorConstants.kThirdColor,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Icon(
              logged ? IconlyBold.profile : IconlyLight.profile,
              size: 30,
              color: ColorConstants.kPrimaryColor,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Obx(() {
              final name = settingsController.username.value;
              final phone = settingsController.phoneNumber.value;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    logged && name.isNotEmpty ? name : 'profil'.tr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                  if (logged && phone.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      _withDialCode(phone),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Color(0xB3FFFFFF), fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                  ],
                ],
              );
            }),
          ),
          if (logged)
            Material(
              color: const Color(0x26FFFFFF),
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: _openEditSheet,
                child: const SizedBox(
                  width: 44,
                  height: 44,
                  child: Icon(IconlyLight.edit, size: 20, color: Colors.white),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Guest (not logged-in) Settings — original design ─────────────────────────
class _GuestSettingsPage extends StatelessWidget {
  final NewSettingsPageController settingsController;
  const _GuestSettingsPage({required this.settingsController});

  @override
  Widget build(BuildContext context) {
    return AdaptiveLayout.centeredContent(
      maxWidth: 640,
      child: ListView.builder(
        itemCount: settingsViews.length,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        physics: const BouncingScrollPhysics(),
        itemBuilder: (BuildContext context, int index) {
          final item = settingsViews[index];
          return SettingsButton(
            name: "${item['name']}".tr,
            lang: item['name'] == 'lang',
            onTap: () {
              if (item['name'] == 'lang') {
                settingsController.showLanguageDialog(context);
              } else {
                Get.to(item['page']);
              }
            },
            icon: Icon(item['icon']),
          );
        },
      ),
    );
  }
}
