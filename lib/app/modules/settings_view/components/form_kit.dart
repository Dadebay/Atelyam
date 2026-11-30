import 'package:atelyam/app/product/theme/color_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// Form sayfaları için ortak, sade ve dokunması kolay bileşenler.

/// Başlıklı, yuvarlatılmış beyaz bölüm kartı.
class FormSection extends StatelessWidget {
  const FormSection({
    required this.icon,
    required this.title,
    required this.children,
    this.subtitle,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: ColorConstants.lineColor),
        boxShadow: const [BoxShadow(color: Color(0x0F092104), blurRadius: 14, offset: Offset(0, 5))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: ColorConstants.kThirdColor.withOpacity(.4),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, size: 20, color: ColorConstants.kPrimaryColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: ColorConstants.kPrimaryColor,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: ColorConstants.mutedTextColor, fontSize: 12.5),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}

/// Alan başlığı (üstte küçük etiket, zorunluysa kırmızı yıldız).
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {this.required = false, this.optional = false, super.key});
  final String text;
  final bool required;
  final bool optional;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7, left: 2),
      child: Row(
        children: [
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: ColorConstants.darkMainColor,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (required)
            const Text(' *', style: TextStyle(color: ColorConstants.redColor, fontWeight: FontWeight.w800)),
          if (optional)
            const Padding(
              padding: EdgeInsets.only(left: 6),
              child: Text('•', style: TextStyle(color: ColorConstants.mutedTextColor, fontSize: 12)),
            ),
        ],
      ),
    );
  }
}

InputDecoration _fieldDecoration({String? hint, IconData? icon, Widget? suffix}) {
  OutlineInputBorder border(Color color, [double width = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color, width: width),
      );
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Color(0xFFA3A99F), fontWeight: FontWeight.w500, fontSize: 15),
    filled: true,
    fillColor: ColorConstants.surfaceColor,
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
    prefixIcon: icon == null ? null : Icon(icon, size: 20, color: ColorConstants.mutedTextColor),
    prefixIconConstraints: const BoxConstraints(minWidth: 44),
    suffixIcon: suffix,
    border: border(Colors.transparent),
    enabledBorder: border(Colors.transparent),
    focusedBorder: border(ColorConstants.kSecondaryColor, 1.6),
    errorBorder: border(ColorConstants.redColor, 1.2),
    focusedErrorBorder: border(ColorConstants.redColor, 1.6),
    errorStyle: const TextStyle(color: ColorConstants.redColor, fontSize: 12, fontWeight: FontWeight.w600),
  );
}

/// Etiketli, dolgulu metin alanı.
class AppTextField extends StatelessWidget {
  const AppTextField({
    required this.label,
    required this.controller,
    this.hint,
    this.icon,
    this.focusNode,
    this.nextFocus,
    this.maxLines = 1,
    this.keyboardType,
    this.required = false,
    this.optional = false,
    this.inputFormatters,
    super.key,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final IconData? icon;
  final FocusNode? focusNode;
  final FocusNode? nextFocus;
  final int maxLines;
  final TextInputType? keyboardType;
  final bool required;
  final bool optional;
  final List<TextInputFormatter>? inputFormatters;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FieldLabel(label, required: required, optional: optional),
          TextFormField(
            controller: controller,
            focusNode: focusNode,
            maxLines: maxLines,
            keyboardType: keyboardType ?? (maxLines > 1 ? TextInputType.multiline : TextInputType.text),
            inputFormatters: inputFormatters,
            textInputAction: maxLines > 1 ? TextInputAction.newline : TextInputAction.next,
            onFieldSubmitted: (_) => nextFocus?.requestFocus(),
            style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600, color: ColorConstants.darkMainColor),
            decoration: _fieldDecoration(hint: hint, icon: icon),
            validator: required ? (value) => (value == null || value.trim().isEmpty) ? 'fill_all_fields'.tr : null : null,
          ),
        ],
      ),
    );
  }
}

/// Dokununca seçim sayfası açan alan.
class PickerField extends StatelessWidget {
  const PickerField({
    required this.label,
    required this.placeholder,
    required this.onTap,
    this.value,
    this.icon,
    this.required = false,
    this.hasError = false,
    super.key,
  });

