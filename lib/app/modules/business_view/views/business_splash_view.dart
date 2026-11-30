// ignore_for_file: deprecated_member_use

import 'package:atelyam/app/data/models/business_user_model.dart';
import 'package:atelyam/app/modules/business_view/views/business_nav_view.dart';
import 'package:atelyam/app/product/initialize/firebase_analytics_service.dart';
import 'package:atelyam/app/product/theme/color_constants.dart';
import 'package:atelyam/app/product/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

class BusinessSplashView extends StatefulWidget {
  final GetMyStatusModel businessUser;
  const BusinessSplashView({required this.businessUser, super.key});

  @override
  State<BusinessSplashView> createState() => _BusinessSplashViewState();
}

class _BusinessSplashViewState extends State<BusinessSplashView> with TickerProviderStateMixin {
  static const int _totalMs = 2600;
  static const String _title = 'Atelýam';

  late final AnimationController _intro;
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(vsync: this, duration: const Duration(milliseconds: _totalMs))..forward();
    _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))..repeat(reverse: true);

    // Analytics: splash açıldı
    FirebaseAnalyticsService.instance().logBusinessSplashOpened(
      businessName: widget.businessUser.businessName ?? '',
    );
    FirebaseAnalyticsService.instance().logBusinessScreenView(
      screenName: 'splash',
      businessName: widget.businessUser.businessName ?? '',
    );

    Future.delayed(const Duration(milliseconds: _totalMs), () {
      if (mounted) {
        Get.off(
          () => BusinessNavView(businessUser: widget.businessUser),
          transition: Transition.fadeIn,
          duration: const Duration(milliseconds: 500),
        );
      }
    });
  }

  @override
  void dispose() {
    _intro.dispose();
    _pulse.dispose();
    super.dispose();
  }

  Animation<double> _interval(double begin, double end, [Curve curve = Curves.easeOutCubic]) {
    return CurvedAnimation(parent: _intro, curve: Interval(begin, end, curve: curve));
  }

  @override
  Widget build(BuildContext context) {
    final name = (widget.businessUser.businessName ?? '').trim();
    return Scaffold(
      backgroundColor: ColorConstants.kPrimaryColor,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Arka plan: derin yeşil degrade
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, -0.35),
                radius: 1.1,
                colors: [ColorConstants.kSecondaryColor, ColorConstants.kPrimaryColor],
              ),
            ),
          ),
          // Nefes alan ışık halkaları
          AnimatedBuilder(
            animation: _pulse,
            builder: (context, _) {
              final t = Curves.easeInOut.transform(_pulse.value);
              return Stack(
                children: [
                  Positioned(
                    top: -90 + 20 * t,
                    right: -70,
                    child: _orb(280 + 30 * t, const Color(0x1AB6F1A7)),
                  ),
                  Positioned(
                    bottom: -110 - 16 * t,
                    left: -80,
                    child: _orb(300 - 20 * t, const Color(0x14FFFFFF)),
                  ),
                ],
              );
            },
          ),
          SafeArea(
            child: Column(
              children: [
                const Spacer(flex: 3),
                _logoStage(),
                const SizedBox(height: 28),
                _title_(),
                const SizedBox(height: 10),
                _businessBadge(),
                const Spacer(flex: 2),
                if (name.isNotEmpty) _businessChip(name),
                const SizedBox(height: 30),
                _progress(),
                const SizedBox(height: 28),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _orb(double size, Color color) {
    return Container(width: size, height: size, decoration: BoxDecoration(color: color, shape: BoxShape.circle));
  }

  // Lottie, nabız atan halkalar içinde.
  Widget _logoStage() {
    final scale = Tween<double>(begin: .6, end: 1).animate(_interval(0, .45, Curves.easeOutBack));
    final fade = _interval(0, .3);
    return FadeTransition(
      opacity: fade,
      child: ScaleTransition(
        scale: scale,
        child: SizedBox(
          width: 260,
          height: 260,
          child: Stack(
            alignment: Alignment.center,
            children: [
              AnimatedBuilder(
                animation: _pulse,
                builder: (context, _) {
                  final t = Curves.easeInOut.transform(_pulse.value);
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 250 + 10 * t,
                        height: 250 + 10 * t,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Color.lerp(const Color(0x1AB6F1A7), const Color(0x40B6F1A7), t)!, width: 1.4),
                        ),
                      ),
                      Container(
                        width: 206 + 6 * t,
                        height: 206 + 6 * t,
                        decoration: const BoxDecoration(color: Color(0x1FFFFFFF), shape: BoxShape.circle),
                      ),
                    ],
                  );
                },
              ),
              SizedBox(
                width: 210,
                height: 210,
                child: Lottie.asset('assets/lottie/businessUserLoading.json', fit: BoxFit.contain),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Harf harf yukarıdan kayarak beliren başlık.
  Widget _title_() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(_title.length, (i) {
        final begin = .22 + i * .05;
        final anim = _interval(begin, begin + .22);
        return AnimatedBuilder(
          animation: anim,
          builder: (context, child) => Opacity(
            opacity: anim.value,
            child: Transform.translate(offset: Offset(0, 18 * (1 - anim.value)), child: child),
          ),
          child: Text(
            _title[i],
            style: const TextStyle(
              fontFamily: Fonts.gilroy,
              fontSize: 46,
              height: 1.05,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: -0.5,
            ),
          ),
        );
      }),
    );
  }

  Widget _businessBadge() {
    final anim = _interval(.55, .8);
    return FadeTransition(
      opacity: anim,
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, .5), end: Offset.zero).animate(anim),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: ColorConstants.kThirdColor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Text(
            'BUSINESS',
            style: TextStyle(
              fontFamily: Fonts.gilroy,
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: ColorConstants.kPrimaryColor,
              letterSpacing: 4,
            ),
          ),
        ),
      ),
    );
  }

  Widget _businessChip(String name) {
    final anim = _interval(.62, .88);
    return FadeTransition(
      opacity: anim,
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, .4), end: Offset.zero).animate(anim),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 300),
          padding: const EdgeInsets.fromLTRB(8, 8, 18, 8),
          decoration: BoxDecoration(
            color: const Color(0x1FFFFFFF),
            borderRadius: BorderRadius.circular(40),
            border: Border.all(color: const Color(0x26FFFFFF)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: const BoxDecoration(color: ColorConstants.kThirdColor, shape: BoxShape.circle),
                child: Text(
                  name.characters.first.toUpperCase(),
                  style: const TextStyle(
                    fontFamily: Fonts.gilroy,
                    color: ColorConstants.kPrimaryColor,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: Fonts.gilroy,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Splash süresince dolan ince ilerleme çubuğu.
  Widget _progress() {
    return FadeTransition(
      opacity: _interval(.3, .5),
      child: SizedBox(
        width: 140,
        height: 4,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: AnimatedBuilder(
            animation: _intro,
            builder: (context, _) => LinearProgressIndicator(
              value: Curves.easeInOut.transform(_intro.value),
              backgroundColor: const Color(0x26FFFFFF),
              valueColor: const AlwaysStoppedAnimation(ColorConstants.kThirdColor),
            ),
          ),
        ),
      ),
    );
  }
}
