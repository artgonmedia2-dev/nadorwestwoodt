import 'package:nador_mobile/data/models/product_model.dart';
import 'package:nador_mobile/domain/entities/cart_item_entity.dart';

class CartItemModel extends CartItemEntity {
  @override final String id;
  @override final ProductModel product;
  @override final int quantity;
  @override final String? note;
  @override final Map<String, dynamic> characteristics;

  const CartItemModel({
    required this.id,
    required this.product,
    required this.quantity,
    this.note,
    this.characteristics = const {},
  }) : super(
          id: id,
          product: product,
          quantity: quantity,
          note: note,
          characteristics: characteristics,
        );

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    // Attempt to extract product data from various possible backend structures
    Map<String, dynamic> productJson = <String, dynamic>{};
    bool isFlat = false;
    
    if (json['product'] is Map) {
      productJson = Map<String, dynamic>.from(json['product']);
    } else if (json['associatedModel'] is Map) {
      productJson = Map<String, dynamic>.from(json['associatedModel']);
    } else {
      // Flat response from QuoteCartController — no nested 'product' key
      productJson = Map<String, dynamic>.from(json);
      isFlat = true;
    }

    // Always merge attributes if they exist (they often contain the image and original product ID)
    if (json['attributes'] is Map) {
      final attrs = Map<String, dynamic>.from(json['attributes']);
      if (attrs['image'] != null) productJson['primary_image_url'] = attrs['image'];
      if (attrs['primary_image_url'] != null) productJson['primary_image_url'] = attrs['primary_image_url'];
      if (attrs['image_url'] != null) productJson['primary_image_url'] = attrs['image_url'];
      if (attrs['path'] != null) productJson['primary_image_url'] = attrs['path'];
      
      // Preserve product ID from attributes if missing in productJson
      if (productJson['id'] == null && attrs['product_id'] != null) {
        productJson['id'] = attrs['product_id'];
      }
    }

    // For flat responses, 'id' is the cart item ID, NOT the product ID.
    // Always prefer 'product_id' when available.
    if (isFlat && json['product_id'] != null) {
      productJson['id'] = json['product_id'];
    } else if (productJson['id'] == null) {
      if (json['product_id'] != null) {
        productJson['id'] = json['product_id'];
      } else if (json['id'] != null && json['id'] is num) {
        productJson['id'] = json['id'];
      }
    }

    // Map 'image' field to 'primary_image_url' if not already set
    if (productJson['primary_image_url'] == null && json['image'] != null) {
      productJson['primary_image_url'] = json['image'];
    }

    return CartItemModel(
      id: (json['id'] ?? '').toString(),
      product: ProductModel.fromJson(productJson),
      quantity: json['quantity'] is num
          ? (json['quantity'] as num).toInt()
          : int.tryParse(json['quantity']?.toString() ?? '0') ?? 0,
      note: json['note']?.toString(),
      characteristics: json['characteristics'] is Map
          ? Map<String, dynamic>.from(json['characteristics'])
          : (json['characteristics'] is List && (json['characteristics'] as List).isEmpty ? {} : const {}),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'product': product.toJson(),
    'quantity': quantity,
    'note': note,
    'characteristics': characteristics,
  };
}
