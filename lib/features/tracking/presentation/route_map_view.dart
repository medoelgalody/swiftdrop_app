import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/motion/app_motion.dart';
import '../domain/tracking.dart';

/// Map-like view drawn locally (no map SDK, no tiles, no network, no API key).
/// The route draws itself in once, then the courier glides between updates.
/// A real map package can replace this widget when real coordinates exist.
class RouteMapView extends StatefulWidget {
  const RouteMapView(
      {super.key,
      required this.store,
      required this.destination,
      this.courier});
  final GeoPoint store;
  final GeoPoint destination;
  final GeoPoint? courier;

  @override
  State<RouteMapView> createState() => _RouteMapViewState();
}

class _RouteMapViewState extends State<RouteMapView>
    with SingleTickerProviderStateMixin {
  static const _pad = 44.0;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 950),
  )..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Offset _project(GeoPoint p, Size size) {
    final minLat = math.min(widget.store.lat, widget.destination.lat);
    final maxLat = math.max(widget.store.lat, widget.destination.lat);
    final minLng = math.min(widget.store.lng, widget.destination.lng);
    final maxLng = math.max(widget.store.lng, widget.destination.lng);
    final dLat = math.max(maxLat - minLat, 1e-6);
    final dLng = math.max(maxLng - minLng, 1e-6);
    final w = math.max(size.width - 2 * _pad, 1.0);
    final h = math.max(size.height - 2 * _pad, 1.0);
    return Offset(_pad + (p.lng - minLng) / dLng * w,
        _pad + (1 - (p.lat - minLat) / dLat) * h);
  }

  double _interval(double t, double start, double end) =>
      ((t - start) / (end - start)).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    final route = GeoRoute(widget.store, widget.destination);
    return Semantics(
      label: context
          .tr('Simulated map showing the store, the courier and your address'),
      child: LayoutBuilder(builder: (context, c) {
        final size = Size(c.maxWidth, c.maxHeight);
        final points = route.points.map((p) => _project(p, size)).toList();
        final s = _project(widget.store, size);
        final d = _project(widget.destination, size);
        final cp =
            widget.courier == null ? null : _project(widget.courier!, size);
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = AppMotion.reduced(context) ? 1.0 : _controller.value;
            final draw = Curves.easeInOutCubic.transform(t);
            final storeIn =
                Curves.easeOutBack.transform(_interval(t, 0.05, 0.4));
            final destinationIn =
                Curves.easeOutBack.transform(_interval(t, 0.18, 0.55));
            final courierIn =
                Curves.easeOutBack.transform(_interval(t, 0.4, 0.8));
            return Stack(children: [
              Positioned.fill(
                  child: CustomPaint(
                      painter:
                          _MapPainter(points, draw, dark: context.isDark))),
              Positioned(
                left: s.dx - 20,
                top: s.dy - 20,
                child: _PinIn(
                  progress: storeIn,
                  child: const _Pin(Icons.storefront_rounded, AppColors.info),
                ),
              ),
              Positioned(
                left: d.dx - 20,
                top: d.dy - 20,
                child: _PinIn(
                  progress: destinationIn,
                  child: const _Pin(Icons.home_rounded, AppColors.success),
                ),
              ),
              if (cp != null)
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 700),
                  curve: Curves.easeInOut,
                  left: cp.dx - 31,
                  top: cp.dy - 31,
                  child: _PinIn(
                    progress: courierIn,
                    child: const _Pin(
                        Icons.two_wheeler_rounded, AppColors.brand,
                        size: 44, halo: true),
                  ),
                ),
            ]);
          },
        );
      }),
    );
  }
}

class _PinIn extends StatelessWidget {
  const _PinIn({required this.progress, required this.child});

  final double progress;
  final Widget child;

  @override
  Widget build(BuildContext context) => Opacity(
        opacity: progress.clamp(0.0, 1.0),
        child: Transform.scale(scale: 0.6 + 0.4 * progress, child: child),
      );
}

class _Pin extends StatelessWidget {
  const _Pin(this.icon, this.color, {this.size = 40, this.halo = false});
  final IconData icon;
  final Color color;
  final double size;
  final bool halo;

  @override
  Widget build(BuildContext context) {
    final pin = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: const [
          BoxShadow(
              color: Color(0x33000000), blurRadius: 6, offset: Offset(0, 2))
        ],
      ),
      child: Icon(icon, color: Colors.white, size: size * 0.5),
    );
    if (!halo) return pin;
    return SizedBox(
      width: size + 18,
      height: size + 18,
      child: Stack(alignment: Alignment.center, children: [
        Container(
          width: size + 16,
          height: size + 16,
          decoration:
              BoxDecoration(color: color.withAlpha(30), shape: BoxShape.circle),
        ),
        pin,
      ]),
    );
  }
}

class _MapPainter extends CustomPainter {
  _MapPainter(this.points, this.progress, {this.dark = false});
  final List<Offset> points;
  final double progress;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..color = dark ? const Color(0xFF191715) : const Color(0xFFEEF1F4));
    // City blocks separated by "streets".
    final block = Paint()
      ..color = dark ? const Color(0xFF2B2723) : const Color(0xFFE0E6EC);
    const bw = 58.0, bh = 46.0, gap = 14.0;
    for (var y = gap; y < size.height; y += bh + gap) {
      for (var x = gap; x < size.width; x += bw + gap) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(x, y, bw, bh), const Radius.circular(8)),
          block,
        );
      }
    }
    if (points.length < 2) return;
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final p in points.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = AppColors.brand.withAlpha(38);
    canvas.drawPath(path, base);
    if (progress <= 0) return;
    final metric = path.computeMetrics().first;
    final drawn =
        metric.extractPath(0, metric.length * progress.clamp(0.0, 1.0));
    canvas.drawPath(
      drawn,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = AppColors.brand.withAlpha(190),
    );
  }

  @override
  bool shouldRepaint(covariant _MapPainter old) =>
      old.points != points || old.progress != progress || old.dark != dark;
}
