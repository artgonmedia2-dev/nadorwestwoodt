import 'package:nador_mobile/data/models/address_model.dart';
import 'package:nador_mobile/data/models/product_model.dart';
import 'package:nador_mobile/domain/entities/order_entity.dart';

class OrderModel extends OrderEntity {
  @override final int id;
  @override final String orderNumber;
  @override final String status;
  @override final DateTime createdAt;
  @override final double totalAmount;
  @override final List<OrderItemModel> items;
  @override final AddressModel? shippingAddress;
  @override final String? trackingNumber;

  const OrderModel({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.createdAt,
    required this.totalAmount,
    this.items = const [],
    this.shippingAddress,
    this.trackingNumber,
  }) : super(
          id: id,
          orderNumber: orderNumber,
          status: status,
          createdAt: createdAt,
          totalAmount: totalAmount,
          items: items,
          shippingAddress: shippingAddress,
          trackingNumber: trackingNumber,
        );

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'] is num
          ? (json['id'] as num).toInt()
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      orderNumber: (json['order_number'] ?? '').toString(),
      status: (json['status'] ?? '').toString(),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now(),
      totalAmount: json['total_amount'] is num
          ? (json['total_amount'] as num).toDouble()
          : double.tryParse(json['total_amount']?.toString() ?? '0') ?? 0.0,
      items: (json['items'] as List<dynamic>?)
              ?.whereType<Map>()
              .map((e) =>
                  OrderItemModel.fromJson(Map<String, dynamic>.from(e)))
              .toList() ??
          const [],
      shippingAddress: json['shipping_address'] is Map
          ? AddressModel.fromJson(
              Map<String, dynamic>.from(json['shipping_address'] as Map))
          : null,
      trackingNumber: json['tracking_number']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'order_number': orderNumber,
    'status': status,
    'created_at': createdAt.toIso8601String(),
    'total_amount': totalAmount,
    'items': items.map((e) => (e).toJson()).toList(),
    'shipping_address': shippingAddress != null
        ? (shippingAddress as AddressModel).toJson()
        : null,
    'tracking_number': trackingNumber,
  };
}

class OrderItemModel extends OrderItemEntity {
  @override final int id;
  @override final ProductModel product;
  @override final int quantity;
  @override final double priceAtPurchase;

  const OrderItemModel({
    required this.id,
    required this.product,
    required this.quantity,
    required this.priceAtPurchase,
  }) : super(
          id: id,
          product: product,
          quantity: quantity,
          priceAtPurchase: priceAtPurchase,
        );

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id: json['id'] is num
          ? (json['id'] as num).toInt()
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      product: ProductModel.fromJson(
        json['product'] is Map
            ? Map<String, dynamic>.from(json['product'] as Map)
            : <String, dynamic>{},
      ),
      quantity: json['quantity'] is num
          ? (json['quantity'] as num).toInt()
          : int.tryParse(json['quantity']?.toString() ?? '0') ?? 0,
      priceAtPurchase: json['price_at_purchase'] is num
          ? (json['price_at_purchase'] as num).toDouble()
          : double.tryParse(json['price_at_purchase']?.toString() ?? '0') ??
              0.0,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'product': product.toJson(),
    'quantity': quantity,
    'price_at_purchase': priceAtPurchase,
  };
}
