import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/theme/app_theme.dart';
import '../errors/app_exception.dart';
import '../localization/app_localizations.dart';
import '../localization/localized_text.dart';
import '../motion/app_motion.dart';

String errorText(Object e) =>
    e is AppException ? e.message : 'Something went wrong. Please try again.';

void showSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Confirm',
  bool destructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel')),
        FilledButton(
          style: destructive
              ? FilledButton.styleFrom(backgroundColor: AppColors.danger)
              : null,
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// White rounded card with a hairline border; optionally tappable.
///
/// Tappable cards get a small press-down scale and a soft hover shadow, which
/// makes taps feel physical on touch screens and mice alike.
class AppCard extends StatefulWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.margin,
  });
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;

  @override
  State<AppCard> createState() => _AppCardState();
}

class _AppCardState extends State<AppCard> {
  bool _pressed = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final interactive = widget.onTap != null;
    final card = MouseRegion(
      cursor: interactive ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: (_) => interactive ? setState(() => _hovered = true) : null,
      onExit: (_) => interactive ? setState(() => _hovered = false) : null,
      child: AnimatedScale(
        scale: _pressed ? 0.982 : 1,
        duration: AppMotion.fast,
        curve: AppMotion.curve,
        child: AnimatedContainer(
          duration: AppMotion.base,
          curve: AppMotion.curve,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.card),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(_hovered ? 22 : 0),
                blurRadius: _hovered ? 18 : 0,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: Material(
            color: context.palette.surface,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.card),
              side: BorderSide(color: context.palette.line),
            ),
            child: InkWell(
              onTap: widget.onTap,
              onHighlightChanged: interactive
                  ? (value) {
                      if (_pressed != value) setState(() => _pressed = value);
                    }
                  : null,
              child: Padding(padding: widget.padding, child: widget.child),
            ),
          ),
        ),
      ),
    );
    return widget.margin == null
        ? card
        : Padding(padding: widget.margin!, child: card);
  }
}

class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.message});
  final String? message;
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const CircularProgressIndicator(),
            if (message != null) ...[
              const SizedBox(height: AppSpacing.md),
              Text(message!, style: TextStyle(color: context.palette.muted)),
            ],
          ]),
        ),
      );
}

class EmptyView extends StatelessWidget {
  const EmptyView({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  });
  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: AppMotion.slow,
              curve: AppMotion.spring,
              builder: (context, v, child) => Transform.scale(
                scale: 0.82 + 0.18 * v,
                child: Opacity(opacity: v.clamp(0.0, 1.0), child: child),
              ),
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                    color: AppColors.brand.withAlpha(30),
                    shape: BoxShape.circle),
                child: Icon(icon, size: 34, color: AppColors.brand),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium),
            if (message != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(message!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.palette.muted)),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.lg),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ]),
        ),
      );
}

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => EmptyView(
        icon: Icons.cloud_off_rounded,
        title: 'Something went wrong',
        message: message,
        actionLabel: 'Try again',
        onAction: onRetry,
      );
}

/// Makes a non-scrollable child pull-to-refresh friendly (bounded parents only).
class ScrollFill extends StatelessWidget {
  const ScrollFill({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, c) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints:
                BoxConstraints(minHeight: c.hasBoundedHeight ? c.maxHeight : 0),
            child: Center(child: child),
          ),
        ),
      );
}

extension AsyncView<T> on AsyncValue<T> {
  /// Standard loading / error+retry / data rendering used by every screen.
  Widget view({
    required Widget Function(T data) data,
    required VoidCallback onRetry,
    String? loadingMessage,
    bool scrollable = false,
  }) {
    Widget wrap(Widget w) => scrollable ? ScrollFill(child: w) : w;
    return when(
      skipLoadingOnReload: true,
      data: data,
      loading: () => wrap(LoadingView(message: loadingMessage)),
      error: (e, _) => wrap(ErrorView(message: errorText(e), onRetry: onRetry)),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(
      {super.key, required this.title, this.actionLabel, this.onAction});
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) => Padding(
        padding:
            const EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.sm),
        child: Row(children: [
          Expanded(
              child:
                  Text(title, style: Theme.of(context).textTheme.titleLarge)),
          if (actionLabel != null)
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
        ]),
      );
}

class DemoBanner extends StatelessWidget {
  const DemoBanner({super.key});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(AppSpacing.sm + 4),
        decoration: BoxDecoration(
          color: AppColors.info.withAlpha(24),
          borderRadius: BorderRadius.circular(AppRadius.field),
          border: Border.all(color: AppColors.info.withAlpha(80)),
        ),
        child: Row(children: [
          const Icon(Icons.science_outlined, size: 20, color: AppColors.info),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'Demo mode: sample data only. No real orders, payments or couriers.',
              style: TextStyle(fontSize: 13, color: context.palette.ink),
            ),
          ),
        ]),
      );
}

class QtyStepper extends StatelessWidget {
  const QtyStepper(
      {super.key,
      required this.quantity,
      required this.onIncrement,
      required this.onDecrement});
  final int quantity;
  final VoidCallback? onIncrement;
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) {
    const box = BoxConstraints.tightFor(width: 40, height: 40);
    return Container(
      decoration: BoxDecoration(
        color: context.palette.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: context.palette.line),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        IconButton(
          tooltip: context.tr('Decrease quantity'),
          constraints: box,
          padding: EdgeInsets.zero,
          iconSize: 20,
          onPressed: () {
            HapticFeedback.selectionClick();
            onDecrement();
          },
          icon: AnimatedSwitcher(
            duration: AppMotion.fast,
            transitionBuilder: fadeScaleTransition,
            child: Icon(
              quantity <= 1
                  ? Icons.delete_outline_rounded
                  : Icons.remove_rounded,
              key: ValueKey(quantity <= 1),
            ),
          ),
        ),
        SizedBox(
          width: 28,
          child: AnimatedSwitcher(
            duration: AppMotion.fast,
            transitionBuilder: fadeSlideTransition,
            child: Text(
              '$quantity',
              key: ValueKey(quantity),
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
        IconButton(
          tooltip: context.tr('Increase quantity'),
          constraints: box,
          padding: EdgeInsets.zero,
          iconSize: 20,
          onPressed: onIncrement == null
              ? null
              : () {
                  HapticFeedback.selectionClick();
                  onIncrement!();
                },
          icon: const Icon(Icons.add_rounded),
        ),
      ]),
    );
  }
}

class LabeledRow extends StatelessWidget {
  const LabeledRow(this.label, this.value, {super.key, this.bold = false});
  final String label;
  final String value;
  final bool bold;
  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
        fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
        fontSize: bold ? 17 : 14);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label,
            style: style.copyWith(
                color: bold ? context.palette.ink : context.palette.muted)),
        Text(value, style: style),
      ]),
    );
  }
}
