import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:atelyam/app/data/models/business_category_model.dart';
import 'package:atelyam/app/data/models/business_user_model.dart';
import 'package:atelyam/app/data/models/hashtag_model.dart';
import 'package:atelyam/app/data/service/auth_service.dart';
import 'package:atelyam/app/data/service/business_category_service.dart';
import 'package:atelyam/app/data/service/business_user_service.dart';
import 'package:atelyam/app/data/service/hashtag_service.dart';
import 'package:atelyam/app/modules/auth_view/controllers/auth_controller.dart';
import 'package:atelyam/app/modules/home_view/controllers/home_controller.dart';
import 'package:atelyam/app/product/custom_widgets/widgets.dart';
import 'package:atelyam/app/product/theme/color_constants.dart';
import 'package:dio/dio.dart' as dio;
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class ProductController extends GetxController {
  final AuthController authController = Get.find();
  RxList<BusinessCategoryModel> categories = <BusinessCategoryModel>[].obs;
  RxList<HashtagModel> hashtags = <HashtagModel>[].obs;
  final HomeController homeController = Get.find<HomeController>();
  final maxImageCount = 4; // Maksimum resim sayısı
  Rx<BusinessCategoryModel?> selectedCategory = Rx<BusinessCategoryModel?>(null);
  Rx<HashtagModel?> selectedHashtag = Rx<HashtagModel?>(null);
  Rx<int?> selectedBusinessId = Rx<int?>(null);
  Rx<File?> selectedImage = Rx<File?>(null);
  RxList<File?> selectedImages = RxList<File?>([]); // 1. Değişiklik: Liste yapısı
  RxList<String?> selectedImagesEditProduct = RxList<String?>([]); // 1. Değişiklik: Liste yapısı
  RxList<String?> deleteImageNames = RxList<String?>([]); // 1. Değişiklik: Liste yapısı
  // Harita konum seçimi için
  Rx<double?> selectedLat = Rx<double?>(null);
  Rx<double?> selectedLong = Rx<double?>(null); // 1. Değişiklik: Liste yapısı
  RxString selectedCurrency = 'TMT'.obs;

  final BusinessCategoryService _categoryService = BusinessCategoryService();
  final dio.Dio _dio = dio.Dio(); // Dio örneğini oluştur
  final HashtagService _hashtagService = HashtagService();
  final ImagePicker _picker = ImagePicker();

  @override
  void onInit() {
    super.onInit();
    loadCategories();
    loadHashtags();
    _initCurrency();
  }

  void _initCurrency() {
    final String langCode = GetStorage().read('langCode') ?? Get.locale?.languageCode ?? 'tm';
    if (langCode == 'tm') {
      selectedCurrency.value = 'TMT';
    } else if (langCode == 'uz') {
      selectedCurrency.value = 'UZS';
    } else {
      selectedCurrency.value = 'USD';
    }
  }

  Future<XFile?> compressImage(File file) async {
    final int fileSizeInBytes = await file.length();
    final double fileSizeInMB = fileSizeInBytes / (1024 * 1024);

    int quality = 60;

    if (fileSizeInMB < 5) {
      quality = 60; // Reduced from 70 for faster loading
    } else if (fileSizeInMB >= 5 && fileSizeInMB < 10) {
      quality = 40; // Reduced from 50 for faster loading
    } else {
      quality = 25; // Reduced from 30 for faster loading
    }

    final compressedImage = await FlutterImageCompress.compressAndGetFile(
      file.absolute.path,
      file.absolute.path + '_compressed.jpg',
      quality: quality,
      minWidth: 800, // Reduced from 1000 for faster loading
      minHeight: 800, // Reduced from 1000 for faster loading
    );
    return compressedImage;
  }

  Future<void> pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      final File file = File(image.path);
      final compressedImage = await compressImage(file);
      if (compressedImage != null) {
        selectedImage.value = File(compressedImage.path);
      }
    }
  }

  Future<void> pickImages({bool isEditProduct = false}) async {
    final List<XFile> images = await _picker.pickMultiImage();
    if (images.isNotEmpty) {
      if (selectedImages.length + images.length > maxImageCount) {
        showSnackBar('error', 'max_4_images'.tr, ColorConstants.redColor);
        return;
      }

      for (var image in images) {
        final File file = File(image.path);
        final compressedImage = await compressImage(file);
        if (compressedImage != null) {
          if (isEditProduct) {
            selectedImagesEditProduct.add(compressedImage.path);
          } else {
            selectedImages.add(File(compressedImage.path));
          }
        }
      }
    }
  }

  Future<void> addProductToBackend({
    required String nameController,
    required String descriptionController,
    required String priceController,
    String descriptionEn = '',
    String descriptionRu = '',
    String descriptionCh = '',
    String descriptionUz = '',
    String descriptionTr = '',
    String priceEn = '',
    String priceRu = '',
    String priceCh = '',
    String priceUz = '',
    String priceTr = '',
  }) async {
    if (selectedCategory.value == null || selectedHashtag.value == null) {
      showSnackBar('error', 'fill_all_fields'.tr, ColorConstants.redColor);
      return;
    }
    final businesses = await BusinessUserService().getMyStatus();
    if (businesses == null || businesses.isEmpty) {
      showSnackBar('error', 'no_business_account'.tr, ColorConstants.redColor);
      return;
    }
    final businessId = selectedBusinessId.value ?? (businesses.length == 1 ? businesses.first.id : null);
    if (businessId == null || !businesses.any((business) => business.id == businessId)) {
      showSnackBar('error', 'fill_all_fields'.tr, ColorConstants.redColor);
      return;
    }

    homeController.agreeButton.toggle();
    final token = await Auth().getToken();

    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${authController.ipAddress.value}/mobile/uploadProducts/'),
      );
      request.headers.addAll({
        'Authorization': 'Bearer $token',
        'Content-Type': 'multipart/form-data',
      });

      request.fields.addAll({
        'business_id': businessId.toString(),
        'category_id': selectedCategory.value!.id.toString(),
        'hashtag_id': selectedHashtag.value!.id.toString(),
        'name': nameController,
        'description': descriptionController,
        'price': priceController,
        if (descriptionEn.isNotEmpty) 'description_en': descriptionEn,
        if (descriptionRu.isNotEmpty) 'description_ru': descriptionRu,
        if (descriptionCh.isNotEmpty) 'description_ch': descriptionCh,
        if (descriptionUz.isNotEmpty) 'description_uz': descriptionUz,
        if (descriptionTr.isNotEmpty) 'description_tr': descriptionTr,
        if (priceEn.isNotEmpty) 'price_en': priceEn,
        if (priceRu.isNotEmpty) 'price_ru': priceRu,
        if (priceCh.isNotEmpty) 'price_ch': priceCh,
        if (priceUz.isNotEmpty) 'price_uz': priceUz,
        if (priceTr.isNotEmpty) 'price_tr': priceTr,
      });

      if (selectedImage.value != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'file',
            selectedImage.value!.path,
          ),
        );
      }
      final response = await request.send();
      final responseBytes = await response.stream.toBytes(); // Byte olarak oku
      final responseBody = utf8.decode(responseBytes); // UTF-8 formatına çevir
      if (response.statusCode == 201) {
        final responseData = jsonDecode(responseBody);
        if (selectedImages.isNotEmpty) {
          await uploadProductImages(int.parse(responseData['id'].toString())); // Resimleri yükle
        } else {
          Get.back(result: true);
          showSnackBar('success', 'product_upload_success'.tr, ColorConstants.greenColor);
        }
      } else {
        showSnackBar('error', 'product_creation_failed'.tr, ColorConstants.redColor);
      }
    } catch (e) {
      showSnackBar('error', 'error_occured'.tr, ColorConstants.redColor);
    } finally {
      homeController.agreeButton.toggle();
    }
  }

  Future<void> uploadProductImages(int productId) async {
    final token = await Auth().getToken();
    try {
      final request = http.MultipartRequest(
        'PUT',
        Uri.parse('${authController.ipAddress.value}/mobile/uploadImage/$productId/'),
      );
      request.headers.addAll({
        'Authorization': 'Bearer $token',
        'Content-Type': 'multipart/form-data',
      });

      // selectedImages listesinin boyutunu kontrol et
      if (selectedImages.isEmpty) {
        for (int i = 0; i < selectedImagesEditProduct.length; i++) {
          if (selectedImagesEditProduct[i] != null) {
            log(selectedImagesEditProduct[i].toString());
            if (selectedImagesEditProduct[i]!.startsWith('/media/')) {
            } else {
              request.files.add(
                await http.MultipartFile.fromPath(
                  'img${i + 1}', // img1, img2, img3, img4
                  selectedImagesEditProduct[i]!,
                ),
              );
            }
          } else {}
        }
      } else {
        for (int i = 0; i < selectedImages.length; i++) {
          if (selectedImages[i] != null) {
            request.files.add(
              await http.MultipartFile.fromPath(
                'img${i + 1}', // img1, img2, img3, img4
                selectedImages[i]!.path,
              ),
            );
          } else {}
        }
      }
      if (selectedImagesEditProduct.isNotEmpty || selectedImages.isNotEmpty) {
        final response = await request.send();
        if (response.statusCode == 200) {
          Get.back(result: true);
          showSnackBar('success', 'product_upload_success'.tr, ColorConstants.greenColor);
        } else {
          showSnackBar('error', 'image_upload_failed'.tr, ColorConstants.redColor);
        }
      }
    } catch (e) {
      showSnackBar('error', 'error_occured'.tr, ColorConstants.redColor);
    }
  }

  Future<void> deleteSelectedImage(int productId, int imageIndex) async {
    final token = await Auth().getToken();
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${authController.ipAddress.value}/mobile/uploadImage/$productId/'),
      );
      request.headers.addAll({
        'Authorization': 'Bearer $token',
        'Content-Type': 'multipart/form-data',
      });

      request.fields['img${imageIndex}'] = '1'; // Sadece index numarasını gönderiyoruz

      final response = await request.send();
      if (response.statusCode == 200) {
        showSnackBar('success', 'image_deleted'.tr, ColorConstants.greenColor);
      } else {
        showSnackBar('error', 'image_upload_failed'.tr, ColorConstants.redColor);
      }
    } catch (e) {
      print('Error occurred: $e');
      showSnackBar('error', 'error_occured'.tr, ColorConstants.redColor);
    }
  }

  Future<void> updateProduct({
    required int productId,
    required String nameController,
    required String descriptionController,
    required String priceController,
    String descriptionEn = '',
    String descriptionRu = '',
    String descriptionCh = '',
    String descriptionUz = '',
    String descriptionTr = '',
    String priceEn = '',
    String priceRu = '',
    String priceCh = '',
    String priceUz = '',
    String priceTr = '',
  }) async {
    if (selectedCategory.value == null || selectedHashtag.value == null) {
      showSnackBar('error', 'fill_all_fields'.tr, ColorConstants.redColor);
      return;
    }
    homeController.agreeButton.toggle();
    final token = await Auth().getToken();
    try {
      final url = '${authController.ipAddress.value}/mobile/productUpdate/$productId/';
      print('🟡 ===== UPDATE PRODUCT START =====');
      print('🟡 URL: $url');
      print('🟡 ProductId: $productId');

      final request = http.MultipartRequest('POST', Uri.parse(url));
      request.headers.addAll({
        'Authorization': 'Bearer $token',
        'Content-Type': 'multipart/form-data',
      });
      request.fields.addAll({
        'category_id': selectedCategory.value!.id.toString(),
        'hashtag_id': selectedHashtag.value!.id.toString(),
        'name': nameController,
        'description': descriptionController,
        'price': priceController,
        if (descriptionEn.isNotEmpty) 'description_en': descriptionEn,
        if (descriptionRu.isNotEmpty) 'description_ru': descriptionRu,
        if (descriptionCh.isNotEmpty) 'description_ch': descriptionCh,
        if (descriptionUz.isNotEmpty) 'description_uz': descriptionUz,
        if (descriptionTr.isNotEmpty) 'description_tr': descriptionTr,
        if (priceEn.isNotEmpty) 'price_en': priceEn,
        if (priceRu.isNotEmpty) 'price_ru': priceRu,
        if (priceCh.isNotEmpty) 'price_ch': priceCh,
        if (priceUz.isNotEmpty) 'price_uz': priceUz,
        if (priceTr.isNotEmpty) 'price_tr': priceTr,
      });

      print('🟡 --- request.fields (TÜMÜ) ---');
      request.fields.forEach((key, value) {
        print('  [$key] = "$value"');
      });
      print('🟡 Toplam field sayısı: ${request.fields.length}');

      if (selectedImage.value != null) {
        print('🟡 Resim ekleniyor: ${selectedImage.value!.path}');
        request.files.add(
          await http.MultipartFile.fromPath(
            'img',
            selectedImage.value!.path,
          ),
        );
      } else {
        print('🟡 Resim seçilmedi, img alanı gönderilmiyor.');
      }

      print('🟡 İstek gönderiliyor...');
      final response = await request.send();
      final responseBytes = await response.stream.toBytes();
      final responseBody = utf8.decode(responseBytes);

      print('🟡 Response statusCode: ${response.statusCode}');
      print('🟡 Response body: $responseBody');
      print('🟡 ===== UPDATE PRODUCT END =====');

      if (response.statusCode == 200) {
        Get.back(result: true);
        showSnackBar('success', 'product_updated'.tr, ColorConstants.greenColor);
      } else {
        showSnackBar('error', 'update_failed'.tr, ColorConstants.redColor);
      }
    } catch (e, stackTrace) {
      print('❌ updateProduct hata: $e');
      print('❌ StackTrace: $stackTrace');
      showSnackBar('error', 'error_occurred'.tr, ColorConstants.redColor);
    } finally {
      homeController.agreeButton.toggle();
    }
  }

  Future<void> deleteProduct(int productID) async {
    final token = await Auth().getToken();
    final headers = {
      'Authorization': 'Bearer $token',
    };
    try {
      final response = await http.delete(
        Uri.parse('${authController.ipAddress.value}/mobile/productDelete/$productID/'),
        headers: headers,
      );
      if (response.statusCode == 200) {
        Get.back(result: true);
        Get.back(result: true);
        showSnackBar('success', 'product_deleted'.tr, ColorConstants.greenColor);
      } else {
        showSnackBar('error', 'anErrorOccurred'.tr + '${response.reasonPhrase}', ColorConstants.redColor);
      }
    } catch (e) {
      Get.back(result: true);
      showSnackBar('error', 'anErrorOccurred'.tr + '$e', ColorConstants.redColor);
    }
  }

  Future<void> submitBusinessAccount(GetMyStatusModel businessUser) async {
    if (selectedCategory.value == null) {
      showSnackBar('error', 'fill_all_fields', ColorConstants.redColor);
      return;
    }
    if (selectedImage.value == null) {
      showSnackBar('error', 'logo_upload', ColorConstants.redColor);
      return;
    }

    final token = await Auth().getToken();
    final headers = {
      'Authorization': 'Bearer $token',
      'Content-Type': 'multipart/form-data',
    };
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('${authController.ipAddress.value}/mobile/createUser/'),
    );
    request.fields.addAll({
      'title_id': selectedCategory.value!.id.toString(),
      'businessName': businessUser.businessName!,
      'businessPhone': businessUser.businessPhone!,
      'description': businessUser.description!,
      'address': businessUser.address!,
      'tiktok': businessUser.tiktok!,
      'instagram': businessUser.instagram!,
      'youtube': businessUser.youtube!,
      'website': businessUser.website!,
      if (selectedLat.value != null) 'lat': selectedLat.value.toString(),
      if (selectedLong.value != null) 'long': selectedLong.value.toString(),
    });
    request.files.add(
      await http.MultipartFile.fromPath('file', selectedImage.value!.path),
    );
    request.headers.addAll(headers);
    try {
      final response = await request.send();
      print(response.statusCode);
      print(response.stream.toBytes());
      if (response.statusCode == 201) {
        Get.back(result: true);
      } else if (response.statusCode == 400) {
        showSnackBar('error', 'account_already_exist', ColorConstants.redColor);
      } else {
        showSnackBar('error', '${'account_create_failed'} ${response.reasonPhrase}', ColorConstants.redColor);
      }
    } catch (e) {
      Get.back(result: true);
      showSnackBar('error', '${'anErrorOccurred'} $e', ColorConstants.redColor);
    }
  }

  Future<void> updateBusinessAccount(GetMyStatusModel businessUser, String backPhoto) async {
    print('🔵 ===== UPDATE BUSINESS ACCOUNT START =====');
    print('🔵 Business Name: ${businessUser.businessName}');
    print('🔵 Business Phone: ${businessUser.businessPhone}');
    print('🔵 Address: ${businessUser.address}');
    print('🔵 Description: ${businessUser.description}');
    print('🔵 TikTok: ${businessUser.tiktok}');
    print('🔵 Instagram: ${businessUser.instagram}');
    print('🔵 YouTube: ${businessUser.youtube}');
    print('🔵 Website: ${businessUser.website}');
    print('🔵 Lat: ${selectedLat.value}');
    print('🔵 Long: ${selectedLong.value}');
    print('🔵 Has Image: ${selectedImage.value != null}');

    homeController.agreeButton.toggle();
    final token = await Auth().getToken();
    print('🔵 Token: ${token?.substring(0, 20)}...');

    final headers = {
      'Authorization': 'Bearer $token',
      'Content-Type': 'multipart/form-data',
    };
    final dio.FormData formData = dio.FormData.fromMap({
      'business_id': businessUser.id?.toString() ?? '',
      'businessName': businessUser.businessName ?? '',
      'businessPhone': businessUser.businessPhone ?? '',
      'description': businessUser.description ?? '',
      'address': businessUser.address ?? '',
      'tiktok': businessUser.tiktok ?? '',
      'instagram': businessUser.instagram ?? '',
      'youtube': businessUser.youtube ?? '',
      'website': businessUser.website ?? '',
      'lat': selectedLat.value?.toString() ?? '',
      'long': selectedLong.value?.toString() ?? '',
    });

    print('🔵 FormData fields:');
    formData.fields.forEach((field) {
      print('  ${field.key}: ${field.value}');
    });

    if (selectedImage.value != null) {
      print('🔵 Adding image to formData: ${selectedImage.value!.path}');
      formData.files.add(
        MapEntry(
          'img',
          await dio.MultipartFile.fromFile(
            selectedImage.value!.path,
          ),
        ),
      );
    }

    print('🔵 Sending POST request to: ${authController.ipAddress.value}/mobile/updateBusiness/');

    try {
      final response = await _dio.post(
        '${authController.ipAddress.value}/mobile/updateBusiness/',
        data: formData,
        options: dio.Options(headers: headers),
      );

      print('✅ Response Status Code: ${response.statusCode}');
      print('✅ Response Data: ${response.data}');

      if (response.statusCode == 200) {
        Get.back(result: true);
        showSnackBar('success', 'business_account_updated', ColorConstants.greenColor);
      } else {
        print('⚠️ Non-200 status: ${response.statusCode}');
        print('⚠️ Response message: ${response.statusMessage}');
        showSnackBar('error', '${'business_account_not_updated'} ${response.statusMessage}', ColorConstants.redColor);
      }
    } on dio.DioException catch (e) {
      print('❌ DioException occurred!');
      print('❌ Error Type: ${e.type}');
      print('❌ Error Message: ${e.message}');
      print('❌ Response Status Code: ${e.response?.statusCode}');
      print('❌ Response Data: ${e.response?.data}');
      print('❌ Response Headers: ${e.response?.headers}');
      print('❌ Request Data: ${e.requestOptions.data}');
      print('❌ Request Headers: ${e.requestOptions.headers}');
      print('❌ Stack Trace: ${e.stackTrace}');

      Get.back(result: true);
      showSnackBar('error', '${'anErrorOccurred'} ${e.response?.statusCode}: ${e.response?.data}', ColorConstants.redColor);
    } catch (e, stackTrace) {
      print('❌ Unexpected error: $e');
      print('❌ Stack trace: $stackTrace');
      Get.back(result: true);
      showSnackBar('error', '${'anErrorOccurred'} $e', ColorConstants.redColor);
    } finally {
      homeController.agreeButton.toggle();
      print('🔵 ===== UPDATE BUSINESS ACCOUNT END =====');
    }
  }

  Future<void> deleteBusiness(int businessId) async {
    final token = await Auth().getToken();
    final headers = {
      'Authorization': 'Bearer $token',
    };
    try {
      final response = await http.delete(
        Uri.parse('${authController.ipAddress.value}/mobile/deleteBusiness/?business_id=$businessId'),
        headers: headers,
      );
      if (response.statusCode == 200) {
        Get.back(result: true);
        Get.back(result: true);
        showSnackBar('success', 'deleted_success', ColorConstants.greenColor);
      } else {
        showSnackBar('error', 'anErrorOccurred'.tr + '${response.reasonPhrase}', ColorConstants.redColor);
      }
    } catch (e) {
      Get.back(result: true);
      showSnackBar('error', '${'anErrorOccurred'} $e', ColorConstants.redColor);
    } finally {}
  }

  Future<void> loadCategories() async {
    final result = await _categoryService.fetchCategories();
    if (result != null) {
      categories.value = result;
    }
  }

  Future<void> loadHashtags() async {
    final result = await _hashtagService.fetchHashtags();
    hashtags.value = result;
  }
}
