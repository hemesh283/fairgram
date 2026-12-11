import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// FairGram's motion, in one place (P2.4). Every effect here is short
/// (each movement under 400 ms) and switches itself off when the phone or
/// browser asks for reduced motion (`MediaQuery.disableAnimationsOf`).
/// Karigar screens don't use these: they stay calm.
bool reduceMotion(BuildContext context) =>
    MediaQuery.maybeDisableAnimationsOf(context) ?? false;

/// Fades [child] in while it rises 16 px, when it first appears. [index]
/// staggers a list: each item starts 30 ms after the one before (up to the
/// sixth), so the whole list is in place within 400 ms.
class FadeSlideIn extends StatefulWidget {
  const FadeSlideIn({super.key, required this.child, this.index = 0});

  final Widget child;
  final int index;

  /// One item's own movement.
  static const itemDuration = Duration(milliseconds: 240);

  /// The gap between one item and the next.
  static const stagger = Duration(milliseconds: 30);

  /// Items after this many start together with the last staggered one.
  static const maxStaggered = 5;

  /// The longest it ever takes, for the first through the last item.
  static Duration get longest => itemDuration + stagger * maxStaggered;

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _curve;

  @override
  void initState() {
    super.initState();
    final delay =
        FadeSlideIn.stagger * math.min(widget.index, FadeSlideIn.maxStaggered);
    final total = delay + FadeSlideIn.itemDuration;
    _controller = AnimationController(vsync: this, duration: total);
    _curve = CurvedAnimation(
      parent: _controller,
      curve: Interval(
        delay.inMicroseconds / total.inMicroseconds,
        1,
        curve: Curves.easeOutCubic,
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller.isDismissed) {
      if (reduceMotion(context)) {
        _controller.value = 1;
      } else {
        _controller.forward();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _curve,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.06),
          end: Offset.zero,
        ).animate(_curve),
        child: widget.child,
      ),
    );
  }
}

/// A gentle 3D tilt towards the mouse while it hovers (web and desktop),
/// and a slight press-in while a finger or button is down. For jeweller
/// dashboard cards only. Taps still go straight to [child].
class TiltOnHover extends StatefulWidget {
  const TiltOnHover({super.key, required this.child, this.maxDegrees = 3});

  final Widget child;

  /// The most the card leans, at its edges.
  final double maxDegrees;

  static const duration = Duration(milliseconds: 150);

  /// How small the card gets while pressed.
  static const pressedScale = 0.98;

  @override
  State<TiltOnHover> createState() => TiltOnHoverState();
}

/// Public so tests can read the current tilt.
class TiltOnHoverState extends State<TiltOnHover> {
  /// -1 to 1 on each axis: where the mouse is, from the card's centre.
  Offset tilt = Offset.zero;
  bool pressed = false;

  void _onHover(PointerEvent event) {
    final size = context.size;
    if (size == null || size.isEmpty) return;
    setState(() {
      tilt = Offset(
        (event.localPosition.dx / size.width * 2 - 1).clamp(-1.0, 1.0),
        (event.localPosition.dy / size.height * 2 - 1).clamp(-1.0, 1.0),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    if (reduceMotion(context)) return widget.child;
    final radians = widget.maxDegrees * math.pi / 180;

    return MouseRegion(
      onHover: _onHover,
      onExit: (_) => setState(() => tilt = Offset.zero),
      child: Listener(
        onPointerDown: (_) => setState(() => pressed = true),
        onPointerUp: (_) => setState(() => pressed = false),
        onPointerCancel: (_) => setState(() => pressed = false),
        child: AnimatedScale(
          scale: pressed ? TiltOnHover.pressedScale : 1,
          duration: TiltOnHover.duration,
          child: TweenAnimationBuilder<Offset>(
            tween: Tween(end: tilt),
            duration: TiltOnHover.duration,
            curve: Curves.easeOut,
            child: widget.child,
            builder: (context, value, child) => Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0012)
                ..rotateX(-value.dy * radians)
                ..rotateY(value.dx * radians),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// A gold tick that pops in at the centre of the screen and fades away,
/// after a confirm or a settlement. It is extra: the snackbar still says
/// what happened (and screen readers hear that), so with reduced motion
/// nothing is shown at all. It never blocks taps.
void showSuccessTick(BuildContext context) {
  if (reduceMotion(context)) return;
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (context) => SuccessTick(onDone: () => entry.remove()),
  );
  overlay.insert(entry);
}

/// The tick itself. Pops in (scale and fade, 330 ms), stays a moment, then
/// fades out; [onDone] runs when it has gone.
class SuccessTick extends StatefulWidget {
  const SuccessTick({super.key, required this.onDone});

  final VoidCallback onDone;

  /// From appearing to gone.
  static const total = Duration(milliseconds: 1100);

  @override
  State<SuccessTick> createState() => _SuccessTickState();
}

class _SuccessTickState extends State<SuccessTick>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: SuccessTick.total,
  )..forward().whenComplete(() => widget.onDone());

  // 0-30% of 1100 ms = 330 ms in; 75-100% = 275 ms out.
  late final Animation<double> _scale = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0, 0.3, curve: Curves.easeOutBack),
  ).drive(Tween(begin: 0.6, end: 1.0));
  late final Animation<double> _opacity = TweenSequence([
    TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 20),
    TweenSequenceItem(tween: ConstantTween(1.0), weight: 55),
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 25),
  ]).animate(_controller);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return IgnorePointer(
      child: ExcludeSemantics(
        child: Center(
          child: FadeTransition(
            opacity: _opacity,
            child: ScaleTransition(
              scale: _scale,
              child: Container(
                width: 112,
                height: 112,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.primary,
                  boxShadow: [
                    BoxShadow(
                      color: scheme.primary.withValues(alpha: 0.5),
                      blurRadius: 40,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: Icon(
                  Icons.check_rounded,
                  size: 72,
                  color: scheme.onPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
