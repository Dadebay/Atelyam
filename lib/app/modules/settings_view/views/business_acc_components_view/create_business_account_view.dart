// ignore_for_file: deprecated_member_use

import 'package:atelyam/app/data/models/business_category_model.dart';
import 'package:atelyam/app/modules/map_view/views/location_picker_page.dart';
import 'package:atelyam/app/modules/settings_view/components/form_kit.dart';
import 'package:atelyam/app/modules/settings_view/components/profile_app_bar.dart';
import 'package:atelyam/app/modules/settings_view/controllers/product_controller.dart';
import 'package:atelyam/app/product/custom_widgets/index.dart';
import 'package:latlong2/latlong.dart';

class CreateBusinessAccountView extends StatefulWidget {
  const CreateBusinessAccountView({super.key});

  @override
  State<CreateBusinessAccountView> createState() => _CreateBusinessAccountViewState();
}

class _CreateBusinessAccountViewState extends State<CreateBusinessAccountView> {
  final ProductController controller = Get.put<ProductController>(ProductController());
  final List<FocusNode> focusNodes = List.generate(8, (_) => FocusNode());
  final List<TextEditingController> textEditingControllers = List.generate(8, (_) => TextEditingController());
  final _formKey = GlobalKey<FormState>();

  LatLng? _selectedLocation;
  String? _selectedAddress;
  bool _categoryError = false;

  @override
  void initState() {
    super.initState();
    final String? savedPhone = GetStorage().read('phoneNumber');
    if (savedPhone != null && savedPhone.length == PhoneFieldTm.maxDigits) {
      textEditingControllers[1].text = savedPhone;
    }
  }

