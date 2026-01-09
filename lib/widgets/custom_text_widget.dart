import 'package:flutter/material.dart';

class CustomTextWidget extends StatelessWidget {
  const CustomTextWidget(
    this.data, {
    super.key,
    this.baseFontSize = 18,
    this.minFontSize = 10,
    this.maxFontSize = 28,
    this.bold = false,
    this.color,
    this.maxLines,
    this.overflow = TextOverflow.ellipsis,
    this.textAlign = TextAlign.start,
    this.leadingDistribution = TextLeadingDistribution.proportional,
    this.letterSpacing,
    this.wordSpacing,
    this.height,
    this.semanticLabel,
    this.selectable = false,
    this.ignorarEscalado = false,
  });
  final String data;
  final double baseFontSize;
  final double minFontSize;
  final double maxFontSize;
  final bool bold;
  final Color? color;
  final int? maxLines;
  final TextOverflow overflow;
  final TextAlign textAlign;
  final TextLeadingDistribution leadingDistribution;
  final bool ignorarEscalado;
  final double? letterSpacing;
  final double? wordSpacing;
  final double? height;
  final String? semanticLabel;
  final bool selectable;
  @override
  Widget build(BuildContext context) {
    final textScaler = MediaQuery.textScalerOf(context);
    double scaledSize = _scaleWithFallback(textScaler, context, baseFontSize);
    final effectiveSize = scaledSize.clamp(minFontSize, maxFontSize);
    final style = TextStyle(
      fontSize: effectiveSize,
      fontWeight: bold ? FontWeight.bold : FontWeight.normal,
      color: color ?? Theme.of(context).textTheme.bodyMedium?.color,
      letterSpacing: letterSpacing,
      wordSpacing: wordSpacing,
      height: height,
      leadingDistribution: leadingDistribution,
    );
    final textWidget = Text(
      data,
      style: style,
      maxLines: maxLines,
      overflow: overflow,
      textAlign: textAlign,
      semanticsLabel: semanticLabel,
      textScaler: ignorarEscalado ? TextScaler.linear(1.0) : null,
    );
    return selectable
        ? SelectableRegion(
            focusNode: FocusNode(skipTraversal: true),
            selectionControls: materialTextSelectionControls,
            child: textWidget,
          )
        : textWidget;
  }

  double _scaleWithFallback(
    TextScaler scaler,
    BuildContext context,
    double base,
  ) {
    try {
      return scaler.scale(base);
    } catch (_) {
      // ignore: deprecated_member_use
      final factor = MediaQuery.textScaleFactorOf(context);
      return base * factor;
    }
  }
}
