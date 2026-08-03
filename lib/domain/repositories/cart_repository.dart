import 'package:nador_mobile/domain/entities/cart_item_entity.dart';

abstract class CartRepository {
  Future<List<CartItemEntity>> getCart();
  Future<void> addToCart(int productId, int quantity, {String? note, Map<String, dynamic>? characteristics});
  Future<void> updateCartQuantity(String itemId, int quantity);
  Future<void> removeFromCart(String itemId);
  Future<void> clearCart();
  Future<int> getCartCount();
}
