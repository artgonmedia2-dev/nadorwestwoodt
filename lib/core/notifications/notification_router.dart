import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class NotificationRouter {
  /// Parse payload and navigate
  static void handleNotificationNavigation(
      BuildContext context, Map<String, dynamic> data) {
    if (data.isEmpty) return;

    final type = data['type'] as String?;
    final entityId = data['entity_id'] as String?;
    final route = data['route'] as String?;

    if (route != null && route.isNotEmpty) {
      context.push(route);
      return;
    }

    if (type == null || entityId == null) return;

    switch (type) {
      case 'order_confirmed':
      case 'order_shipped':
      case 'order_delivered':
        context.push('/order/$entityId');
        break;
      case 'new_message':
        context.push('/notifications');
        break;
      case 'flash_sale_started':
        context.push('/catalog');
        break;
      case 'price_drop_alert':
        context.push('/product/$entityId');
        break;
      default:
        // Do nothing or go home
        break;
    }
  }
}
