import 'dart:math' as math;

import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/motion/app_motion.dart';
import '../../auth/presentation/auth_state.dart';

class _Page {
  const _Page(this.emoji, this.title, this.body);
  final String emoji;
  final String title;
  final String body;
}

const _pages = [
  _Page('🛵', 'Everything nearby, delivered fast',
      'Groceries, meals, pharmacy items and more from stores around you.'),
  _Page('📍', 'Follow your order live',
      'See each step of your order and your courier on the map.'),
  _Page('🧾', 'Simple, flexible checkout',
      'Choose your address and payment method in a few taps.'),
];

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});
  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _finish() {
    HapticFeedback.lightImpact();
    ref.read(onboardingSeenProvider.notifier).state = true;
    context.go('/login');
  }

  void _next() {
    if (_index == _pages.length - 1) {
      _finish();
    } else {
      HapticFeedback.selectionClick();
      _controller.nextPage(
          duration: const Duration(milliseconds: 380),
          curve: Curves.easeOutCubic);
    }
  }

  double get _page {
    if (_controller.hasClients && _controller.position.haveDimensions) {
      return _controller.page ?? _index.toDouble();
    }
    return _index.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final last = _index == _pages.length - 1;
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: TextButton(onPressed: _finish, child: const Text('Skip')),
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: _controller,
              itemCount: _pages.length,
              onPageChanged: (i) {
                HapticFeedback.selectionClick();
                setState(() => _index = i);
              },
              itemBuilder: (context, i) {
                final p = _pages[i];
                return AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    final delta = (_page - i).clamp(-1.0, 1.0);
                    return Transform.translate(
                      offset: Offset(delta * 36, 0),
                      child: Opacity(
                        opacity: (1 - delta.abs() * 0.82).clamp(0.12, 1.0),
                        child: child,
                      ),
                    );
                  },
                  child: _OnboardingPage(page: p),
                );
              },
            ),
          ),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var i = 0; i < _pages.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 280),
                curve: AppMotion.emphasized,
                margin: const EdgeInsets.all(4),
                width: i == _index ? 26 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: i == _index ? AppColors.brand : context.palette.line,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
          ]),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _next,
                child: AnimatedSwitcher(
                  duration: AppMotion.base,
                  transitionBuilder: fadeScaleTransition,
                  child: Row(
                    key: ValueKey(last),
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(last ? 'Get started' : 'Next'),
                      const SizedBox(width: 8),
                      Icon(
                          last
                              ? Icons.check_rounded
                              : Icons.arrow_forward_rounded,
                          size: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _OnboardingPage extends StatefulWidget {
  const _OnboardingPage({required this.page});
  final _Page page;

  @override
  State<_OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<_OnboardingPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  )..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.page;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = Curves.easeOutCubic.transform(_controller.value);
        final pop = Curves.elasticOut.transform(_controller.value);
        final textT = Curves.easeOutCubic
            .transform(((_controller.value - 0.18) / 0.82).clamp(0.0, 1.0));
        final float = math.sin(t * math.pi) * 6;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Opacity(
              opacity: t,
              child: Transform.translate(
                offset: Offset(0, -float),
                child: Transform.scale(
                  scale: 0.78 + 0.22 * pop,
                  child: Container(
                    width: 184,
                    height: 184,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.brand.withAlpha(28),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.brand.withAlpha(18),
                          blurRadius: 32,
                          offset: const Offset(0, 14),
                        ),
                      ],
                    ),
                    child: ExcludeSemantics(
                        child: Text(p.emoji,
                            style: const TextStyle(fontSize: 82))),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Opacity(
              opacity: textT,
              child: Transform.translate(
                offset: Offset(0, 16 * (1 - textT)),
                child: Text(
                  p.title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Opacity(
              opacity: textT,
              child: Text(
                p.body,
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: context.palette.muted, fontSize: 16, height: 1.4),
              ),
            ),
          ]),
        );
      },
    );
  }
}
