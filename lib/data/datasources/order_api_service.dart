import 'dart:convert';
import 'package:path_provider/path_provider.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nador_mobile/core/constants/api_constants.dart';
import 'package:nador_mobile/data/models/order_model.dart';
import 'package:nador_mobile/data/models/address_model.dart';

class OrderApiService {
  final Dio _dio;

  OrderApiService(this._dio);

  List<dynamic> _extractList(dynamic data) {
    if (data is List) return data;
    if (data is Map && data.containsKey('data') && data['data'] is List) {
      return data['data'] as List;
    }
    return [];
  }

  dynamic _extractSingle(dynamic data) {
    if (data is Map && data.containsKey('data') && data['data'] is Map) {
      return data['data'];
    }
    return data;
  }

  Exception _handleDioException(DioException e) {
    if (e.response != null) {
      final data = e.response?.data;
      final message = (data is Map && data['message'] != null)
          ? data['message']
          : 'Erreur serveur: ${e.response?.statusCode}';
      return Exception(message);
    }
    return Exception('Erreur de connexion au serveur');
  }

  Future<List<OrderModel>> getOrders() async {
    try {
      final response = await _dio.get(ApiConstants.quoteOrders);
      return _extractList(response.data)
          .whereType<Map>()
          .map((e) => OrderModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  Future<OrderModel> getOrderDetails(int id) async {
    try {
      final response = await _dio.get(ApiConstants.quoteOrderDetail(id));
      final data = _extractSingle(response.data);
      if (data is! Map) {
        throw Exception('Format de reponse invalide pour les details de commande');
      }
      return OrderModel.fromJson(Map<String, dynamic>.from(data));
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  Future<OrderModel> placeOrder(Map<String, dynamic> body) async {
    try {
      final response = await _dio.post(ApiConstants.quoteOrders, data: body);
      final data = _extractSingle(response.data);
      if (data is! Map) {
        throw Exception('Format de reponse invalide pour la commande');
      }
      return OrderModel.fromJson(Map<String, dynamic>.from(data));
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  Future<void> cancelOrder(int id) async {
    try {
      await _dio.put(ApiConstants.quoteOrderCancel(id));
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  Future<String> downloadOrderPdf(int id) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final filePath = '${dir.path}/devis_${id}_$timestamp.pdf';
      
      await _dio.download(
        ApiConstants.quoteOrderPdf(id),
        filePath,
        options: Options(
          responseType: ResponseType.bytes,
          contentType: 'application/pdf',
        ),
      );
      
      return filePath;
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  // ─── Local Mock for Missing Backend Addresses API ───
  Future<List<AddressModel>> getAddresses() async {
    final prefs = await SharedPreferences.getInstance();
    final String? addressesJson = prefs.getString('mock_addresses');
    if (addressesJson != null) {
      final decoded = jsonDecode(addressesJson);
      if (decoded is List) {
        return decoded
            .whereType<Map>()
            .map((e) => AddressModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
    }
    return [];
  }

  Future<AddressModel> createAddress(Map<String, dynamic> body) async {
    final prefs = await SharedPreferences.getInstance();
    final List<AddressModel> current = await getAddresses();
    final newId = current.isEmpty ? 1 : current.map((e) => e.id).reduce((a, b) => a > b ? a : b) + 1;
    
    final newAddress = AddressModel(
      id: newId,
      type: body['type'] ?? 'shipping',
      firstName: body['first_name'] ?? 'Client',
      lastName: body['last_name'] ?? '',
      phone: body['phone'] ?? '',
      address: body['address'] ?? '',
      city: body['city'] ?? '',
      postalCode: body['postal_code'],
      country: body['country'] ?? 'Maroc',
      isDefault: body['is_default'] ?? current.isEmpty,
    );

    if (newAddress.isDefault) {
      for (int i = 0; i < current.length; i++) {
        current[i] = _copyWithDefault(current[i], false);
      }
    }

    current.add(newAddress);
    await prefs.setString('mock_addresses', jsonEncode(current.map((e) => e.toJson()).toList()));
    return newAddress;
  }

  Future<AddressModel> updateAddress(int id, Map<String, dynamic> body) async {
    final prefs = await SharedPreferences.getInstance();
    final List<AddressModel> current = await getAddresses();
    final index = current.indexWhere((e) => e.id == id);
    if (index == -1) throw Exception('Adresse introuvable');

    final updatedAddress = AddressModel(
      id: id,
      type: body['type'] ?? current[index].type,
      firstName: body['first_name'] ?? current[index].firstName,
      lastName: body['last_name'] ?? current[index].lastName,
      phone: body['phone'] ?? current[index].phone,
      address: body['address'] ?? current[index].address,
      city: body['city'] ?? current[index].city,
      postalCode: body['postal_code'] ?? current[index].postalCode,
      country: body['country'] ?? current[index].country,
      isDefault: body['is_default'] ?? current[index].isDefault,
    );

    if (updatedAddress.isDefault) {
      for (int i = 0; i < current.length; i++) {
        if (i != index) current[i] = _copyWithDefault(current[i], false);
      }
    }

    current[index] = updatedAddress;
    await prefs.setString('mock_addresses', jsonEncode(current.map((e) => e.toJson()).toList()));
    return updatedAddress;
  }

  Future<void> deleteAddress(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final List<AddressModel> current = await getAddresses();
    current.removeWhere((e) => e.id == id);
    await prefs.setString('mock_addresses', jsonEncode(current.map((e) => e.toJson()).toList()));
  }

  Future<void> setDefaultAddress(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final List<AddressModel> current = await getAddresses();
    for (int i = 0; i < current.length; i++) {
      current[i] = _copyWithDefault(current[i], current[i].id == id);
    }
    await prefs.setString('mock_addresses', jsonEncode(current.map((e) => e.toJson()).toList()));
  }

  AddressModel _copyWithDefault(AddressModel addr, bool isDefault) {
    return AddressModel(
      id: addr.id,
      type: addr.type,
      firstName: addr.firstName,
      lastName: addr.lastName,
      phone: addr.phone,
      address: addr.address,
      city: addr.city,
      postalCode: addr.postalCode,
      country: addr.country,
      isDefault: isDefault,
    );
  }
}
