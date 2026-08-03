import 'package:nador_mobile/data/datasources/order_api_service.dart';
import 'package:nador_mobile/data/models/address_model.dart';
import 'package:nador_mobile/domain/entities/order_entity.dart';
import 'package:nador_mobile/domain/entities/address_entity.dart';
import 'package:nador_mobile/domain/repositories/order_repository.dart';

class OrderRepositoryImpl implements OrderRepository {
  final OrderApiService _apiService;

  OrderRepositoryImpl(this._apiService);

  @override
  Future<List<OrderEntity>> getOrders() async {
    return await _apiService.getOrders();
  }

  @override
  Future<OrderEntity> getOrderDetails(int id) async {
    return await _apiService.getOrderDetails(id);
  }

  @override
  Future<OrderEntity> placeOrder({
    required int addressId,
    required String paymentMethod,
    String? promoCode,
  }) async {
    return await _apiService.placeOrder({
      'address_id': addressId,
      'payment_method': paymentMethod,
      'promo_code': promoCode,
    });
  }

  @override
  Future<void> cancelOrder(int id) async {
    await _apiService.cancelOrder(id);
  }

  @override
  Future<String> downloadOrderPdf(int id) async {
    return await _apiService.downloadOrderPdf(id);
  }

  @override
  Future<List<AddressEntity>> getAddresses() async {
    return await _apiService.getAddresses();
  }

  @override
  Future<AddressEntity> createAddress(AddressEntity address) async {
    final model = AddressModel(
      id: address.id,
      type: address.type,
      firstName: address.firstName,
      lastName: address.lastName,
      email: address.email,
      phone: address.phone,
      address: address.address,
      city: address.city,
      state: address.state,
      postalCode: address.postalCode,
      country: address.country,
      isDefault: address.isDefault,
    );
    return await _apiService.createAddress(model.toJson());
  }

  @override
  Future<AddressEntity> updateAddress(AddressEntity address) async {
    final model = AddressModel(
      id: address.id,
      type: address.type,
      firstName: address.firstName,
      lastName: address.lastName,
      email: address.email,
      phone: address.phone,
      address: address.address,
      city: address.city,
      state: address.state,
      postalCode: address.postalCode,
      country: address.country,
      isDefault: address.isDefault,
    );
    return await _apiService.updateAddress(address.id, model.toJson());
  }

  @override
  Future<void> deleteAddress(int id) async {
    await _apiService.deleteAddress(id);
  }

  @override
  Future<void> setDefaultAddress(int id) async {
    await _apiService.setDefaultAddress(id);
  }
}