  final String label;
  final String placeholder;
  final String? value;
  final IconData? icon;
  final bool required;
  final bool hasError;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool filled = value != null && value!.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FieldLabel(label, required: required),
          Material(
            color: ColorConstants.surfaceColor,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                FocusManager.instance.primaryFocus?.unfocus();
                HapticFeedback.selectionClick();
                onTap();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: hasError ? ColorConstants.redColor : Colors.transparent, width: 1.2),
                ),
                child: Row(
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 20, color: filled ? ColorConstants.kSecondaryColor : ColorConstants.mutedTextColor),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: Text(
                        filled ? value! : placeholder,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: filled ? FontWeight.w600 : FontWeight.w500,
                          color: filled ? ColorConstants.darkMainColor : const Color(0xFFA3A99F),
                        ),
                      ),
                    ),
                    const Icon(Icons.keyboard_arrow_down_rounded, color: ColorConstants.mutedTextColor),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PickerOption {
  const PickerOption({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;
}

/// Alttan açılan, büyük dokunma alanlı seçim sayfası.
void showPickerSheet({required String title, required List<PickerOption> options}) {
  Get.bottomSheet(
    SafeArea(
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        constraints: BoxConstraints(maxHeight: Get.height * .7),
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: ColorConstants.lineColor, borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 10),
                child: Text(
                  title,
                  style: const TextStyle(color: ColorConstants.kPrimaryColor, fontSize: 19, fontWeight: FontWeight.w800),
                ),
              ),
            ),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                physics: const BouncingScrollPhysics(),
                itemCount: options.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final option = options[index];
                  return Material(
                    color: option.selected ? ColorConstants.kThirdColor.withOpacity(.35) : ColorConstants.surfaceColor,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        HapticFeedback.selectionClick();
                        option.onTap();
                        Get.back();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: option.selected ? ColorConstants.kSecondaryColor : Colors.transparent,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                option.label,
                                style: TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: option.selected ? FontWeight.w800 : FontWeight.w600,
                                  color: ColorConstants.darkMainColor,
                                ),
                              ),
                            ),
                            if (option.selected)
                              const Icon(Icons.check_circle_rounded, color: ColorConstants.kSecondaryColor, size: 22),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    ),
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
  );
}

/// Ekranın altına sabitlenen gönderme çubuğu.
class FormBottomBar extends StatelessWidget {
  const FormBottomBar({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: ColorConstants.lineColor)),
      ),
      child: SafeArea(top: false, child: child),
    );
  }
}

/// Yalnızca Türkmenistan (+993) numarası alan telefon alanı; ülke seçimi yoktur.
class PhoneFieldTm extends StatelessWidget {
  const PhoneFieldTm({
    required this.label,
    required this.controller,
    this.focusNode,
    this.nextFocus,
    this.required = true,
    super.key,
  });

  final String label;
  final TextEditingController controller;
  final FocusNode? focusNode;
  final FocusNode? nextFocus;
  final bool required;

  static const int maxDigits = 8;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FieldLabel(label, required: required),
          TextFormField(
            controller: controller,
            focusNode: focusNode,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            onFieldSubmitted: (_) => nextFocus?.requestFocus(),
            inputFormatters: [
              LengthLimitingTextInputFormatter(maxDigits),
              FilteringTextInputFormatter.digitsOnly,
            ],
            style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600, color: ColorConstants.darkMainColor),
            decoration: _fieldDecoration(hint: '65 656565').copyWith(
              prefixIcon: const Padding(
                padding: EdgeInsets.only(left: 14, right: 10),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('🇹🇲', style: TextStyle(fontSize: 20)),
                    SizedBox(width: 6),
                    Text(
                      '+993',
                      style: TextStyle(
                        color: ColorConstants.kPrimaryColor,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              prefixIconConstraints: const BoxConstraints(minWidth: 0),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return required ? 'errorEmpty'.tr : null;
              }
              return value.length != maxDigits ? 'errorPhoneCount'.tr : null;
            },
          ),
        ],
      ),
    );
  }
}
