import 'package:flutter/material.dart' hide Text;

import '../format.dart';
import '../localization/localized_text.dart';

/// Central motion tokens so every screen animates with the same rhythm.
abstract final class AppMotion {
  static const fast = Duration(milliseconds: 140);
  static const base = Duration(milliseconds: 240);
  static const slow = Duration(milliseconds: 420);
  static const page = Duration(milliseconds: 320);
  static const pageReverse = Duration(milliseconds: 220);

  static const curve = Curves.easeOutCubic;
  static const emphasized = Cubic(0.2, 0.0, 0.0, 1.0);
  static const spring = Curves.easeOutBack;

  /// Honour the platform's "reduce motion" accessibility setting.
  static bool reduced(BuildContext context) =>
      MediaQuery.maybeOf(context)?.disableAnimations ?? false;
}

/// One-shot entrance animation: fades, lifts and (optionally) scales a child
/// into place. The animation runs once per mounted element, which keeps lazy
/// lists cheap and avoids endless tickers.
class Reveal extends StatefulWidget {
  const Reveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = AppMotion.slow,
    this.offset = const Offset(0, 14),
    this.scale = 1.0,
    this.curve = AppMotion.curve,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final Offset offset;
  final double scale;
  final Curve curve;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final Duration _total = widget.delay + widget.duration;
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _total,
  )..forward();
  late final CurvedAnimation _animation = CurvedAnimation(
    parent: _controller,
    curve: Interval(
      _total.inMicroseconds == 0
          ? 0.0
          : widget.delay.inMicroseconds / _total.inMicroseconds,
      1.0,
      curve: widget.curve,
    ),
  );

  @override
  void dispose() {
    _animation.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduced(context)) return widget.child;
    return AnimatedBuilder(
      animation: _animation,
      child: widget.child,
      builder: (context, child) {
        final t = _animation.value.clamp(0.0, 1.0);
        final scale = widget.scale + (1 - widget.scale) * t;
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset:
                Offset(widget.offset.dx * (1 - t), widget.offset.dy * (1 - t)),
            child: Transform.scale(scale: scale, child: child),
          ),
        );
      },
    );
  }
}

/// Press feedback for custom tappable areas. It only listens to pointer
/// events, so the child's own [InkWell]/button still receives the tap.
class PressableScale extends StatefulWidget {
  const PressableScale({
    super.key,
    required this.child,
    this.pressedScale = 0.96,
    this.duration = AppMotion.fast,
  });

  final Widget child;
  final double pressedScale;
  final Duration duration;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1,
        duration: widget.duration,
        curve: AppMotion.curve,
        child: widget.child,
      ),
    );
  }
}

/// Plays a short "bump" whenever [value] changes. Used by cart badges and
/// other count indicators.
class Bump extends StatelessWidget {
  const Bump({
    super.key,
    required this.value,
    required this.child,
    this.beginScale = 1.3,
    this.duration = AppMotion.base,
  });

  final Object? value;
  final Widget child;
  final double beginScale;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduced(context)) return child;
    return TweenAnimationBuilder<double>(
      key: ValueKey<Object?>(value),
      tween: Tween(begin: beginScale, end: 1),
      duration: duration,
      curve: AppMotion.spring,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: child,
    );
  }
}

/// Money text that rolls from the previous amount to the new one instead of
/// snapping. Handy for cart totals while quantities change.
class AnimatedMoney extends StatelessWidget {
  const AnimatedMoney(
    this.value, {
    super.key,
    this.style,
    this.duration = AppMotion.base,
  });

  final double value;
  final TextStyle? style;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduced(context)) return Text(money(value), style: style);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value),
      duration: duration,
      curve: AppMotion.curve,
      builder: (context, v, _) => Text(money(v), style: style),
    );
  }
}

/// Shared switcher transitions.
Widget fadeScaleTransition(Widget child, Animation<double> animation) {
  final fade = CurvedAnimation(
      parent: animation, curve: AppMotion.curve, reverseCurve: Curves.easeIn);
  final scale = CurvedAnimation(
      parent: animation, curve: AppMotion.spring, reverseCurve: Curves.easeIn);
  return FadeTransition(
    opacity: fade,
    child: ScaleTransition(
      scale: Tween(begin: 0.94, end: 1.0).animate(scale),
      child: child,
    ),
  );
}

Widget fadeSlideTransition(Widget child, Animation<double> animation) {
  final curved = CurvedAnimation(
      parent: animation, curve: AppMotion.curve, reverseCurve: Curves.easeIn);
  return FadeTransition(
    opacity: curved,
    child: SlideTransition(
      position:
          Tween(begin: const Offset(0, 0.18), end: Offset.zero).animate(curved),
      child: child,
    ),
  );
}
