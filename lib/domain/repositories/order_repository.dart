import 'package:nador_mobile/domain/entities/order_entity.dart';
import 'package:nador_mobile/domain/entities/address_entity.dart';

abstract class OrderRepository {
  Future<List<OrderEntity>> getOrders();
  Future<OrderEntity> getOrderDetails(int id);
  Future<OrderEntity> placeOrder({
    required int addressId,
    required String paymentMethod,
    String? promoCode,
  });
  Future<void> cancelOrder(int id);
  Future<String> downloadOrderPdf(int id);

  // Address operations
  Future<List<AddressEntity>> getAddresses();
  Future<AddressEntity> createAddress(AddressEntity address);
  Future<AddressEntity> updateAddress(AddressEntity address);
  Future<void> deleteAddress(int id);
  Future<void> setDefaultAddress(int id);
}
