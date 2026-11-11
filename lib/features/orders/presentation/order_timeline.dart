import 'package:flutter/material.dart' hide Text;

import '../../../app/theme/app_theme.dart';
import '../../../core/format.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/motion/app_motion.dart';
import '../../../core/widgets/status_chip.dart';
import '../domain/order.dart';

/// Vertical status timeline. Steps up to the current status are "reached";
/// a cancelled order shows only the steps it actually went through.
class OrderTimeline extends StatelessWidget {
  const OrderTimeline({super.key, required this.status, this.times = const {}});
  final OrderStatus status;
  final Map<OrderStatus, DateTime> times;

  bool _reached(OrderStatus s) {
    if (s == OrderStatus.cancelled) return status == OrderStatus.cancelled;
    if (status == OrderStatus.cancelled) return times.containsKey(s);
    return OrderStatus.timeline.indexOf(s) <=
        OrderStatus.timeline.indexOf(status);
  }

  @override
  Widget build(BuildContext context) {
    final List<OrderStatus> steps = status == OrderStatus.cancelled
        ? [
            ...OrderStatus.timeline.where(times.containsKey),
            OrderStatus.cancelled
          ]
        : OrderStatus.timeline;
    return Column(children: [
      for (var i = 0; i < steps.length; i++)
        Reveal(
          delay: Duration(milliseconds: i * 55),
          child: _TimelineStep(
            label: steps[i].label,
            time: times[steps[i]],
            reached: _reached(steps[i]),
            current: steps[i] == status,
            last: i == steps.length - 1,
            color: statusColor(steps[i]),
            nextReached: i + 1 < steps.length && _reached(steps[i + 1]),
          ),
        ),
    ]);
  }
}

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({
    required this.label,
    required this.time,
    required this.reached,
    required this.current,
    required this.last,
    required this.color,
    required this.nextReached,
  });
  final String label;
  final DateTime? time;
  final bool reached;
  final bool current;
  final bool last;
  final Color color;
  final bool nextReached;

  @override
  Widget build(BuildContext context) {
    final timeText =
        time != null ? formatClock(time!) : (reached ? '' : 'Pending');
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SizedBox(
          width: 28,
          child: Column(children: [
            SizedBox(
              width: 28,
              height: 28,
              child: Stack(alignment: Alignment.center, children: [
                if (current)
                  TweenAnimationBuilder<double>(
                    key: ValueKey('timeline-pulse-$current'),
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 900),
                    curve: Curves.easeOutCubic,
                    builder: (context, v, child) => Opacity(
                      opacity: ((1 - v) * 0.4).clamp(0.0, 1.0),
                      child: Transform.scale(scale: 1 + v * 0.9, child: child),
                    ),
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: color, width: 2),
                      ),
                    ),
                  ),
                AnimatedContainer(
                  duration: AppMotion.base,
                  curve: AppMotion.curve,
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: reached ? color : context.palette.surface,
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: reached ? color : context.palette.line,
                        width: 2),
                  ),
                  child: AnimatedScale(
                    scale: reached ? 1 : 0,
                    duration: AppMotion.base,
                    curve: AppMotion.spring,
                    child: const Icon(Icons.check_rounded,
                        size: 14, color: Colors.white),
                  ),
                ),
              ]),
            ),
            if (!last)
              Expanded(
                child: AnimatedContainer(
                  duration: AppMotion.slow,
                  curve: AppMotion.curve,
                  width: 2,
                  color: nextReached ? color : context.palette.line,
                ),
              ),
          ]),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: last ? 0 : 18),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              AnimatedDefaultTextStyle(
                duration: AppMotion.base,
                curve: AppMotion.curve,
                style: TextStyle(
                  fontWeight: current ? FontWeight.w800 : FontWeight.w600,
                  color: reached ? context.palette.ink : context.palette.muted,
                ),
                child: Text(label),
              ),
              if (timeText.isNotEmpty)
                Text(timeText,
                    style:
                        TextStyle(color: context.palette.muted, fontSize: 12)),
            ]),
          ),
        ),
      ]),
    );
  }
}
