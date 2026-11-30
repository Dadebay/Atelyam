// ignore_for_file: deprecated_member_use

import 'package:atelyam/app/product/custom_widgets/index.dart';
import 'package:atelyam/app/utils/adaptive_layout.dart';
import 'package:hugeicons/hugeicons.dart';

/// Giriş / kayıt ekranı: üstte marka alanı, altta içerik yüksekliğinde beyaz form.
class AuthView extends StatefulWidget {
  const AuthView({super.key});

  @override
  State<AuthView> createState() => _AuthViewState();
}

class _AuthViewState extends State<AuthView>
    with SingleTickerProviderStateMixin {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final FocusNode _nameFocusNode = FocusNode();
  final FocusNode _phoneFocusNode = FocusNode();
  final AuthController _authController = Get.find<AuthController>();
  static const _modeDuration = Duration(milliseconds: 220);
  late final AnimationController _modeController;
  late final Animation<double> _modeAnimation;

  bool _isSignUp = false;
  bool _isSubmitting = false;
  static const String _countryCode = '+993';
  static const int _maxPhoneLength = 8;
  String? _nameError;
  String? _phoneError;

  @override
  void initState() {
    super.initState();
    _modeController = AnimationController(vsync: this, duration: _modeDuration);
    _modeAnimation = _modeController.drive(
      CurveTween(curve: Curves.easeInOutCubic),
    );
    _authController.setCountry(code: _countryCode, maxLength: _maxPhoneLength);
  }

  @override
  void dispose() {
    _modeController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _nameFocusNode.dispose();
    _phoneFocusNode.dispose();
    super.dispose();
  }

  void _setMode(bool isSignUp) {
    if (_isSignUp == isSignUp) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() {
      _isSignUp = isSignUp;
      _nameError = null;
      _phoneError = null;
    });
    if (MediaQuery.disableAnimationsOf(context)) {
      _modeController.value = isSignUp ? 1 : 0;
    } else if (isSignUp) {
      _modeController.forward();
    } else {
      _modeController.reverse();
    }
  }

  Future<void> _submit() async {
    if (_isSubmitting) {
      return;
    }
    final phone = _phoneController.text.trim();
    final name = _nameController.text.trim();
    String? nameError;
    String? phoneError;
    if (_isSignUp && name.isEmpty) {
      nameError = 'errorEmpty'.tr;
    }
    if (phone.length != _maxPhoneLength) {
      phoneError = 'errorPhoneCount'.tr;
    }
    if (nameError != null || phoneError != null) {
      setState(() {
        _nameError = nameError;
        _phoneError = phoneError;
      });
      (nameError != null ? _nameFocusNode : _phoneFocusNode).requestFocus();
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _isSubmitting = true);
    try {
      await _authController.handleAuthAction(
        phoneController: phone,
        usernameController: name,
        isSignUp: _isSignUp,
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tablet = AdaptiveLayout.isTablet(MediaQuery.sizeOf(context).width);
    return Scaffold(
      backgroundColor: ColorConstants.kPrimaryColor,
      resizeToAvoidBottomInset: true,
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusScope.of(context).unfocus(),
        child: tablet
            ? Row(
                children: [
                  Expanded(flex: 5, child: _hero(context, tablet: true)),
                  Expanded(
                    flex: 6,
                    child: ColoredBox(
                      color: Colors.white,
                      child: Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(40),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 460),
                            child: _form(),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              )
            : CustomScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Column(
                      children: [
                        Expanded(
                          child: _hero(context, tablet: false),
                        ),
                        Container(
                          key: const ValueKey('auth-form-panel'),
                          width: double.infinity,
                          padding: EdgeInsets.fromLTRB(
                            24,
                            22,
                            24,
                            24 + MediaQuery.paddingOf(context).bottom,
                          ),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            borderRadius:
                                BorderRadius.vertical(top: Radius.circular(34)),
                          ),
                          child: _form(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  // ─── Marka alanı ──────────────────────────────────────────────────────────
  Widget _hero(BuildContext context, {required bool tablet}) {
    return Container(
      width: double.infinity,
      height: tablet ? double.infinity : 250,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            ColorConstants.kSecondaryColor,
            ColorConstants.kPrimaryColor,
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              Assets.authHeaderImage,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              excludeFromSemantics: true,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          ),
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0, 0.45, 1],
                  colors: [
                    Color(0x33234D1E),
                    Color(0x55234D1E),
                    Color(0xF2092104),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                tablet ? 48 : 20,
                10,
                20,
                tablet ? 48 : 24,
              ),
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
                        child: Icon(
                          HugeIcons.strokeRoundedArrowLeft01,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        width: tablet ? 78 : 64,
                        height: tablet ? 78 : 64,
                        padding: const EdgeInsets.all(13),
                        decoration: BoxDecoration(
                          color: ColorConstants.kThirdColor,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.asset(
                            Assets.logoBlack,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          Assets.appName,
                          style: TextStyle(
                            fontFamily: Fonts.gilroy,
                            fontSize: tablet ? 46 : 36,
                            height: 1.05,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: -1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Form ─────────────────────────────────────────────────────────────────
  Widget _form() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _segmented(),
        const SizedBox(height: 18),
        AnimatedSize(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : _modeDuration,
          curve: Curves.easeInOutCubic,
          alignment: Alignment.topLeft,
          child: Column(
            key: ValueKey(_isSignUp),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _isSignUp ? 'register'.tr : 'login'.tr,
                style: const TextStyle(
                  fontFamily: Fonts.gilroy,
                  color: ColorConstants.kPrimaryColor,
                  fontSize: 30,
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _isSignUp ? 'authSignupIntro'.tr : 'authLoginIntro'.tr,
                style: const TextStyle(
                  fontFamily: Fonts.gilroy,
                  color: ColorConstants.mutedTextColor,
                  fontSize: 15.5,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _nameSection(),
        _label('phone_number'.tr),
        TextField(
          controller: _phoneController,
          focusNode: _phoneFocusNode,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.telephoneNumberNational],
          onSubmitted: (_) => _submit(),
          onChanged: (_) {
            if (_phoneError != null) {
              setState(() => _phoneError = null);
            }
          },
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(_maxPhoneLength),
          ],
          style: _fieldTextStyle,
          decoration: _decoration(
            hint: '65 656565',
            hasError: _phoneError != null,
            prefix: Padding(
              padding: const EdgeInsets.only(left: 14, right: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('🇹🇲', style: TextStyle(fontSize: 20)),
                  const SizedBox(width: 6),
                  const Text(
                    _countryCode,
                    style: TextStyle(
                      color: ColorConstants.kPrimaryColor,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    width: 1,
                    height: 24,
                    color: ColorConstants.lineColor,
                  ),
                  const SizedBox(width: 4),
                ],
              ),
            ),
          ),
        ),
        _error(_phoneError),
        const SizedBox(height: 20),
        _submitButton(),
      ],
    );
  }

  Widget _nameSection() {
    return AnimatedBuilder(
      animation: _modeController,
      builder: (context, child) {
        if (!_isSignUp && _modeController.isDismissed) {
          return const SizedBox.shrink();
        }
        return IgnorePointer(
          ignoring: !_isSignUp,
          child: ExcludeFocus(
            excluding: !_isSignUp,
            child: SizeTransition(
              sizeFactor: _modeAnimation,
              axisAlignment: -1,
              child: FadeTransition(opacity: _modeAnimation, child: child),
            ),
          ),
        );
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label('name'.tr),
          TextField(
            controller: _nameController,
            focusNode: _nameFocusNode,
            autofillHints: const [AutofillHints.name],
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            onSubmitted: (_) => _phoneFocusNode.requestFocus(),
            onChanged: (_) {
              if (_nameError != null) {
                setState(() => _nameError = null);
              }
            },
            style: _fieldTextStyle,
            decoration: _decoration(
              hint: 'name'.tr,
              icon: HugeIcons.strokeRoundedUser,
              hasError: _nameError != null,
            ),
          ),
          _error(_nameError),
          const SizedBox(height: 18),
        ],
      ),
    );
  }

  Widget _segmented() {
    return DefaultTabController(
      length: 2,
      initialIndex: _isSignUp ? 1 : 0,
      animationDuration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : _modeDuration,
      child: Material(
        color: ColorConstants.surfaceColor,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: TabBar(
          onTap: (index) => _setMode(index == 1),
          dividerColor: Colors.transparent,
          labelColor: ColorConstants.kPrimaryColor,
          unselectedLabelColor: ColorConstants.mutedTextColor,
          labelStyle: const TextStyle(
            fontFamily: Fonts.gilroy,
            fontSize: 15.5,
            fontWeight: FontWeight.w800,
          ),
          unselectedLabelStyle: const TextStyle(
            fontFamily: Fonts.gilroy,
            fontSize: 15.5,
            fontWeight: FontWeight.w600,
          ),
          indicatorSize: TabBarIndicatorSize.tab,
          indicatorPadding: const EdgeInsets.all(4),
          indicator: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: const [
              BoxShadow(
                color: Color(0x14000000),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          tabs: [Tab(text: 'login'.tr), Tab(text: 'register'.tr)],
        ),
      ),
    );
  }

  Widget _submitButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: _isSubmitting ? null : _submit,
        style: FilledButton.styleFrom(
          backgroundColor: ColorConstants.kPrimaryColor,
          disabledBackgroundColor: ColorConstants.kPrimaryColor.withOpacity(.6),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: _isSubmitting
              ? const SizedBox(
                  key: ValueKey('loading'),
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: ColorConstants.kThirdColor,
                  ),
                )
              : Row(
                  key: const ValueKey('label'),
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _isSignUp ? 'register'.tr : 'login'.tr,
                      style: const TextStyle(
                        fontFamily: Fonts.gilroy,
                        fontSize: 17.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      size: 20,
                      color: ColorConstants.kThirdColor,
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  // ─── Yardımcılar ──────────────────────────────────────────────────────────
  static const TextStyle _fieldTextStyle = TextStyle(
    fontFamily: Fonts.gilroy,
    fontSize: 16.5,
    fontWeight: FontWeight.w700,
    color: ColorConstants.darkMainColor,
  );

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 2),
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: Fonts.gilroy,
          fontSize: 13.5,
          fontWeight: FontWeight.w700,
          color: ColorConstants.darkMainColor,
        ),
      ),
    );
  }

  Widget _error(String? message) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 160),
      alignment: Alignment.topLeft,
      child: message == null
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.only(top: 7, left: 4),
              child: Row(
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    size: 15,
                    color: ColorConstants.redColor,
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      message,
                      style: const TextStyle(
                        color: ColorConstants.redColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  InputDecoration _decoration({
    required String hint,
    Widget? prefix,
    IconData? icon,
    bool hasError = false,
  }) {
    OutlineInputBorder border(Color color, [double width = 1.2]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: color, width: width),
        );
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: Color(0xFFA3A99F),
        fontWeight: FontWeight.w500,
        fontSize: 16,
      ),
      filled: true,
      fillColor: ColorConstants.surfaceColor,
      prefixIcon: prefix ??
          (icon == null
              ? null
              : Icon(icon, size: 21, color: ColorConstants.mutedTextColor)),
      prefixIconConstraints: const BoxConstraints(minWidth: 48),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: border(Colors.transparent),
      enabledBorder:
          border(hasError ? ColorConstants.redColor : Colors.transparent),
      focusedBorder: border(
        hasError ? ColorConstants.redColor : ColorConstants.kSecondaryColor,
        1.8,
      ),
    );
  }
}
