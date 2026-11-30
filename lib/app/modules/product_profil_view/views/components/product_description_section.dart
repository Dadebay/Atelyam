import 'package:atelyam/app/product/custom_widgets/index.dart';

/// Ürün açıklaması: başlık + 4 satırdan uzunsa "daha fazla" ile açılır.
class ProductDescriptionSection extends StatefulWidget {
  const ProductDescriptionSection({required this.productModel, super.key});

  final ProductModel productModel;

  @override
  State<ProductDescriptionSection> createState() => _ProductDescriptionSectionState();
}

class _ProductDescriptionSectionState extends State<ProductDescriptionSection> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final text = widget.productModel.localizedDescription.trim();
    if (text.isEmpty) {
      return const SizedBox.shrink();
    }
    final bool long = text.length > 160;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'info_product'.tr,
          style: const TextStyle(
            color: ColorConstants.kPrimaryColor,
            fontSize: 16,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(height: 8),
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          alignment: Alignment.topCenter,
          child: Text(
            text,
            maxLines: _expanded || !long ? null : 4,
            overflow: _expanded || !long ? TextOverflow.visible : TextOverflow.ellipsis,
            style: TextStyle(
              color: ColorConstants.darkMainColor.withOpacity(.72),
              fontSize: 14,
              height: 1.45,
            ),
          ),
        ),
        if (long)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                _expanded ? 'show_less'.tr : 'show_more'.tr,
                style: const TextStyle(
                  color: ColorConstants.kSecondaryColor,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
