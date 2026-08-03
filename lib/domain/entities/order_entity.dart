import 'package:nador_mobile/domain/entities/address_entity.dart';
import 'package:nador_mobile/domain/entities/product_entity.dart';

class OrderEntity {
  final int id;
  final String orderNumber;
  final String status;
  final DateTime createdAt;
  final double totalAmount;
  final List<OrderItemEntity> items;
  final AddressEntity? shippingAddress;
  final String? trackingNumber;

  const OrderEntity({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.createdAt,
    required this.totalAmount,
    this.items = const [],
    this.shippingAddress,
    this.trackingNumber,
  });
}

class OrderItemEntity {
  final int id;
  final ProductEntity product;
  final int quantity;
  final double priceAtPurchase;

  const OrderItemEntity({
    required this.id,
    required this.product,
    required this.quantity,
    required this.priceAtPurchase,
  });

  double get totalPrice => priceAtPurchase * quantity;
}
