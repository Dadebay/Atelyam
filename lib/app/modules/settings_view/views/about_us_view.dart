import 'package:atelyam/app/data/service/about_service.dart';
import 'package:atelyam/app/modules/settings_view/components/profile_app_bar.dart';
import 'package:atelyam/app/product/custom_widgets/atelyam_shimmer.dart';
import 'package:atelyam/app/product/empty_states/empty_states.dart';
import 'package:atelyam/app/product/theme/color_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:get/get.dart';

class AboutUsView extends StatelessWidget {
  AboutUsView({super.key});

  final Future<dynamic> _future = AboutService().fetchAboutData();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstants.whiteMainColor,
      appBar: ProfileAppBar(title: 'aboutUs'.tr),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          const _AboutHero(),
          const SizedBox(height: 16),
          FutureBuilder(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const _AboutSkeleton();
              } else if (snapshot.hasError) {
                return EmptyStates().errorData(snapshot.error.toString());
              } else if (snapshot.hasData) {
                return Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(color: ColorConstants.lineColor),
                    boxShadow: const [BoxShadow(color: Color(0x12092104), blurRadius: 16, offset: Offset(0, 6))],
                  ),
                  child: HtmlWidget(
                    snapshot.data!.description as String,
                    textStyle: const TextStyle(
                      fontSize: 15.5,
                      height: 1.55,
                      color: ColorConstants.darkMainColor,
                    ),
                    customStylesBuilder: (element) {
                      if (const {'h1', 'h2', 'h3', 'h4'}.contains(element.localName)) {
                        return {'color': '#092104', 'font-weight': '800'};
                      }
                      if (element.localName == 'a') {
                        return {'color': '#234d1e'};
                      }
                      return null;
                    },
                  ),
                );
              }
              return EmptyStates().noDataAvailablePage(textColor: ColorConstants.kPrimaryColor);
            },
          ),
        ],
      ),
    );
  }
}

/// Logo ve slogan içeren koyu yeşil karşılama kartı.
class _AboutHero extends StatelessWidget {
  const _AboutHero();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 190,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [ColorConstants.kSecondaryColor, ColorConstants.kPrimaryColor],
        ),
        boxShadow: const [BoxShadow(color: Color(0x33092104), blurRadius: 18, offset: Offset(0, 8))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: Stack(
          children: [
            Positioned(
              right: -40,
              top: -40,
              child: Container(
                width: 170,
                height: 170,
                decoration: const BoxDecoration(color: Color(0x1AB6F1A7), shape: BoxShape.circle),
              ),
            ),
            Positioned(
              left: -30,
              bottom: -60,
              child: Container(
                width: 150,
                height: 150,
                decoration: const BoxDecoration(color: Color(0x14FFFFFF), shape: BoxShape.circle),
              ),
            ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 84,
                    height: 84,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: ColorConstants.kThirdColor,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Image.asset('assets/image/logo_black.png', fit: BoxFit.contain),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Atelýam',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AboutSkeleton extends StatelessWidget {
  const _AboutSkeleton();

  @override
  Widget build(BuildContext context) {
    Widget bar(double widthFactor) => FractionallySizedBox(
          widthFactor: widthFactor,
          alignment: Alignment.centerLeft,
          child: SizedBox(
            height: 14,
            child: ClipRRect(borderRadius: BorderRadius.circular(7), child: const AtelyamShimmerBox()),
          ),
        );
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: ColorConstants.lineColor),
      ),
      child: Column(
        children: [
          bar(1),
          const SizedBox(height: 12),
          bar(.92),
          const SizedBox(height: 12),
          bar(.97),
          const SizedBox(height: 12),
          bar(.6),
        ],
      ),
    );
  }
}
