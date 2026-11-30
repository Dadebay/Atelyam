// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'dart:math';

import 'package:flutter/scheduler.dart';

import 'package:atelyam/app/data/service/auth_service.dart';
import 'package:atelyam/app/modules/auth_view/components/connection_check_card.dart';
import 'package:atelyam/app/modules/auth_view/controllers/auth_controller.dart';
import 'package:atelyam/app/modules/home_view/controllers/business_category_controller.dart';
import 'package:atelyam/app/product/theme/color_constants.dart';
import 'package:atelyam/app/product/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get.dart';

class ConnectionCheckView extends StatefulWidget {
  @override
  State<ConnectionCheckView> createState() => _ConnectionCheckViewState();
}

class _ConnectionCheckViewState extends State<ConnectionCheckView> with SingleTickerProviderStateMixin {
  final AuthController authController = Get.find<AuthController>();
  final BusinessCategoryController businessCategoryController = Get.put(BusinessCategoryController());
  late List<int> extendedItemList;
  final int itemCount = 29;
  final int loopMultiplier = 30;
  List<String> loadingMessages = ['brandingTitle1', 'brandingTitle2', 'brandingTitle3', 'brandingTitle4', 'brandingTitle5', 'brandingTitle6', 'brandingTitle7', 'brandingTitle8'];
  final ScrollController _scrollController = ScrollController();
  Ticker? _ticker;
  bool _isPreparingGrid = false;
  bool _isGridReady = false;
  int _messageIndex = 0;
  Timer? _messageTimer;

  @override
  void dispose() {
    _ticker?.dispose();
    _messageTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    SignInService().checkConnection();
    _messageIndex = Random().nextInt(loadingMessages.length);
    _messageTimer = Timer.periodic(const Duration(milliseconds: 2400), (_) {
      if (mounted) {
        setState(() => _messageIndex = (_messageIndex + 1) % loadingMessages.length);
      }
    });
    // authController.fetchIpAddress();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isPreparingGrid && !_isGridReady) {
      _prepareGrid();
    }
  }

  Future<void> _prepareGrid() async {
    _isPreparingGrid = true;
    _generateExtendedItems();
    await _precacheImages();
    if (!mounted) return;
    setState(() {
      _isGridReady = true;
    });
    startAutoScroll();
  }

  void _generateExtendedItems() {
    final random = Random();
    final startIndex = random.nextInt(itemCount);
    extendedItemList = List.generate(
      itemCount * loopMultiplier,
      (index) => (index + startIndex) % itemCount + 1,
    );
  }

  Future<void> _precacheImages() async {
    final futures = <Future<void>>[];
    for (int i = 1; i <= itemCount; i++) {
      futures.add(precacheImage(AssetImage('assets/image/fasonlar/$i.webp'), context));
    }
    await Future.wait(futures);
  }

  void startAutoScroll() {
    // 1.5 px/frame @ 60 fps ≈ 90 px/s — smooth vsync-synced scroll
    const double scrollSpeed = 1.5;
    _ticker?.dispose();
    _ticker = createTicker((_) {
      if (!_scrollController.hasClients) return;
      final maxExtent = _scrollController.position.maxScrollExtent;
      if (maxExtent <= 0) return;
      var nextOffset = _scrollController.offset + scrollSpeed;
      if (nextOffset >= maxExtent - 200) {
        nextOffset = maxExtent * 0.2;
      }
      _scrollController.jumpTo(nextOffset);
    });
    _ticker!.start();
  }

  Positioned gridView() {
    return Positioned.fill(
      child: MasonryGridView.builder(
        controller: _scrollController,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverSimpleGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
        ),
        itemCount: extendedItemList.length,
        mainAxisSpacing: 8.0,
        crossAxisSpacing: 8.0,
        addAutomaticKeepAlives: false,
        addRepaintBoundaries: true,
        cacheExtent: 1000,
        itemBuilder: (context, index) {
          return ConnectionCheckImageCard(
            image: 'assets/image/fasonlar/${extendedItemList[index]}.webp',
          );
        },
      ),
    );
  }

  Positioned gridLoadingPlaceholder() {
    return const Positioned.fill(
      child: ColoredBox(
        color: Colors.white,
        child: SizedBox.expand(),
      ),
    );
  }

  Positioned bottomTextShow() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.fromLTRB(28, 90, 28, MediaQuery.paddingOf(context).bottom + 26),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [
              Colors.white,
              Colors.white.withOpacity(0.94),
              Colors.white.withOpacity(0.0),
            ],
            stops: const [0, .55, 1],
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 450),
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(begin: const Offset(0, .35), end: Offset.zero).animate(animation),
                  child: child,
                ),
              ),
              child: Text(
                loadingMessages[_messageIndex].tr,
                key: ValueKey(_messageIndex),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: ColorConstants.kPrimaryColor,
                  fontSize: 19,
                  height: 1.3,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
            ),
            const SizedBox(height: 20),
            const _LoadingDots(),
          ],
        ),
      ),
    );
  }

  Positioned topBrand() {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.fromLTRB(0, MediaQuery.paddingOf(context).top + 18, 0, 70),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white,
              Colors.white.withOpacity(0.94),
              Colors.white.withOpacity(0.0),
            ],
            stops: const [0, .6, 1],
          ),
        ),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeOutCubic,
          builder: (context, t, child) => Opacity(
            opacity: t,
            child: Transform.translate(offset: Offset(0, -16 * (1 - t)), child: child),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 46,
                height: 46,
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: ColorConstants.kPrimaryColor,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [BoxShadow(color: Color(0x40092104), blurRadius: 14, offset: Offset(0, 6))],
                ),
                child: Image.asset(Assets.logoWhite, fit: BoxFit.contain),
              ),
              const SizedBox(width: 12),
              Text(
                Assets.appName,
                style: const TextStyle(
                  color: ColorConstants.kPrimaryColor,
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Positioned.fill(
            child: AnimatedOpacity(
              opacity: _isGridReady ? 1 : 0,
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOut,
              child: _isGridReady ? Stack(children: [gridView()]) : const SizedBox.expand(),
            ),
          ),
          topBrand(),
          bottomTextShow(),
        ],
      ),
    );
  }
}

/// Üç noktanın sırayla büyüyüp küçüldüğü yükleme göstergesi.
class _LoadingDots extends StatefulWidget {
  const _LoadingDots();

  @override
  State<_LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<_LoadingDots> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(3, (i) {
          final phase = (_controller.value - i * .18) % 1.0;
          final t = (sin(phase * 2 * pi - pi / 2) + 1) / 2;
          return Container(
            width: 8 + 4 * t,
            height: 8 + 4 * t,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: Color.lerp(ColorConstants.kThirdColor, ColorConstants.kSecondaryColor, t),
              shape: BoxShape.circle,
            ),
          );
        }),
      ),
    );
  }
}
