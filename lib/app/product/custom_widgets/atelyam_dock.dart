import 'dart:math' as math;

import 'package:atelyam/app/product/theme/color_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:iconly/iconly.dart';

// Sacakly food-delivery dock'undan uyarlanmıştır: yüzen kapsül, yaylı seçim
// göstergesi, sekme başına ikon animasyonu ve yanda yuvarlak profil düğmesi.

const Color _pillColor = ColorConstants.kPrimaryColor;
const Color _onPill = Colors.white;
const Color _idleInk = Color(0xFF3F4A3C);
const Color _dockBorder = Color(0xFFE9EEE7);

/// Seçili kapsül ve profil düğmesi için hafif yeşil geçiş (düz renkten daha derin görünür).
const LinearGradient _pillGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF2E6A27), ColorConstants.kPrimaryColor],
);

/// Seçili öğenin altındaki yumuşak yeşil parıltı.
const Color _pillGlow = Color(0x40234D1E);

/// Alt gezinme çubuğu: 3 sekme kapsülün içinde, 4. sekme (profil) yanda.
///
/// [selectedIndex] 0-2 kapsüldeki sekmeler, 3 profildir.
class AtelyamDock extends StatefulWidget {
  const AtelyamDock({
    required this.selectedIndex,
    required this.onTabSelected,
    required this.labels,
    super.key,
  }) : assert(labels.length == 4);

  final int selectedIndex;
  final ValueChanged<int> onTabSelected;

  /// Sırayla: ana sayfa, keşfet, kategoriler, profil.
  final List<String> labels;

  @override
  State<AtelyamDock> createState() => _AtelyamDockState();
}

class _AtelyamDockState extends State<AtelyamDock> {
  late int _lastTabIndex = widget.selectedIndex.clamp(0, 2);

