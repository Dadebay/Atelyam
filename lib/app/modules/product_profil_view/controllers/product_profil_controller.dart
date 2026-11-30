import 'dart:io';

import 'package:atelyam/app/data/service/image_service.dart';
import 'package:atelyam/app/modules/auth_view/controllers/auth_controller.dart';
import 'package:atelyam/app/product/custom_widgets/widgets.dart';
import 'package:atelyam/app/product/theme/color_constants.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';

class ProductProfilController extends GetxController {
  final ImageService _imageService = ImageService();
  final AuthController authController = Get.find();
  RxInt selectedImageIndex = 0.obs;
  RxList<String> productImages = <String>[].obs;
  RxBool isLoading = true.obs;
  RxInt viewCount = 0.obs;
  RxBool showMoreOptions = false.obs; // New observable for dropdown visibility

  Future<void> fetchImages(int id, String mainImage) async {
    isLoading.value = true;
    try {
      productImages.clear();
      final imageModel = await _imageService.fetchImageByProductID(id);
      if (imageModel != null) {
        productImages.value = imageModel.images.where((img) => img != null).map((img) => authController.ipAddress.value + img!).toList();
        productImages.insert(0, authController.ipAddress.value + mainImage);
      } else {
        productImages.insert(0, authController.ipAddress.value + mainImage);
      }
      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;
    }
  }

  Future<void> fetchViewCount(int id) async {
    try {
      final businessUser = await _imageService.fetchProductById(id);
      if (businessUser != null) {
        viewCount.value = businessUser.viewCount;
      }
    } catch (e) {
      showSnackBar('error', 'image_download_error'.tr, ColorConstants.redColor);
    }
  }

  void updateSelectedImageIndex(int index) {
    selectedImageIndex.value = index;
  }

  Future<void> checkPermissionAndDownloadImage(String imageURL) async {
    try {
      showSnackBar('downloading', 'download_started', ColorConstants.greenColor);

      // These app-specific directories do not require gallery/storage access.
      final Directory? externalDir = Platform.isAndroid ? await getExternalStorageDirectory() : null;
      final Directory downloadsDir = externalDir ?? await getApplicationDocumentsDirectory();
      final Directory dir = Directory('${downloadsDir.path}/Pictures');
      await dir.create(recursive: true);
      final String fileName = 'Atelyam_${DateTime.now().toString().replaceAll(RegExp(r'[^\w]'), '_')}.webp';
      await Dio().download(imageURL, '${dir.path}/$fileName');

      showSnackBar('success', 'downloaded', ColorConstants.kSecondaryColor);
    } catch (e) {
      showSnackBar('error', 'image_download_error'.tr, ColorConstants.redColor);
    }
  }
}
