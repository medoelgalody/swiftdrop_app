import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/app_theme.dart';
import '../motion/app_motion.dart';

/// Celebratory confirmation effect: a pop-in success badge, expanding rings
/// and a one-shot confetti burst. All motion is finite so it never keeps the
/// app repainting after the celebration is over.
class SuccessBurst extends StatefulWidget {
  const SuccessBurst({super.key, this.size = 190});

  final double size;

  @override
  State<SuccessBurst> createState() => _SuccessBurstState();
}

class _SuccessBurstState extends State<SuccessBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void initState() {
    super.initState();
    _controller.forward();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) HapticFeedback.mediumImpact();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Order confirmed',
      child: SizedBox.square(
        dimension: widget.size,
        child: AppMotion.reduced(context)
            ? const _SuccessBadge(checkProgress: 1)
            : AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final t = _controller.value;
                  final ring =
                      Curves.easeOutCubic.transform((t / 0.72).clamp(0.0, 1.0));
                  final pop = Curves.elasticOut
                      .transform(((t - 0.04) / 0.52).clamp(0.0, 1.0));
                  final check = Curves.easeOutCubic
                      .transform(((t - 0.22) / 0.32).clamp(0.0, 1.0));
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      for (var i = 0; i < 2; i++)
                        Opacity(
                          opacity:
                              (1 - ring).clamp(0.0, 1.0) * (0.32 - i * 0.12),
                          child: Transform.scale(
                            scale: 0.55 + ring * (0.85 + i * 0.45),
                            child: Container(
                              width: 96,
                              height: 96,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: AppColors.success, width: 2),
                              ),
                            ),
                          ),
                        ),
                      IgnorePointer(
                        child: CustomPaint(
                          size: Size.square(widget.size),
                          painter: _ConfettiPainter(t),
                        ),
                      ),
                      Transform.scale(
                        scale: pop.clamp(0.0, 1.15),
                        child: _SuccessBadge(checkProgress: check),
                      ),
                    ],
                  );
                },
              ),
      ),
    );
  }
}

class _SuccessBadge extends StatelessWidget {
  const _SuccessBadge({required this.checkProgress});

  final double checkProgress;

  @override
  Widget build(BuildContext context) => Container(
        width: 96,
        height: 96,
        decoration: BoxDecoration(
          color: AppColors.success.withAlpha(30),
          shape: BoxShape.circle,
          border:
              Border.all(color: AppColors.success.withAlpha(70), width: 1.5),
        ),
        child: Center(
          child: Opacity(
            opacity: checkProgress.clamp(0.0, 1.0),
            child: Transform.scale(
              scale: 0.6 + 0.4 * checkProgress.clamp(0.0, 1.0),
              child: const Icon(Icons.check_rounded,
                  size: 54, color: AppColors.success),
            ),
          ),
        ),
      );
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.progress);

  final double progress;

  static const _colors = [
    AppColors.brand,
    AppColors.success,
    AppColors.info,
    AppColors.warning,
    Color(0xFFE5A100),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final p = ((progress - 0.08) / 0.92).clamp(0.0, 1.0);
    if (p <= 0) return;
    final eased = Curves.easeOutCubic.transform(p);
    final center = size.center(Offset.zero);
    final paint = Paint();
    const count = 22;
    for (var i = 0; i < count; i++) {
      final angle = (i / count) * math.pi * 2 + (i % 3) * 0.22;
      final distance = (58 + (i % 7) * 11) * eased;
      final gravity = 34 * eased * eased;
      final point = Offset(
        center.dx + math.cos(angle) * distance,
        center.dy + math.sin(angle) * distance + gravity,
      );
      final fade = (1 - ((p - 0.52) / 0.48).clamp(0.0, 1.0)).clamp(0.0, 1.0);
      paint.color = _colors[i % _colors.length].withAlpha((255 * fade).round());
      final pieceSize = 4.0 + (i % 4) * 1.6;
      canvas.save();
      canvas.translate(point.dx, point.dy);
      canvas.rotate(angle + eased * 3.5);
      if (i.isEven) {
        canvas.drawCircle(Offset.zero, pieceSize / 2, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
                center: Offset.zero,
                width: pieceSize,
                height: pieceSize * 0.55),
            const Radius.circular(1.5),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
