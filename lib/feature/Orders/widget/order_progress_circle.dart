import 'package:flutter/material.dart';

class OrderProgressCircle extends StatelessWidget {
  final double percent;
  final double size;
  final double strokeWidth;
  final Color progressColor;
  final Color backgroundColor;

  const OrderProgressCircle({
    super.key,
    required this.percent,
    this.size = 72,
    this.strokeWidth = 7,
    required this.progressColor,
    this.backgroundColor = const Color(0xFFE6E6E6),
  });

  @override
  Widget build(BuildContext context) {
    final clamped = percent.isNaN
        ? 0.0
        : percent.clamp(0.0, 100.0).toDouble();
    final value = clamped / 100.0;
    final text = "${clamped.round()}%";

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: 1,
              strokeWidth: strokeWidth,
              valueColor: AlwaysStoppedAnimation<Color>(backgroundColor),
            ),
          ),
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: value,
              strokeWidth: strokeWidth,
              valueColor: AlwaysStoppedAnimation<Color>(progressColor),
            ),
          ),
          Text(
            text,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
