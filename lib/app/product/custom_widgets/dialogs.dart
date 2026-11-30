// lib/app/core/utils/dialogs.dart
import 'package:atelyam/app/modules/settings_view/controllers/product_controller.dart';
import 'package:atelyam/app/modules/settings_view/controllers/settings_controller.dart';
import 'package:atelyam/app/product/custom_widgets/agree_button.dart';
import 'package:atelyam/app/product/theme/color_constants.dart';
import 'package:atelyam/app/product/theme/theme.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

class Dialogs {
  void deleteBusinessAccount(int businessId) {
    final ProductController productController = Get.find();

    Get.dialog(
      Center(
        child: Container(
          padding: const EdgeInsets.all(20.0),
          margin: const EdgeInsets.all(20.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadii.borderRadius25,
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.3),
                spreadRadius: 2,
                blurRadius: 5,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadii.borderRadius25,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  'delete_account'.tr,
                  style: TextStyle(fontSize: AppFontSizes.getFontSize(5), color: ColorConstants.kPrimaryColor, fontWeight: FontWeight.bold),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 5),
                  child: Text(
                    'are_you_sure'.tr,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: AppFontSizes.getFontSize(4), color: ColorConstants.darkMainColor, fontWeight: FontWeight.w400),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    TextButton(
                      onPressed: () => Get.back(),
                      child: Text(
                        'cancel'.tr,
                        style: TextStyle(fontSize: AppFontSizes.getFontSize(4), color: ColorConstants.kPrimaryColor, fontWeight: FontWeight.bold),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        productController.deleteBusiness(businessId);
                      },
                      child: Text(
                        'delete'.tr,
                        style: TextStyle(fontSize: AppFontSizes.getFontSize(4), color: ColorConstants.darkMainColor.withOpacity(.6), fontWeight: FontWeight.w400),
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
  }

  void deleteProductDialog({required int productID}) {
    final ProductController productController = Get.find();

    Get.dialog(
      Center(
        child: Container(
          padding: const EdgeInsets.all(20.0),
          margin: const EdgeInsets.all(20.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadii.borderRadius25,
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.3),
                spreadRadius: 2,
                blurRadius: 5,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadii.borderRadius25,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  'delete_product'.tr,
                  style: TextStyle(fontSize: AppFontSizes.getFontSize(5), color: ColorConstants.kPrimaryColor, fontWeight: FontWeight.bold),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 5),
                  child: Text(
                    'are_you_sure_product'.tr,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: AppFontSizes.getFontSize(4), color: ColorConstants.darkMainColor, fontWeight: FontWeight.w400),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    TextButton(
                      onPressed: () => Get.back(),
                      child: Text(
                        'cancel'.tr,
                        style: TextStyle(fontSize: AppFontSizes.getFontSize(4), color: ColorConstants.kPrimaryColor, fontWeight: FontWeight.bold),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        productController.deleteProduct(productID);
                      },
                      child: Text(
                        'delete'.tr,
                        style: TextStyle(fontSize: AppFontSizes.getFontSize(4), color: ColorConstants.darkMainColor.withOpacity(.6), fontWeight: FontWeight.w400),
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
  }

  void showNoConnectionDialog(Function onRetry) {
    Get.dialog(
      Dialog(
        shape: const RoundedRectangleBorder(borderRadius: BorderRadii.borderRadius20),
        elevation: 0.0,
        backgroundColor: Colors.transparent,
        child: Stack(
          alignment: Alignment.topCenter,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.only(top: 50),
              child: Container(
                padding: const EdgeInsets.only(top: 100, left: 15, right: 15),
                decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadii.borderRadius20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      'noConnection1'.tr,
                      style: const TextStyle(fontSize: 24.0, color: ColorConstants.kPrimaryColor, fontWeight: FontWeight.bold, fontFamily: Fonts.gilroy),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 5),
                      child: Text(
                        'noConnection2'.tr,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.black, fontFamily: Fonts.gilroy, fontSize: 16.0),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        Get.back();
                        Future.delayed(const Duration(milliseconds: 1000), () => onRetry());
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ColorConstants.kPrimaryColor,
                        shape: const RoundedRectangleBorder(borderRadius: BorderRadii.borderRadius10),
                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                      ),
                      child: Text(
                        'noConnection3'.tr,
                        style: const TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold, fontFamily: Fonts.gilroy),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 0,
              child: CircleAvatar(
                backgroundColor: Colors.white,
                maxRadius: 70,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(70),
                  child: Image.asset(Assets.noConnection, fit: BoxFit.fill),
                ),
              ),
            ),
          ],
        ),
      ),
      barrierDismissible: false,
    );
  }

  void showAvatarDialog() {
    final NewSettingsPageController settingsController = Get.find<NewSettingsPageController>();

    Widget _buildAvatarItem({required int index, required int pageViewIndex}) {
      return CircleAvatar(
        backgroundColor: Colors.white,
        radius: 62,
        child: CircleAvatar(
          radius: 60,
          child: Image.asset(
            settingsController.avatars[index],
            width: 90,
            height: 90,
          ),
        ),
      );
    }

    Get.dialog(
      Dialog(
        backgroundColor: ColorConstants.whiteMainColor,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadii.borderRadius20),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'choose_avatar'.tr,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: ColorConstants.darkMainColor, fontSize: AppFontSizes.fontSize20, fontWeight: FontWeight.bold),
              ),
              SizedBox(
                height: 200,
                width: Get.size.width,
                child: CarouselSlider.builder(
                  itemCount: 12,
                  itemBuilder: (BuildContext context, int index, int pageViewIndex) {
                    return _buildAvatarItem(index: index, pageViewIndex: pageViewIndex);
                  },
                  options: CarouselOptions(
                    initialPage: settingsController.selectedAvatarIndex.value,
                    viewportFraction: 0.50,
                    height: 200.0,
                    enlargeCenterPage: true,
                    onPageChanged: (index, reason) {
                      settingsController.selectedAvatarIndex.value = index;
                    },
                  ),
                ),
              ),
              AgreeButton(
                text: 'save_avatar'.tr,
                onTap: () {
                  settingsController.saveSelectedAvatar(settingsController.selectedAvatarIndex.value);
                  Get.back();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void showLanguageDialog() {
    final NewSettingsPageController settingsController = Get.find<NewSettingsPageController>();
    final String current = Get.locale?.languageCode ?? 'tm';

    Widget languageTile(Map<String, String> lang) {
      final bool selected = lang['code'] == current;
      return Material(
        color: selected ? ColorConstants.kThirdColor.withOpacity(.35) : ColorConstants.surfaceColor,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            HapticFeedback.selectionClick();
            final langCode = lang['code']!;
            settingsController.saveLanguage(langCode);
            Get.updateLocale(Locale(langCode));
            Get.back();
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: selected ? ColorConstants.kSecondaryColor : Colors.transparent,
                width: 1.6,
              ),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: 38,
                    height: 38,
                    child: SvgPicture.asset(lang['icon']!, fit: BoxFit.cover),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    lang['name']!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: ColorConstants.darkMainColor,
                      fontSize: 15,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    ),
                  ),
                ),
                if (selected) const Icon(Icons.check_circle_rounded, size: 20, color: ColorConstants.kSecondaryColor),
              ],
            ),
          ),
        ),
      );
    }

    Get.bottomSheet(
      SafeArea(
        child: Container(
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(32),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: ColorConstants.lineColor, borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: ColorConstants.kPrimaryColor,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.translate_rounded, color: ColorConstants.kThirdColor, size: 24),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      'choose_language'.tr,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: ColorConstants.kPrimaryColor,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: Get.back,
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: const BoxDecoration(color: ColorConstants.surfaceColor, shape: BoxShape.circle),
                      child: const Icon(Icons.close_rounded, size: 18, color: ColorConstants.kPrimaryColor),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 2.7,
                children: settingsController.appLanguages.map(languageTile).toList(),
              ),
            ],
          ),
        ),
      ),
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
    );
  }

  Widget deleteAccount({required Function() onYestapped}) {
    return Container(
      decoration: const BoxDecoration(color: Colors.white),
      padding: const EdgeInsets.only(bottom: 30),
      child: Wrap(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox.shrink(),
                Text(
                  'delete_account'.tr,
                  style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 20),
                ),
                GestureDetector(
                  onTap: () {
                    Get.back();
                  },
                  child: Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: const Icon(CupertinoIcons.xmark_circle, size: 22, color: ColorConstants.darkMainColor),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 20, right: 20, top: 10, bottom: 20),
            child: Text(
              'are_you_sure_user'.tr,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 18,
              ),
            ),
          ),
          GestureDetector(
            onTap: onYestapped,
            child: Container(
              width: Get.size.width,
              margin: const EdgeInsets.only(left: 20, right: 20, bottom: 10),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadii.borderRadius10),
              child: Text(
                'yes'.tr,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ),
          GestureDetector(
            onTap: () async {
              Get.back();
            },
            child: Container(
              width: Get.size.width,
              margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(color: ColorConstants.kPrimaryColor, borderRadius: BorderRadii.borderRadius10),
              child: Text(
                'no'.tr,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget showClearFavoritesDialog({required Function() onClearFav}) {
    return Container(
      decoration: const BoxDecoration(color: Colors.white),
      child: Wrap(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox.shrink(),
                Text(
                  'clear_all_favorites'.tr,
                  style: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Get.back(); // Dialog'u kapat
                  },
                  child: Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: const Icon(
                      CupertinoIcons.xmark_circle,
                      size: 22,
                      color: ColorConstants.darkMainColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 20, right: 20, top: 10, bottom: 20),
            child: Text(
              'clear_all_favorites_desc'.tr,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 18,
              ),
            ),
          ),
          GestureDetector(
            onTap: onClearFav,
            child: Container(
              width: Get.size.width,
              margin: const EdgeInsets.only(left: 20, right: 20, bottom: 10),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadii.borderRadius10,
              ),
              child: Text(
                'yes'.tr,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          GestureDetector(
            onTap: () {
              Get.back(); // Dialog'u kapat
            },
            child: Container(
              width: Get.size.width,
              margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                color: ColorConstants.kPrimaryColor,
                borderRadius: BorderRadii.borderRadius10,
              ),
              child: Text(
                'no'.tr,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
