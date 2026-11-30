import 'package:atelyam/app/product/theme/color_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Ana sayfa bölüm başlığı: solda başlık, [icon] true ise sağda "Tümü" bağlantısı.
class ListviewTopNameAndIcon extends StatelessWidget {
  final String text;
  final bool icon;
  final Function() onTap;

  const ListviewTopNameAndIcon({
    required this.text,
    required this.icon,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 12, 12),
        child: Row(
          children: [
            Expanded(
              child: Text(
                text.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: ColorConstants.kPrimaryColor,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                ),
              ),
            ),
            if (icon) ...[
              const SizedBox(width: 12),
              Text(
                'all'.tr,
                style: const TextStyle(color: ColorConstants.kSecondaryColor, fontSize: 14, fontWeight: FontWeight.w600),
              ),
              const Icon(Icons.chevron_right_rounded, color: ColorConstants.kSecondaryColor, size: 20),
            ],
          ],
        ),
      ),
    );
  }
}