  @override
  void didUpdateWidget(AtelyamDock oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedIndex >= 0 && widget.selectedIndex <= 2) {
      _lastTabIndex = widget.selectedIndex;
    }
  }

  void _select(int index) {
    if (index != widget.selectedIndex) {
      HapticFeedback.selectionClick();
    }
    widget.onTabSelected(index);
  }

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final inPill = widget.selectedIndex < 3;

    // Dock kendi katmanında çizilir: animasyon her karede arkadaki sayfaları
    // yeniden çizmeye zorlamasın.
    return RepaintBoundary(
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
          child: Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 68,
                  child: Stack(
                    children: [
                      // Gölgeli statik zemin ayrı katmanda: bulanık gölge her karede yeniden çizilmez.
                      const Positioned.fill(child: RepaintBoundary(child: _DockBackground())),
                      Padding(
                        padding: const EdgeInsets.all(4),
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: IgnorePointer(
                                child: AnimatedOpacity(
                                  opacity: inPill ? 1 : 0,
                                  duration: reducedMotion ? Duration.zero : const Duration(milliseconds: 160),
                                  child: AnimatedScale(
                                    scale: inPill ? 1 : 0.86,
                                    duration: reducedMotion ? Duration.zero : const Duration(milliseconds: 220),
                                    curve: Curves.easeOutCubic,
                                    child: _SpringIndicator(index: _lastTabIndex, reducedMotion: reducedMotion),
                                  ),
                                ),
                              ),
                            ),
                            Row(
                              children: [
                                _DockTab(
                                  label: widget.labels[0],
                                  outlineIcon: IconlyLight.home,
                                  filledIcon: IconlyBold.home,
                                  motion: _TabMotion.home,
                                  selected: widget.selectedIndex == 0,
                                  onTap: () => _select(0),
                                ),
                                _DockTab(
                                  label: widget.labels[1],
                                  outlineIcon: IconlyLight.discovery,
                                  filledIcon: IconlyBold.discovery,
                                  motion: _TabMotion.compass,
                                  selected: widget.selectedIndex == 1,
                                  onTap: () => _select(1),
                                ),
                                _DockTab(
                                  label: widget.labels[2],
                                  outlineIcon: IconlyLight.category,
                                  filledIcon: IconlyBold.category,
                                  motion: _TabMotion.grid,
                                  selected: widget.selectedIndex == 2,
                                  onTap: () => _select(2),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Semantics(
                button: true,
                selected: widget.selectedIndex == 3,
                label: widget.labels[3],
                child: Tooltip(
                  message: widget.labels[3],
                  child: _ProfileButton(
                    selected: widget.selectedIndex == 3,
                    reducedMotion: reducedMotion,
                    onTap: () => _select(3),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kapsülün beyaz, kenarlıklı ve gölgeli zemini. Hiç değişmez.
class _DockBackground extends StatelessWidget {
  const _DockBackground();

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xF8FFFFFF),
          borderRadius: BorderRadius.circular(38),
          border: Border.all(color: _dockBorder),
          boxShadow: const [
            BoxShadow(color: Color(0x1A092104), blurRadius: 28, offset: Offset(0, 10)),
            BoxShadow(color: Color(0x0F000000), blurRadius: 6, offset: Offset(0, 1)),
          ],
        ),
      );
}

/// Yuvarlak profil düğmesi. Seçilince beyaz olur ve ikondaki kafa sağa sola bakar.
class _ProfileButton extends StatelessWidget {
  const _ProfileButton({required this.selected, required this.reducedMotion, required this.onTap});

  final bool selected;
  final bool reducedMotion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final duration = reducedMotion ? Duration.zero : const Duration(milliseconds: 260);

    return AnimatedContainer(
      duration: duration,
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? Colors.white : null,
        gradient: selected ? null : _pillGradient,
        border: selected ? Border.all(color: const Color(0xFFD5DDD3)) : Border.all(color: const Color(0x1FFFFFFF)),
        boxShadow: [
          BoxShadow(
            color: selected ? const Color(0x1F000000) : _pillGlow,
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: _PressScale(
          builder: (onHighlightChanged, scale) => InkWell(
            customBorder: const CircleBorder(),
            splashFactory: NoSplash.splashFactory,
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
            hoverColor: Colors.transparent,
            overlayColor: const WidgetStatePropertyAll(Colors.transparent),
            onTap: onTap,
            onHighlightChanged: onHighlightChanged,
            child: AnimatedScale(
              scale: scale,
              duration: reducedMotion ? Duration.zero : const Duration(milliseconds: 120),
              curve: Curves.easeOut,
              child: SizedBox(
                width: 64,
                height: 64,
                child: Center(
                  child: AnimatedSwitcher(
                    duration: duration,
                    switchInCurve: Curves.easeOutBack,
                    switchOutCurve: Curves.easeIn,
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: ScaleTransition(
                        scale: Tween<double>(begin: 0.7, end: 1).animate(animation),
                        child: child,
                      ),
                    ),
                    child: selected
                        ? _LookingUserIcon(key: const ValueKey('profile-filled'), animate: !reducedMotion)
                        : const Icon(IconlyLight.profile, key: ValueKey('profile-outline'), color: Colors.white, size: 25),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Dolu kullanıcı ikonu: görününce kafa bir kez sola, sağa bakıp ortaya döner.
/// İkon, kafa ile omuzlar arasındaki boşluktan ikiye bölünür; yalnız kafa döner.
class _LookingUserIcon extends StatefulWidget {
  const _LookingUserIcon({required this.animate, super.key});

  final bool animate;

  @override
  State<_LookingUserIcon> createState() => _LookingUserIconState();
}

class _LookingUserIconState extends State<_LookingUserIcon> with SingleTickerProviderStateMixin {
  static const _size = 25.0;

  /// Kafa ile omuzlar arasındaki boşluğun ikon kutusundaki oranı.
  static const _split = 0.57;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1700),
  );

  /// -1 sola, 1 sağa bakış. sin(2πu)·sin(πu) iki uçta hızı sıfırlanan tek bir
  /// akıcı salınımdır; keyframe gibi bir noktada durup kalmaz.
  double _look(double value) {
    final u = ((value - 0.12) / 0.88).clamp(0.0, 1.0);
    return -math.sin(2 * math.pi * u) * math.sin(math.pi * u) / 0.7698;
  }

  @override
  void initState() {
    super.initState();
    if (widget.animate) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const glyph = Icon(IconlyBold.profile, color: _pillColor, size: _size);
    return SizedBox(
      width: _size,
      height: _size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final look = _look(_controller.value);
          final shoulders = Transform.translate(
            offset: Offset(-look * 0.5, 0),
            child: const ClipRect(clipper: _BandClipper(_split, 1), child: glyph),
          );
          final head = Transform(
            alignment: const Alignment(0, -0.45),
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.006)
              ..translateByDouble(look * 1.8, look.abs() * 0.4, 0, 1)
              ..rotateY(look * 0.6)
              ..rotateZ(look * 0.07),
            child: const ClipRect(clipper: _BandClipper(0, _split), child: glyph),
          );
          return Stack(clipBehavior: Clip.none, children: [shoulders, head]);
        },
      ),
    );
  }
}

/// Çocuğun yüksekliğinin verilen oranları arasındaki yatay şeride kırpar.
class _BandClipper extends CustomClipper<Rect> {
  const _BandClipper(this.top, this.bottom);

  final double top;
  final double bottom;

  @override
  Rect getClip(Size size) => Rect.fromLTRB(-size.width, size.height * top, size.width * 2, size.height * bottom);

  @override
  bool shouldReclip(_BandClipper oldClipper) => oldClipper.top != top || oldClipper.bottom != bottom;
}

/// Yay fiziğiyle hareket eden seçim kapsülü. Hızlandıkça uzar ve incelir,
/// böylece kutu kaymak yerine akışkan bir damla gibi yerine oturur.
class _SpringIndicator extends StatefulWidget {
  const _SpringIndicator({required this.index, required this.reducedMotion});

  final int index;
  final bool reducedMotion;

  @override
  State<_SpringIndicator> createState() => _SpringIndicatorState();
}

class _SpringIndicatorState extends State<_SpringIndicator> with SingleTickerProviderStateMixin {
  static const _tabCount = 3;
  static const _spring = SpringDescription(mass: 1, stiffness: 380, damping: 25);
  static const _stretchPerSpeed = 0.055;
  static const _maxStretch = 0.45;

  late final AnimationController _controller = AnimationController.unbounded(
    vsync: this,
    value: widget.index.toDouble(),
  );

  @override
  void didUpdateWidget(_SpringIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index == widget.index) {
      return;
    }
    final target = widget.index.toDouble();
    if (widget.reducedMotion) {
      _controller.stop();
      _controller.value = target;
      return;
    }
    // Mevcut hızı taşımak, hızlı ikinci dokunuşu pürüzsüz yapar.
    _controller.animateWith(SpringSimulation(_spring, _controller.value, target, _controller.velocity));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final speed = _controller.velocity.abs();
          final stretch = (speed * _stretchPerSpeed).clamp(0.0, _maxStretch);
          final width = 1 + stretch;
          final center = _controller.value + 0.5;
          final left = (center - width / 2).clamp(0.0, _tabCount - width);
          final factor = width / _tabCount;
          final free = 1 - factor;
          return Align(
            alignment: Alignment(free <= 0 ? 0 : left / _tabCount / free * 2 - 1, 0),
            child: FractionallySizedBox(widthFactor: factor, heightFactor: 1 - stretch * 0.28, child: child),
          );
        },
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: _pillGradient,
            borderRadius: BorderRadius.circular(34),
            border: Border.all(color: const Color(0x1FFFFFFF)),
            boxShadow: const [BoxShadow(color: _pillGlow, blurRadius: 12, offset: Offset(0, 4))],
          ),
        ),
      );
}

/// Basılı tutulunca çocuğun parmağın altında hafifçe küçülmesini sağlar.
class _PressScale extends StatefulWidget {
  const _PressScale({required this.builder});

  final Widget Function(ValueChanged<bool> onHighlightChanged, double scale) builder;

  @override
  State<_PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<_PressScale> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) => widget.builder((pressed) => setState(() => _pressed = pressed), _pressed ? 0.9 : 1);
}

/// Sekme seçilince dolu ikonun oynattığı sahne.
enum _TabMotion { home, compass, grid }

class _DockTab extends StatefulWidget {
  const _DockTab({
    required this.label,
    required this.outlineIcon,
    required this.filledIcon,
    required this.motion,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData outlineIcon;
  final IconData filledIcon;
  final _TabMotion motion;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_DockTab> createState() => _DockTabState();
}

class _DockTabState extends State<_DockTab> with TickerProviderStateMixin {
  // Seçili ikon elastik bir salınımla yerine oturur; seçimi bırakırken düz easeIn.
  late final AnimationController _controller = AnimationController(vsync: this, value: widget.selected ? 1 : 0);
  late final Animation<double> _pop = CurvedAnimation(
    parent: _controller,
    curve: Curves.elasticOut,
    reverseCurve: Curves.easeIn,
  );

  // Sekmeye özel sahne: seçildiği anda bir kez oynar.
  late final AnimationController _scene = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));

  @override
  void initState() {
    super.initState();
    // Uygulama açılışında seçili gelen sekme de sahnesini bir kez oynatır.
    if (widget.selected) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !MediaQuery.disableAnimationsOf(context)) {
          _scene.forward(from: 0);
        }
      });
    }
  }

  @override
  void didUpdateWidget(_DockTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected == widget.selected) {
      return;
    }
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    if (!widget.selected) {
      _controller.value = 0;
      _scene.value = 0;
      return;
    }
    _controller.animateTo(1, duration: reducedMotion ? Duration.zero : const Duration(milliseconds: 520));
    if (!reducedMotion) {
      _scene.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _scene.dispose();
    super.dispose();
  }

  Widget _icon() => SizedBox(
        width: 24,
        height: 24,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = _controller.value;
            return Stack(
              alignment: Alignment.center,
              children: [
                if (t < 1)
                  Opacity(
                    key: const ValueKey('outline'),
                    opacity: (1 - t * 3).clamp(0.0, 1.0),
                    child: Transform.scale(
                      scale: 1 - 0.15 * t,
                      child: Icon(widget.outlineIcon, color: _idleInk, size: 23),
                    ),
                  ),
                if (t > 0)
                  Opacity(
                    key: const ValueKey('filled'),
                    opacity: (t * 3).clamp(0.0, 1.0),
                    child: Transform.scale(
                      scale: 0.65 + 0.35 * _pop.value,
                      child: _MotionIcon(icon: widget.filledIcon, motion: widget.motion, scene: _scene),
                    ),
                  ),
              ],
            );
          },
        ),
      );

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reducedMotion ? Duration.zero : const Duration(milliseconds: 200);

    return Expanded(
      child: Semantics(
        button: true,
        selected: widget.selected,
        label: widget.label,
        child: Material(
          color: Colors.transparent,
          child: _PressScale(
            builder: (onHighlightChanged, scale) => InkWell(
              borderRadius: BorderRadius.circular(34),
              splashFactory: NoSplash.splashFactory,
              splashColor: Colors.transparent,
              highlightColor: Colors.transparent,
              hoverColor: Colors.transparent,
              overlayColor: const WidgetStatePropertyAll(Colors.transparent),
              onTap: widget.onTap,
              onHighlightChanged: onHighlightChanged,
              child: AnimatedScale(
                scale: scale,
                duration: reducedMotion ? Duration.zero : const Duration(milliseconds: 120),
                curve: Curves.easeOut,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _icon(),
                    const SizedBox(height: 2),
                    // Ağırlık sabit: ağırlık değişirse harfler yeniden dizilir ve
                    // etiket titrer, bu yüzden yalnız renk animasyonlanır.
                    AnimatedDefaultTextStyle(
                      duration: duration,
                      curve: Curves.easeOutCubic,
                      style: TextStyle(
                        fontFamily: 'Gilroy',
                        fontSize: 11,
                        letterSpacing: 0.1,
                        fontWeight: FontWeight.w600,
                        color: widget.selected ? _onPill : _idleInk.withValues(alpha: 0.75),
                      ),
                      child: Text(widget.label, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Seçili sekmenin dolu ikonu ve onun sahnesi.
///
/// - [_TabMotion.home]: ev bir kez zıplar, yere inince hafifçe sallanır.
/// - [_TabMotion.compass]: pusula tam bir tur döner ve hafif aşıp yerine oturur.
/// - [_TabMotion.grid]: kareler çeyrek tur döner, dönerken küçülüp geri büyür.
class _MotionIcon extends StatelessWidget {
  const _MotionIcon({required this.icon, required this.motion, required this.scene});

  final IconData icon;
  final _TabMotion motion;
  final Animation<double> scene;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: scene,
        child: Icon(icon, color: _onPill, size: 23),
        builder: (context, child) {
          final u = scene.value;
          switch (motion) {
            case _TabMotion.home:
              final hop = math.sin(math.pi * (u * 2).clamp(0.0, 1.0));
              final wiggle = math.sin(u * 4 * math.pi) * 0.14 * (1 - u);
              return Transform.translate(
                offset: Offset(0, -6 * hop),
                child: Transform.rotate(angle: wiggle, alignment: Alignment.bottomCenter, child: child),
              );
            case _TabMotion.compass:
              return Transform.rotate(angle: 2 * math.pi * Curves.easeOutBack.transform(u), child: child);
            case _TabMotion.grid:
              final turn = (math.pi / 2) * Curves.easeInOutBack.transform(u);
              final dip = 1 - 0.22 * math.sin(math.pi * u);
              return Transform.scale(scale: dip, child: Transform.rotate(angle: turn, child: child));
          }
        },
      );
}
