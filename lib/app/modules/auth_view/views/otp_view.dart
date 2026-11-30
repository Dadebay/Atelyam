// ignore_for_file: deprecated_member_use

import 'package:atelyam/app/product/custom_widgets/index.dart';
import 'package:atelyam/app/utils/adaptive_layout.dart';
import 'package:hugeicons/hugeicons.dart';

/// 4 haneli doğrulama kodu ekranı.
class OTPView extends StatefulWidget {
  const OTPView({required this.phoneNumber, required this.userName, super.key});

  final String phoneNumber;
  final String userName;

  @override
  State<OTPView> createState() => _OTPViewState();
}

class _OTPViewState extends State<OTPView> {
  final TextEditingController _codeController = TextEditingController();
  final FocusNode _codeFocusNode = FocusNode();
  final AuthController _authController = Get.find<AuthController>();
  bool _isVerifying = false;

  @override
  void dispose() {
    _codeController.dispose();
    _codeFocusNode.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (_isVerifying || _codeController.text.length != 4) {
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _isVerifying = true);
    try {
      await _authController.verifyOTP(
        username: widget.userName,
        phoneNumber: widget.phoneNumber,
        otp: _codeController.text,
      );
    } finally {
      if (mounted) {
        setState(() => _isVerifying = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tablet = AdaptiveLayout.isTablet(MediaQuery.sizeOf(context).width);
    final code = _codeController.text;
    return Scaffold(
      backgroundColor: ColorConstants.kPrimaryColor,
      resizeToAvoidBottomInset: true,
      body: tablet
          ? Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 480),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(34)),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(32),
                  child: _content(code),
                ),
              ),
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                const double heroHeight = 210;
                const double overlap = 30;
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: Stack(
                      children: [
                        Positioned(top: 0, left: 0, right: 0, height: heroHeight, child: _hero(context)),
                        Column(
                          children: [
                            const SizedBox(height: heroHeight - overlap),
                            Container(
                              width: double.infinity,
                              constraints: BoxConstraints(minHeight: constraints.maxHeight - (heroHeight - overlap)),
                              padding: const EdgeInsets.fromLTRB(24, 30, 24, 36),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
                              ),
                              child: _content(code),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _hero(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 210,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [ColorConstants.kSecondaryColor, ColorConstants.kPrimaryColor],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -40,
            top: -30,
            child: Container(
              width: 170,
              height: 170,
              decoration: const BoxDecoration(color: Color(0x1AB6F1A7), shape: BoxShape.circle),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Material(
                    color: const Color(0x26FFFFFF),
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => Get.back(),
                      child: const SizedBox(
                        width: 42,
                        height: 42,
                        child: Icon(HugeIcons.strokeRoundedArrowLeft01, color: Colors.white, size: 20),
                      ),
                    ),
                  ),
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: ColorConstants.kThirdColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(HugeIcons.strokeRoundedSmsCode, size: 28, color: ColorConstants.kPrimaryColor),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _content(String code) {
    final phone = '${_authController.selectedCountryCode.value} ${widget.phoneNumber}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'verify_phone'.tr,
          style: const TextStyle(
            fontFamily: Fonts.gilroy,
            fontSize: 28,
            height: 1.14,
            fontWeight: FontWeight.w800,
            color: ColorConstants.kPrimaryColor,
            letterSpacing: -0.7,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'code_has_been_sent_to'.tr.trim(),
          style: const TextStyle(
            fontFamily: Fonts.gilroy,
            fontSize: 15.5,
            height: 1.45,
            color: ColorConstants.mutedTextColor,
          ),
        ),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: () => Get.back(),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: ColorConstants.kThirdColor.withOpacity(.4),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(HugeIcons.strokeRoundedCall02, size: 16, color: ColorConstants.kPrimaryColor),
                const SizedBox(width: 7),
                Text(
                  phone,
                  style: const TextStyle(
                    fontFamily: Fonts.gilroy,
                    color: ColorConstants.kPrimaryColor,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(HugeIcons.strokeRoundedEdit02, size: 15, color: ColorConstants.kSecondaryColor),
              ],
            ),
          ),
        ),
        const SizedBox(height: 32),
        Stack(
          children: [
            Row(
              children: List.generate(4, (index) {
                final filled = index < code.length;
                final active = index == code.length && !_isVerifying;
                return Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    height: 70,
                    margin: EdgeInsets.only(right: index == 3 ? 0 : 12),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: filled ? ColorConstants.kThirdColor.withOpacity(.4) : ColorConstants.surfaceColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: active || filled ? ColorConstants.kSecondaryColor : Colors.transparent,
                        width: active ? 2 : 1.4,
                      ),
                    ),
                    child: Text(
                      filled ? code[index] : (active ? '|' : ''),
                      style: TextStyle(
                        fontFamily: Fonts.gilroy,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: filled ? ColorConstants.kPrimaryColor : ColorConstants.kSecondaryColor.withOpacity(.5),
                      ),
                    ),
                  ),
                );
              }),
            ),
            Positioned.fill(
              child: TextField(
                controller: _codeController,
                focusNode: _codeFocusNode,
                autofocus: true,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(4),
                ],
                maxLength: 4,
                showCursor: false,
                enableInteractiveSelection: false,
                cursorColor: Colors.transparent,
                style: const TextStyle(color: Colors.transparent),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  counterText: '',
                  contentPadding: EdgeInsets.zero,
                ),
                onChanged: (value) {
                  setState(() {});
                  if (value.length == 4) {
                    HapticFeedback.selectionClick();
                    _verify();
                  }
                },
                onSubmitted: (_) => _verify(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 30),
        SizedBox(
          width: double.infinity,
          height: 58,
          child: FilledButton(
            onPressed: _isVerifying || code.length != 4 ? null : _verify,
            style: FilledButton.styleFrom(
              backgroundColor: ColorConstants.kPrimaryColor,
              disabledBackgroundColor: ColorConstants.kPrimaryColor.withOpacity(.3),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: _isVerifying
                  ? const SizedBox(
                      key: ValueKey('loading'),
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.4, color: ColorConstants.kThirdColor),
                    )
                  : Row(
                      key: const ValueKey('label'),
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'verify'.tr,
                          style: const TextStyle(fontFamily: Fonts.gilroy, fontSize: 17.5, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(width: 10),
                        const Icon(Icons.check_rounded, size: 21, color: ColorConstants.kThirdColor),
                      ],
                    ),
            ),
          ),
        ),
      ],
    );
  }
}
