// ignore_for_file: deprecated_member_use

import 'package:atelyam/app/modules/settings_view/components/form_kit.dart';
import 'package:atelyam/app/modules/settings_view/components/profile_app_bar.dart';
import 'package:atelyam/app/modules/settings_view/controllers/product_controller.dart';
import 'package:atelyam/app/product/custom_widgets/index.dart';

class CreateProductView extends StatelessWidget {
  CreateProductView({super.key});
  final ProductController controller = Get.put(ProductController());
  final Future<List<GetMyStatusModel>?> businessAccountsFuture = BusinessUserService().getMyStatus();

  final List<FocusNode> focusNodes = List.generate(3, (_) => FocusNode());
  final List<TextEditingController> textEditingControllers = List.generate(3, (_) => TextEditingController());

  final Map<String, TextEditingController> descLangControllers = {
    'en': TextEditingController(),
    'ru': TextEditingController(),
    'ch': TextEditingController(),
    'uz': TextEditingController(),
    'tr': TextEditingController(),
  };

  final Map<String, TextEditingController> priceLangControllers = {
    'en': TextEditingController(),
    'ru': TextEditingController(),
    'ch': TextEditingController(),
    'uz': TextEditingController(),
    'tr': TextEditingController(),
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAF8),
      appBar: ProfileAppBar(title: 'create_product'.tr),
      bottomNavigationBar: FormBottomBar(
        child: AgreeButton(
          onTap: _submit,
          text: 'upload_product'.tr,
        ),
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusScope.of(context).unfocus(),
        child: ListView(
          physics: const BouncingScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            _photosSection(),
            _basicsSection(),
            _priceSection(),
            _descriptionSection(),
            _translationsSection(context),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    await controller.addProductToBackend(
      nameController: textEditingControllers[0].text,
      descriptionController: textEditingControllers[2].text,
      priceController: textEditingControllers[1].text,
      descriptionEn: descLangControllers['en']!.text,
      descriptionRu: descLangControllers['ru']!.text,
      descriptionCh: descLangControllers['ch']!.text,
      descriptionUz: descLangControllers['uz']!.text,
      descriptionTr: descLangControllers['tr']!.text,
      priceEn: priceLangControllers['en']!.text,
      priceRu: priceLangControllers['ru']!.text,
      priceCh: priceLangControllers['ch']!.text,
      priceUz: priceLangControllers['uz']!.text,
      priceTr: priceLangControllers['tr']!.text,
    );
  }

  // ─── 1. Fotoğraflar ───────────────────────────────────────────────────────
  Widget _photosSection() {
    return FormSection(
      icon: IconlyLight.image,
      title: 'main_image_upload'.tr,
      subtitle: '${'upload_images'.tr} (Max ${controller.maxImageCount})',
      children: [
        GestureDetector(
          onTap: controller.pickImage,
          child: Obx(() {
            final file = controller.selectedImage.value;
            return AspectRatio(
              aspectRatio: 1.35,
              child: Container(
                decoration: BoxDecoration(
                  color: ColorConstants.surfaceColor,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: file == null ? ColorConstants.lineColor : ColorConstants.kSecondaryColor,
                    width: file == null ? 1.5 : 2,
                  ),
                ),
                child: file == null
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: const BoxDecoration(color: ColorConstants.kThirdColor, shape: BoxShape.circle),
                            child: const Icon(Icons.add_a_photo_rounded, color: ColorConstants.kPrimaryColor, size: 26),
                          ),
                          const SizedBox(height: 10),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Text(
                              'main_image_upload'.tr,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: ColorConstants.kPrimaryColor,
                                fontWeight: FontWeight.w700,
                                fontSize: 14.5,
                              ),
                            ),
                          ),
                        ],
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.file(file, fit: BoxFit.cover),
                            Positioned(
                              right: 10,
                              bottom: 10,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: const Color(0xB3000000),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.edit_rounded, color: Colors.white, size: 16),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            );
          }),
        ),
        const SizedBox(height: 14),
        Obx(() {
          final int count = controller.selectedImages.length;
          final int total = count < controller.maxImageCount ? count + 1 : count;
          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: total,
            itemBuilder: (context, index) {
              if (index < count) {
                return WidgetsMine().buildImageItem(
                  image: controller.selectedImages[index]!,
                  onTap: () => controller.selectedImages.removeAt(index),
                );
              }
              return WidgetsMine().buildUploadButton(onTap: controller.pickImages);
            },
          );
        }),
      ],
    );
  }

  // ─── 2. Temel bilgiler ────────────────────────────────────────────────────
  Widget _basicsSection() {
    return FormSection(
      icon: IconlyLight.bag,
      title: 'product_name'.tr,
      children: [
        FutureBuilder<List<GetMyStatusModel>?>(
          future: businessAccountsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Padding(
                padding: EdgeInsets.only(bottom: 14),
                child: LinearProgressIndicator(minHeight: 3, color: ColorConstants.kSecondaryColor),
              );
            }
            final accounts = (snapshot.data ?? []).where((a) => a.id != null).toList();
            if (accounts.isEmpty) {
              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF4F4),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline_rounded, color: ColorConstants.redColor),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'no_business_account'.tr,
                        style: const TextStyle(color: ColorConstants.redColor, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              );
            }
            if (accounts.length == 1 && controller.selectedBusinessId.value == null) {
              WidgetsBinding.instance.addPostFrameCallback((_) => controller.selectedBusinessId.value = accounts.first.id);
            }
            return Obx(() {
              final selected = accounts.where((a) => a.id == controller.selectedBusinessId.value).toList();
              return PickerField(
                label: 'business_accounts'.tr,
                placeholder: 'business_accounts'.tr,
                icon: IconlyLight.user,
                value: selected.isEmpty ? null : selected.first.businessName,
                onTap: () => showPickerSheet(
                  title: 'business_accounts'.tr,
                  options: accounts
                      .map(
                        (a) => PickerOption(
                          label: a.businessName ?? '',
                          selected: a.id == controller.selectedBusinessId.value,
                          onTap: () => controller.selectedBusinessId.value = a.id,
                        ),
                      )
                      .toList(),
                ),
              );
            });
          },
        ),
        Obx(
          () => PickerField(
            label: 'select_types_of_business'.tr,
            placeholder: 'select_types_of_business'.tr,
            icon: IconlyLight.category,
            required: true,
            value: controller.selectedCategory.value?.localizedName,
            onTap: () => showPickerSheet(
              title: 'select_types_of_business'.tr,
              options: controller.categories
                  .map(
                    (c) => PickerOption(
                      label: c.localizedName,
                      selected: controller.selectedCategory.value?.id == c.id,
                      onTap: () => controller.selectedCategory.value = c,
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
        Obx(
          () => PickerField(
            label: 'select_categories'.tr,
            placeholder: 'select_categories'.tr,
            icon: IconlyLight.discovery,
            required: true,
            value: controller.selectedHashtag.value?.localizedName,
            onTap: () => showPickerSheet(
              title: 'select_categories'.tr,
              options: controller.hashtags
                  .map(
                    (h) => PickerOption(
                      label: h.localizedName,
                      selected: controller.selectedHashtag.value?.id == h.id,
                      onTap: () => controller.selectedHashtag.value = h,
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
        AppTextField(
          label: 'product_name'.tr,
          controller: textEditingControllers[0],
          focusNode: focusNodes[0],
          nextFocus: focusNodes[1],
          icon: IconlyLight.edit,
          required: true,
        ),
      ],
    );
  }

  // ─── 3. Fiyat ─────────────────────────────────────────────────────────────
  Widget _priceSection() {
    return FormSection(
      icon: IconlyLight.wallet,
      title: 'price'.tr,
      children: [
        AppTextField(
          label: 'price'.tr,
          controller: textEditingControllers[1],
          focusNode: focusNodes[1],
          nextFocus: focusNodes[2],
          icon: IconlyLight.wallet,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          hint: '0',
        ),
        FieldLabel('select_currency'.tr),
        Obx(
          () => Row(
            children: ['TMT', 'UZS', 'USD'].map((currency) {
              final bool selected = controller.selectedCurrency.value == currency;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: currency == 'USD' ? 0 : 8),
                  child: GestureDetector(
                    onTap: () => controller.selectedCurrency.value = currency,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected ? ColorConstants.kPrimaryColor : ColorConstants.surfaceColor,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        currency,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: selected ? Colors.white : ColorConstants.kPrimaryColor,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  // ─── 4. Açıklama ──────────────────────────────────────────────────────────
  Widget _descriptionSection() {
    return FormSection(
      icon: IconlyLight.document,
      title: 'description'.tr,
      children: [
        AppTextField(
          label: 'description'.tr,
          controller: textEditingControllers[2],
          focusNode: focusNodes[2],
          maxLines: 5,
        ),
      ],
    );
  }

  // ─── 5. Diğer diller ──────────────────────────────────────────────────────
  Widget _translationsSection(BuildContext context) {
    const langs = [
      {'code': 'en', 'label': '🇬🇧 English'},
      {'code': 'ru', 'label': '🇷🇺 Русский'},
      {'code': 'ch', 'label': '🇨🇳 中文'},
      {'code': 'uz', 'label': '🇺🇿 Uzbek'},
      {'code': 'tr', 'label': '🇹🇷 Türkçe'},
    ];
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: ColorConstants.lineColor),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
          collapsedShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
          leading: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: ColorConstants.kThirdColor.withOpacity(.4),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(Icons.translate_rounded, size: 20, color: ColorConstants.kPrimaryColor),
          ),
          title: Text(
            'other_languages'.tr,
            style: const TextStyle(
              color: ColorConstants.kPrimaryColor,
              fontWeight: FontWeight.w800,
              fontSize: 17,
            ),
          ),
          children: langs.map((lang) => _langFields(lang['code']!, lang['label']!)).toList(),
        ),
      ),
    );
  }

  Widget _langFields(String code, String label) {
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: ColorConstants.surfaceColor, borderRadius: BorderRadius.circular(12)),
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
          ),
          const SizedBox(height: 10),
          AppTextField(label: 'description'.tr, controller: descLangControllers[code]!, maxLines: 3),
          AppTextField(
            label: 'price'.tr,
            controller: priceLangControllers[code]!,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
        ],
      ),
    );
  }
}
