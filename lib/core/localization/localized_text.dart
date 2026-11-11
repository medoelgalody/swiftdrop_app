import 'package:flutter/widgets.dart' as f;

import 'app_localizations.dart';

/// Drop-in replacement for Flutter's `Text` that translates its content
/// automatically while the app language is Arabic. Screens import this file
/// and hide the Material `Text` widget, so existing call sites keep working.
class Text extends f.StatelessWidget {
  const Text(
    this.data, {
    super.key,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.textScaler,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
  });

  final String data;
  final f.TextStyle? style;
  final f.StrutStyle? strutStyle;
  final f.TextAlign? textAlign;
  final f.TextDirection? textDirection;
  final f.Locale? locale;
  final bool? softWrap;
  final f.TextOverflow? overflow;
  final f.TextScaler? textScaler;
  final int? maxLines;
  final String? semanticsLabel;
  final f.TextWidthBasis? textWidthBasis;
  final f.TextHeightBehavior? textHeightBehavior;
  final f.Color? selectionColor;

  @override
  f.Widget build(f.BuildContext context) {
    final code = f.Localizations.localeOf(context).languageCode;
    return f.Text(
      AppLocalizations.translate(data, arabic: code == 'ar'),
      style: style,
      strutStyle: strutStyle,
      textAlign: textAlign,
      textDirection: textDirection,
      locale: locale,
      softWrap: softWrap,
      overflow: overflow,
      textScaler: textScaler,
      maxLines: maxLines,
      semanticsLabel: semanticsLabel,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
      selectionColor: selectionColor,
    );
  }
}
