import 'package:flutter/material.dart' hide Text;
import '../../app/theme/app_theme.dart';
import '../../features/catalog/domain/catalog_models.dart';
import '../localization/localized_text.dart';

/// Local "image" for products: an emoji on a tinted tile. No remote images,
/// so the demo never shows broken pictures offline.
class EmojiTile extends StatelessWidget {
  const EmojiTile(
      {super.key,
      required this.emoji,
      this.color = AppColors.brand,
      this.size = 56});
  final String emoji;
  final Color color;
  final double size;
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
            color: color.withAlpha(30),
            borderRadius: BorderRadius.circular(14)),
        child: ExcludeSemantics(
            child: Text(emoji, style: TextStyle(fontSize: size * 0.5))),
      );
}

class StoreBanner extends StatelessWidget {
  const StoreBanner(
      {super.key, required this.store, this.height = 96, this.radius = 0});
  final Store store;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      color: store.color.withAlpha(36),
      child: Center(
          child: Icon(store.icon, size: height * 0.45, color: store.color)),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Stack(fit: StackFit.expand, children: [
          if (store.imageAsset case final asset?)
            Image.asset(
              asset,
              fit: BoxFit.cover,
              semanticLabel: store.name,
              errorBuilder: (_, __, ___) => fallback,
            )
          else
            fallback,
          if (!store.isOpen)
            PositionedDirectional(
              start: 10,
              top: 10,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                    color: context.palette.ink,
                    borderRadius: BorderRadius.circular(20)),
                child: Text('Closed',
                    style: TextStyle(
                        color: context.palette.surface,
                        fontSize: 12,
                        fontWeight: FontWeight.w700)),
              ),
            ),
        ]),
      ),
    );
  }
}
