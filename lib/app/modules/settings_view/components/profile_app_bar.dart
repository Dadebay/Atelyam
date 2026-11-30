import 'package:atelyam/app/product/theme/color_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:iconly/iconly.dart';

/// Profil bölümündeki tüm sayfalar için ortak, sade açık renkli app bar.
class ProfileAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ProfileAppBar({
    required this.title,
    this.showBack = true,
    this.actions = const [],
    this.centerTitle = true,
    super.key,
  });

  final String title;
  final bool showBack;
  final bool centerTitle;
  final List<Widget> actions;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: ColorConstants.whiteMainColor,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      toolbarHeight: 64,
      centerTitle: centerTitle,
      automaticallyImplyLeading: false,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      titleSpacing: showBack ? 4 : 20,
      leadingWidth: showBack ? 64 : 0,
      leading: showBack
          ? Padding(
              padding: const EdgeInsets.only(left: 16, top: 10, bottom: 10),
              child: Material(
                color: ColorConstants.surfaceColor,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => Get.back(),
                  child: const Icon(IconlyLight.arrow_left_2, size: 20, color: ColorConstants.kPrimaryColor),
                ),
              ),
            )
          : null,
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: ColorConstants.kPrimaryColor,
          fontSize: 21,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
      ),
      actions: [...actions, const SizedBox(width: 8)],
    );
  }
}

/// [ProfileAppBar] sağındaki yuvarlatılmış kare ikon düğmesi.
class ProfileAppBarAction extends StatelessWidget {
  const ProfileAppBarAction({required this.icon, required this.onTap, this.highlighted = false, super.key});

  final IconData icon;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
      child: Material(
        color: highlighted ? ColorConstants.kPrimaryColor : ColorConstants.surfaceColor,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: SizedBox(
            width: 44,
            child: Icon(icon, size: 20, color: highlighted ? Colors.white : ColorConstants.kPrimaryColor),
          ),
        ),
      ),
    );
  }
}
