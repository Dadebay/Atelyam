import 'package:atelyam/app/product/custom_widgets/product_tile.dart';
import 'package:atelyam/app/product/theme/color_constants.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Both ends of the category Hero use the same image and crop during flight.
class CategoryHeroImage extends StatefulWidget {
  const CategoryHeroImage({
    required this.categoryId,
    required this.imageUrl,
    this.parallax = false,
    this.borderRadius = const BorderRadius.all(Radius.circular(28)),
    super.key,
  });

  final int categoryId;
  final String? imageUrl;
  final bool parallax;
  final BorderRadius borderRadius;

  @override
  State<CategoryHeroImage> createState() => _CategoryHeroImageState();
}

class _CategoryHeroImageState extends State<CategoryHeroImage> {
  _CategoryParallaxDelegate? _parallaxDelegate;

  Rect get _imageRect {
    final delegate = _parallaxDelegate;
    if (delegate == null || delegate.size.isEmpty) {
      return const Rect.fromLTWH(0, 0, 1, 1);
    }
    final rect = delegate.imageRect;
    return Rect.fromLTWH(
      rect.left / delegate.size.width,
      rect.top / delegate.size.height,
      rect.width / delegate.size.width,
      rect.height / delegate.size.height,
    );
  }

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final scrollable = Scrollable.maybeOf(context, axis: Axis.vertical);
    Widget image = _CategoryImage(imageUrl: widget.imageUrl);
    _parallaxDelegate = null;
    if (widget.parallax && !reducedMotion && scrollable != null) {
      final delegate = _CategoryParallaxDelegate(
        scrollable: scrollable,
        itemContext: context,
      );
      _parallaxDelegate = delegate;
      image = Flow(delegate: delegate, children: [image]);
    }

    return HeroMode(
      enabled: !reducedMotion,
      child: Hero(
        tag: 'category-image-${widget.categoryId}',
        curve: Curves.easeInOutCubic,
        reverseCurve: Curves.easeInOutCubic,
        createRectTween: (begin, end) => RectTween(begin: begin, end: end),
        flightShuttleBuilder: _buildFlight,
        child: ClipRRect(borderRadius: widget.borderRadius, child: image),
      ),
    );
  }
}

Widget _buildFlight(
  BuildContext context,
  Animation<double> animation,
  HeroFlightDirection direction,
  BuildContext fromContext,
  BuildContext toContext,
) {
  final from = fromContext.findAncestorStateOfType<_CategoryHeroImageState>()!;
  final to = toContext.findAncestorStateOfType<_CategoryHeroImageState>()!;
  // Freeze the painted crop before either endpoint is hidden by Hero.
  final fromRect = from._imageRect;
  final toRect = to._imageRect;
  final fromRadius = from.widget.borderRadius;
  final toRadius = to.widget.borderRadius;

  return AnimatedBuilder(
    animation: animation,
    child: _CategoryImage(imageUrl: from.widget.imageUrl),
    builder: (context, child) {
      final progress = direction == HeroFlightDirection.push
          ? animation.value
          : 1 - animation.value;
      final crop = Rect.lerp(fromRect, toRect, progress)!;
      return ClipRRect(
        key: const ValueKey('category-hero-flight'),
        borderRadius: BorderRadius.lerp(fromRadius, toRadius, progress)!,
        child: LayoutBuilder(
          builder: (context, constraints) => Stack(
            children: [
              Positioned(
                left: crop.left * constraints.maxWidth,
                top: crop.top * constraints.maxHeight,
                width: crop.width * constraints.maxWidth,
                height: crop.height * constraints.maxHeight,
                child: child!,
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _CategoryImage extends StatelessWidget {
  const _CategoryImage({required this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: ColorConstants.kSecondaryColor,
        child: imageUrl == null
            ? const ImagePlaceholder(failed: true)
            : CachedNetworkImage(
                imageUrl: imageUrl!,
                fit: BoxFit.cover,
                fadeInDuration: Duration.zero,
                fadeOutDuration: Duration.zero,
                placeholder: (_, __) => const ImagePlaceholder(),
                errorWidget: (_, __, ___) =>
                    const ImagePlaceholder(failed: true),
              ),
      );
}

class _CategoryParallaxDelegate extends FlowDelegate {
  _CategoryParallaxDelegate({
    required this.scrollable,
    required this.itemContext,
  }) : super(repaint: scrollable.position);

  final ScrollableState scrollable;
  final BuildContext itemContext;
  Size size = Size.zero;
  Rect imageRect = Rect.zero;

  @override
  BoxConstraints getConstraintsForChild(int i, BoxConstraints constraints) =>
      BoxConstraints.tightFor(
        width: constraints.maxWidth,
        height: constraints.maxHeight + 56,
      );

  @override
  void paintChildren(FlowPaintingContext context) {
    final scrollableBox = scrollable.context.findRenderObject();
    final itemBox = itemContext.findRenderObject();
    var fraction = 0.5;
    if (scrollableBox is RenderBox &&
        itemBox is RenderBox &&
        scrollableBox.attached &&
        itemBox.attached &&
        scrollable.position.hasViewportDimension &&
        scrollable.position.viewportDimension > 0) {
      final viewportTop = scrollableBox.localToGlobal(Offset.zero).dy;
      final itemCenter =
          itemBox.localToGlobal(itemBox.size.center(Offset.zero)).dy;
      fraction =
          ((itemCenter - viewportTop) / scrollable.position.viewportDimension)
              .clamp(0.0, 1.0);
    }

    size = context.size;
    final imageSize = context.getChildSize(0)!;
    final top = -(imageSize.height - size.height) * fraction;
    imageRect = Offset(0, top) & imageSize;
    context.paintChild(
      0,
      transform: Transform.translate(offset: Offset(0, top)).transform,
    );
  }

  @override
  bool shouldRepaint(_CategoryParallaxDelegate oldDelegate) =>
      scrollable != oldDelegate.scrollable ||
      itemContext != oldDelegate.itemContext;
}
