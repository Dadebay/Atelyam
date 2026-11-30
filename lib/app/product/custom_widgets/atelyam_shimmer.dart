import 'package:atelyam/app/product/theme/color_constants.dart';
import 'package:atelyam/app/product/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// Görsel yüklenirken gösterilen yer tutucu: uygulamanın adı soluk gri renkte,
/// üzerinden parlak bir ışık geçerek. Boş gri kutu yerine marka görünür.
///
/// Yazı boyutu kutunun kısa kenarına göre ayarlanır. Küçük kutularda (avatar,
/// küçük resim) yazı sığmaz; orada yalnız düz zemin çizilir ve ek animasyon
/// çalıştırılmaz.
class AtelyamShimmerBox extends StatelessWidget {
  const AtelyamShimmerBox({super.key, this.radius = 0});

  final double radius;

  /// Bundan küçük kutularda yazı gösterilmez.
  static const double _minSideForWordmark = 72;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final shortest = constraints.biggest.shortestSide;
        // Sınırsız alan verilirse makul bir boyut varsay.
        final side = shortest.isFinite ? shortest : 160.0;
        final showWordmark = side >= _minSideForWordmark;

        return DecoratedBox(
          decoration: BoxDecoration(
            color: ColorConstants.surfaceColor,
            borderRadius: radius == 0 ? null : BorderRadius.circular(radius),
          ),
          child: showWordmark
              ? Center(
                  child: RepaintBoundary(
                    child: AtelyamShimmerText(size: (side * 0.17).clamp(14.0, 26.0)),
                  ),
                )
              : const SizedBox.expand(),
        );
      },
    );
  }
}

/// Işık süpürmeli marka yazısı. Kendi zemini olmayan yer tutucular için.
class AtelyamShimmerText extends StatelessWidget {
  const AtelyamShimmerText({super.key, this.size = 18});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFFC3C9BE),
      highlightColor: Colors.white,
      period: const Duration(milliseconds: 1400),
      child: Text(
        Assets.appName,
        maxLines: 1,
        softWrap: false,
        style: TextStyle(
          fontFamily: Fonts.gilroy,
          fontSize: size,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
          // Shimmer bu rengin üstüne boyar; yalnız opak olması yeterli.
          color: Colors.white,
        ),
      ),
    );
  }
}