  Future<void> _pickLocation() async {
    final result = await Get.to(
      () => LocationPickerPage(initialLocation: _selectedLocation),
    );
    if (result != null && result is Map<String, dynamic>) {
      setState(() {
        _selectedLocation = result['location'] as LatLng;
        _selectedAddress = result['address'] as String?;
      });
      controller.selectedLat.value = _selectedLocation!.latitude;
      controller.selectedLong.value = _selectedLocation!.longitude;
    }
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    final bool categoryMissing = controller.selectedCategory.value == null;
    setState(() => _categoryError = categoryMissing);
    final bool formOk = _formKey.currentState!.validate();
    if (categoryMissing || !formOk) {
      return;
    }
    controller.submitBusinessAccount(
      GetMyStatusModel(
        businessName: textEditingControllers[0].text,
        businessPhone: textEditingControllers[1].text,
        address: textEditingControllers[2].text,
        description: textEditingControllers[3].text,
        tiktok: textEditingControllers[4].text,
        instagram: textEditingControllers[5].text,
        youtube: textEditingControllers[6].text,
        website: textEditingControllers[7].text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAF8),
      appBar: ProfileAppBar(title: 'new_business_account'.tr),
      bottomNavigationBar: FormBottomBar(
        child: AgreeButton(onTap: _submit, text: 'add_account'.tr),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          physics: const BouncingScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            _logoSection(),
            FormSection(
              icon: IconlyLight.bag,
              title: 'business_name'.tr,
              children: [
                Obx(
                  () => PickerField(
                    label: 'select_types_of_business'.tr,
                    placeholder: 'select_types_of_business'.tr,
                    icon: IconlyLight.category,
                    required: true,
                    hasError: _categoryError && controller.selectedCategory.value == null,
                    value: controller.selectedCategory.value?.localizedName,
                    onTap: () => showPickerSheet(
                      title: 'select_types_of_business'.tr,
                      options: controller.categories
                          .map(
                            (BusinessCategoryModel c) => PickerOption(
                              label: c.localizedName,
                              selected: controller.selectedCategory.value?.id == c.id,
                              onTap: () {
                                controller.selectedCategory.value = c;
                                setState(() => _categoryError = false);
                              },
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ),
                AppTextField(
                  label: 'business_name'.tr,
                  controller: textEditingControllers[0],
                  focusNode: focusNodes[0],
                  nextFocus: focusNodes[1],
                  icon: IconlyLight.edit,
                  required: true,
                ),
                PhoneFieldTm(
                  label: 'phone_number'.tr,
                  controller: textEditingControllers[1],
                  focusNode: focusNodes[1],
                  nextFocus: focusNodes[2],
                ),
                AppTextField(
                  label: 'description'.tr,
                  controller: textEditingControllers[3],
                  focusNode: focusNodes[3],
                  nextFocus: focusNodes[4],
                  maxLines: 4,
                  required: true,
                ),
              ],
            ),
            FormSection(
              icon: IconlyLight.location,
              title: 'address'.tr,
              children: [
                AppTextField(
                  label: 'address'.tr,
                  controller: textEditingControllers[2],
                  focusNode: focusNodes[2],
                  nextFocus: focusNodes[3],
                  icon: IconlyLight.location,
                  maxLines: 3,
                  required: true,
                ),
                _locationPicker(),
              ],
            ),
            FormSection(
              icon: IconlyLight.send,
              title: 'Instagram · TikTok · YouTube',
              children: [
                AppTextField(
                  label: 'instagram',
                  controller: textEditingControllers[5],
                  focusNode: focusNodes[5],
                  nextFocus: focusNodes[4],
                  icon: Icons.alternate_email_rounded,
                  optional: true,
                ),
                AppTextField(
                  label: 'tiktok',
                  controller: textEditingControllers[4],
                  focusNode: focusNodes[4],
                  nextFocus: focusNodes[6],
                  icon: Icons.music_note_rounded,
                  optional: true,
                ),
                AppTextField(
                  label: 'youtube',
                  controller: textEditingControllers[6],
                  focusNode: focusNodes[6],
                  nextFocus: focusNodes[7],
                  icon: Icons.play_circle_outline_rounded,
                  optional: true,
                ),
                AppTextField(
                  label: 'website',
                  controller: textEditingControllers[7],
                  focusNode: focusNodes[7],
                  icon: Icons.language_rounded,
                  keyboardType: TextInputType.url,
                  optional: true,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _logoSection() {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(vertical: 22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [ColorConstants.kSecondaryColor, ColorConstants.kPrimaryColor],
        ),
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: controller.pickImage,
            child: SizedBox(
              width: 112,
              height: 112,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: ColorConstants.kThirdColor,
                        borderRadius: BorderRadius.circular(36),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(32),
                        child: Obx(
                          () => controller.selectedImage.value != null
                              ? Image.file(controller.selectedImage.value!, fit: BoxFit.cover)
                              : const ColoredBox(
                                  color: Colors.white,
                                  child: Icon(IconlyLight.image, size: 38, color: ColorConstants.mutedTextColor),
                                ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: -4,
                    bottom: -4,
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: ColorConstants.kSecondaryColor, width: 2),
                      ),
                      child: const Icon(Icons.camera_alt_rounded, size: 18, color: ColorConstants.kPrimaryColor),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'logo_upload'.tr,
            style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  Widget _locationPicker() {
    final bool picked = _selectedLocation != null;
    final String subtitle = _selectedAddress != null
        ? _selectedAddress!
        : picked
            ? '${_selectedLocation!.latitude.toStringAsFixed(5)}, ${_selectedLocation!.longitude.toStringAsFixed(5)}'
            : 'tap_map_to_select'.tr;
    return Material(
      color: picked ? ColorConstants.kThirdColor.withOpacity(.35) : ColorConstants.surfaceColor,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: _pickLocation,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: picked ? ColorConstants.kSecondaryColor : Colors.transparent, width: 1.5),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: picked ? ColorConstants.kSecondaryColor : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  picked ? Icons.check_rounded : Icons.map_rounded,
                  color: picked ? Colors.white : ColorConstants.kPrimaryColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'select_location'.tr,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: ColorConstants.darkMainColor),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: picked ? ColorConstants.kSecondaryColor : ColorConstants.mutedTextColor,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: ColorConstants.mutedTextColor),
            ],
          ),
        ),
      ),
    );
  }
}
