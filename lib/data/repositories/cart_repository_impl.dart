import 'package:nador_mobile/data/datasources/cart_api_service.dart';
import 'package:nador_mobile/domain/entities/cart_item_entity.dart';
import 'package:nador_mobile/domain/repositories/cart_repository.dart';

class CartRepositoryImpl implements CartRepository {
  final CartApiService _apiService;

  CartRepositoryImpl(this._apiService);

  @override
  Future<List<CartItemEntity>> getCart() async {
    return await _apiService.getCart();
  }

  @override
  Future<void> addToCart(int productId, int quantity, {String? note, Map<String, dynamic>? characteristics}) async {
    await _apiService.addToCart(productId, quantity, note: note, characteristics: characteristics);
  }

  @override
  Future<void> updateCartQuantity(String itemId, int quantity) async {
    await _apiService.updateCartQuantity(itemId, quantity);
  }

  @override
  Future<void> removeFromCart(String itemId) async {
    await _apiService.removeFromCart(itemId);
  }

  @override
  Future<void> clearCart() async {
    await _apiService.clearCart();
  }

  @override
  Future<int> getCartCount() async {
    return await _apiService.getCartCount();
  }
}
