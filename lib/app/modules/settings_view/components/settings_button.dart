import 'package:atelyam/app/product/theme/color_constants.dart';
import 'package:atelyam/app/product/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

/// Profil/ayarlar listesindeki satır: yuvarlatılmış ikon kutusu + başlık + ok.
class SettingsButton extends StatelessWidget {
  final String name;
  final Function() onTap;
  final Widget icon;
  final bool? lang;

  /// Çıkış gibi riskli satırlar için kırmızı vurgu.
  final bool destructive;

  const SettingsButton({
    required this.name,
    required this.onTap,
    required this.icon,
    super.key,
    this.lang,
    this.destructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color accent = destructive ? ColorConstants.redColor : ColorConstants.kSecondaryColor;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Material(
        color: destructive ? const Color(0xFFFFF4F4) : ColorConstants.whiteMainColor,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: destructive ? const Color(0xFFFFD9DB) : ColorConstants.lineColor),
            ),
            child: Row(
              children: [
                _leading(accent),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    name.tr,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    style: TextStyle(
                      color: destructive ? ColorConstants.redColor : ColorConstants.darkMainColor,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (!destructive)
                  Container(
                    width: 30,
                    height: 30,
                    decoration: const BoxDecoration(color: ColorConstants.surfaceColor, shape: BoxShape.circle),
                    child: const Icon(Icons.chevron_right_rounded, size: 20, color: ColorConstants.kPrimaryColor),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _leading(Color accent) {
    if (lang == true) {
      return _languageIcon();
    }
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: destructive ? const Color(0xFFFFE3E4) : ColorConstants.kThirdColor.withValues(alpha: .35),
        borderRadius: BorderRadius.circular(15),
      ),
      child: IconTheme(
        data: IconThemeData(color: accent, size: 22),
        child: Center(child: icon),
      ),
    );
  }

  Widget _languageIcon() {
    String iconPath;
    switch (Get.locale!.languageCode) {
      case 'tm':
        iconPath = Assets.turkmenLangIcon;
        break;
      case 'ru':
        iconPath = Assets.russianLangIcon;
        break;
      case 'en':
        iconPath = Assets.englishLangIcon;
        break;
      case 'tr':
        iconPath = Assets.turkLangIcon;
        break;
      case 'ch':
        iconPath = Assets.chinaLangIcon;
        break;
      case 'uz':
        iconPath = Assets.uzbekLangIcon;
        break;
      default:
        iconPath = Assets.englishLangIcon;
    }
    return Container(
      width: 46,
      height: 46,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: ColorConstants.kThirdColor.withValues(alpha: .35),
        borderRadius: BorderRadius.circular(15),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(13),
        child: SvgPicture.asset(iconPath, fit: BoxFit.cover),
      ),
    );
  }
}
