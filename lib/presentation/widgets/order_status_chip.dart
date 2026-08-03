import 'package:flutter/material.dart';

class OrderStatusChip extends StatelessWidget {
  final String status;

  const OrderStatusChip({
    super.key,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final Color color;
    final String label;

    switch (status.toLowerCase()) {
      case 'pending':
        color = Colors.orange;
        label = 'En attente';
        break;
      case 'processing':
        color = Colors.blue;
        label = 'En cours';
        break;
      case 'shipped':
        color = Colors.purple;
        label = 'Expédié';
        break;
      case 'delivered':
        color = Colors.green;
        label = 'Livré';
        break;
      case 'cancelled':
        color = Colors.red;
        label = 'Annulé';
        break;
      default:
        color = Colors.grey;
        label = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
