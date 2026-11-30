import 'package:atelyam/app/modules/settings_view/components/fav_button_product.dart';
import 'package:atelyam/app/product/custom_widgets/index.dart';
import 'package:hugeicons/hugeicons.dart';

/// Telefon numarasını ülke koduyla düzeltip arama uygulamasını açar.
Future<void> makeProductPhoneCall(String phoneNumber) async {
  String raw = phoneNumber.trim();
  if (raw.isEmpty) {
    return;
  }
  if (!raw.startsWith('+')) {
    final digitsOnly = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.length == 9 && digitsOnly.startsWith('9')) {
      raw = '+998$digitsOnly';
    } else if (digitsOnly.length == 8 && digitsOnly.startsWith('6')) {
      raw = '+993$digitsOnly';
    } else if (digitsOnly.startsWith('998') || digitsOnly.startsWith('993') || digitsOnly.startsWith('90') || digitsOnly.startsWith('994') || digitsOnly.startsWith('7')) {
      raw = '+$digitsOnly';
    } else {
      raw = '+993$digitsOnly';
    }
  }
  final Uri launchUri = Uri(scheme: 'tel', path: raw);
  if (await canLaunchUrl(launchUri)) {
    await launchUrl(launchUri);
  } else {
    showSnackBar('error', 'phone_call_error'.tr, ColorConstants.redColor);
  }
}

/// Görselin sağ üstündeki yuvarlak cam düğmeler: favori + indir.
class AppBarActionsWidget extends StatelessWidget {
  AppBarActionsWidget({required this.productModel, required this.phoneNumber, super.key});

  final ProductProfilController controller = Get.find<ProductProfilController>();
  final ProductModel productModel;
  final String phoneNumber;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        SizedBox(
          width: 40,
          height: 40,
          child: FavButtonProduct(productProfilStyle: true, product: productModel),
        ),
        const SizedBox(height: 8),
        Material(
          color: const Color(0xB3FFFFFF),
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () {
              controller.checkPermissionAndDownloadImage(controller.productImages[controller.selectedImageIndex.value]);
            },
            child: const SizedBox(
              width: 40,
              height: 40,
              child: Icon(HugeIcons.strokeRoundedDownload01, color: ColorConstants.kPrimaryColor, size: 20),
            ),
          ),
        ),
      ],
    );
  }
}
