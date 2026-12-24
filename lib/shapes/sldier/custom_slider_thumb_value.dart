import 'package:flutter/material.dart';

class CustomSliderThumbValueCircle extends SliderComponentShape {
  final double thumbRadius;
  final int max;
  final int min;
  final Color? textColor;

  CustomSliderThumbValueCircle({
    required this.thumbRadius,
    this.max = 100,
    this.min = 0,
    this.textColor,
  });

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) {
    return Size.fromRadius(thumbRadius);
  }

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final Canvas canvas = context.canvas;

    final Color thumbColor = sliderTheme.thumbColor ?? Colors.blue;
    final Color resolvedTextColor =
        textColor ?? sliderTheme.valueIndicatorTextStyle?.color ?? Colors.white;

    final paint = Paint()
      ..color = thumbColor
      ..style = PaintingStyle.fill;

    TextSpan span = TextSpan(
      style: TextStyle(
        fontSize: thumbRadius * .75,
        fontWeight: FontWeight.w700,
        color: resolvedTextColor,
      ),
      text: getValue(value),
    );

    TextPainter tp = TextPainter(
      text: span,
      textAlign: TextAlign.center,
      textDirection: textDirection,
    );
    tp.layout();
    Offset textCenter = Offset(
      center.dx - (tp.width / 2),
      center.dy - (tp.height / 2),
    );

    canvas.drawCircle(center, thumbRadius * .9, paint);
    tp.paint(canvas, textCenter);
  }

  String getValue(double value) {
    return ((min + ((max - min) * value)).round().toString());
  }
}
