import 'package:flutter/material.dart';

class PriceWidget extends StatelessWidget {
  final double price;
  final double? originalPrice;
  final String currency;
  final double fontSize;
  final Color? color;

  const PriceWidget({
    super.key,
    required this.price,
    this.originalPrice,
    this.currency = 'MAD',
    this.fontSize = 18,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              price.toStringAsFixed(0),
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.bold,
                color: color ?? Theme.of(context).primaryColor,
              ),
            ),
            const SizedBox(width: 2),
            Text(
              currency,
              style: TextStyle(
                fontSize: fontSize * 0.6,
                fontWeight: FontWeight.bold,
                color: color ?? Theme.of(context).primaryColor,
              ),
            ),
          ],
        ),
        if (originalPrice != null && originalPrice! > price)
          Text(
            '${originalPrice!.toStringAsFixed(0)} $currency',
            style: TextStyle(
              fontSize: fontSize * 0.7,
              decoration: TextDecoration.lineThrough,
              color: Colors.grey.shade500,
            ),
          ),
      ],
    );
  }
}
