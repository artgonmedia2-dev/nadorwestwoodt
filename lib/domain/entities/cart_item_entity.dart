import 'package:nador_mobile/domain/entities/product_entity.dart';

class CartItemEntity {
  final String id;
  final ProductEntity product;
  final int quantity;
  final String? note;
  final Map<String, dynamic> characteristics;

  const CartItemEntity({
    required this.id,
    required this.product,
    required this.quantity,
    this.note,
    this.characteristics = const {},
  });

  double get totalPrice => product.price * quantity;
}
