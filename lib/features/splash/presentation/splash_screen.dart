import 'package:flutter/material.dart' hide Text;

import '../../../app/theme/app_theme.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/motion/app_motion.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  )..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = AppMotion.reduced(context);
    return Scaffold(
      backgroundColor: AppColors.brand,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFD9571B), AppColors.brand, Color(0xFF8E2B08)],
            stops: [0, 0.55, 1],
          ),
        ),
        child: Stack(
          children: [
            // Soft light pools keep the flat brand colour from feeling static.
            Positioned(
              top: -90,
              right: -70,
              child: _Glow(size: 260, color: Colors.white.withAlpha(18)),
            ),
            Positioned(
              bottom: -110,
              left: -80,
              child: _Glow(size: 300, color: Colors.white.withAlpha(12)),
            ),
            SafeArea(
              child: Center(
                child: Semantics(
                  label: context.tr('SwiftDrop, hyper-local delivery'),
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) {
                      final t = reduce ? 1.0 : _controller.value;
                      final logoIn = Curves.elasticOut
                          .transform((t / 0.58).clamp(0.0, 1.0));
                      final logoFade = (t / 0.22).clamp(0.0, 1.0);
                      final titleIn = Curves.easeOutCubic
                          .transform(((t - 0.26) / 0.34).clamp(0.0, 1.0));
                      final subtitleIn = Curves.easeOutCubic
                          .transform(((t - 0.42) / 0.34).clamp(0.0, 1.0));
                      final bar = Curves.easeInOutCubic
                          .transform(((t - 0.2) / 0.8).clamp(0.0, 1.0));
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 190,
                            height: 190,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                for (var i = 0; i < 2; i++)
                                  Opacity(
                                    opacity: ((1 - t) * (0.28 - i * 0.1))
                                        .clamp(0.0, 1.0),
                                    child: Transform.scale(
                                      scale: 0.85 + t * (0.8 + i * 0.35),
                                      child: Container(
                                        width: 118,
                                        height: 118,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                              color: Colors.white, width: 1.5),
                                        ),
                                      ),
                                    ),
                                  ),
                                Opacity(
                                  opacity: logoFade,
                                  child: Transform.scale(
                                    scale: logoIn.clamp(0.0, 1.12),
                                    child: Transform.rotate(
                                      angle: (1 - t) * -0.12,
                                      child: Container(
                                        width: 96,
                                        height: 96,
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius:
                                              BorderRadius.circular(28),
                                          boxShadow: const [
                                            BoxShadow(
                                              color: Color(0x33000000),
                                              blurRadius: 26,
                                              offset: Offset(0, 12),
                                            ),
                                          ],
                                        ),
                                        child: const Icon(Icons.bolt_rounded,
                                            size: 62, color: AppColors.brand),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 22),
                          Opacity(
                            opacity: titleIn,
                            child: Transform.translate(
                              offset: Offset(0, 18 * (1 - titleIn)),
                              child: const Text(
                                'SwiftDrop',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 36,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.5),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Opacity(
                            opacity: subtitleIn,
                            child: Transform.translate(
                              offset: Offset(0, 12 * (1 - subtitleIn)),
                              child: const Text(
                                'Hyper-local delivery, in minutes',
                                style: TextStyle(
                                    color: Colors.white70, fontSize: 15),
                              ),
                            ),
                          ),
                          const SizedBox(height: 46),
                          Opacity(
                            opacity: subtitleIn,
                            child: SizedBox(
                              width: 132,
                              height: 4,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: Stack(
                                  children: [
                                    Positioned.fill(
                                        child: ColoredBox(
                                            color: Colors.white.withAlpha(38))),
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: FractionallySizedBox(
                                        widthFactor: bar,
                                        child: ColoredBox(
                                            color: Colors.white.withAlpha(210)),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}
