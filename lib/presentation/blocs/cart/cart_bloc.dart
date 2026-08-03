import 'package:flutter/foundation.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nador_mobile/domain/entities/cart_item_entity.dart';
import 'package:nador_mobile/domain/repositories/cart_repository.dart';
import 'package:nador_mobile/core/services/notification_service.dart';

// Events
abstract class CartEvent extends Equatable {
  const CartEvent();
  @override
  List<Object?> get props => [];
}
class CartFetchRequested extends CartEvent {}
class CartAddItemRequested extends CartEvent {
  final int productId;
  final int quantity;
  final String? note;
  final Map<String, dynamic>? characteristics;
  const CartAddItemRequested(this.productId, this.quantity, {this.note, this.characteristics});
  @override
  List<Object?> get props => [productId, quantity, note, characteristics];
}
class CartUpdateItemRequested extends CartEvent {
  final String itemId;
  final int quantity;
  const CartUpdateItemRequested(this.itemId, this.quantity);
  @override
  List<Object?> get props => [itemId, quantity];
}
class CartRemoveItemRequested extends CartEvent {
  final String itemId;
  const CartRemoveItemRequested(this.itemId);
  @override
  List<Object?> get props => [itemId];
}
class CartClearRequested extends CartEvent {}

// States
abstract class CartState extends Equatable {
  const CartState();
  @override
  List<Object?> get props => [];
}
class CartInitial extends CartState {}
class CartLoading extends CartState {}
class CartLoaded extends CartState {
  final List<CartItemEntity> items;
  const CartLoaded(this.items);
  double get totalAmount => items.fold(0, (total, item) => total + item.totalPrice);
  @override
  List<Object?> get props => [items];
}
class CartFailure extends CartState {
  final String message;
  const CartFailure(this.message);
  @override
  List<Object?> get props => [message];
}

// Bloc
class CartBloc extends Bloc<CartEvent, CartState> {
  final CartRepository _cartRepository;

  CartBloc(this._cartRepository) : super(CartInitial()) {
    on<CartFetchRequested>((event, emit) async {
      emit(CartLoading());
      try {
        final items = await _cartRepository.getCart();
        emit(CartLoaded(items));
      } catch (e) {
        if (kDebugMode) debugPrint('❌ CartBloc.fetch error: $e');
        emit(CartFailure(e.toString()));
      }
    });

    on<CartAddItemRequested>((event, emit) async {
      try {
        await _cartRepository.addToCart(
          event.productId, event.quantity,
          note: event.note,
          characteristics: event.characteristics,
        );
        // Re-fetch cart after adding
        final items = await _cartRepository.getCart();
        
        // Trigger local notification
        await NotificationService.addLocalNotification(
          title: 'Panier mis à jour 🛒',
          body: '${event.quantity} produit(s) ajouté(s) à votre panier.',
          data: {'type': 'cart'},
        );
        
        emit(CartLoaded(items));
      } catch (e) {
        if (kDebugMode) debugPrint('❌ CartBloc.addItem error: $e');
        emit(CartFailure('Erreur lors de l\'ajout au panier: ${e.toString()}'));
      }
    });

    on<CartUpdateItemRequested>((event, emit) async {
      // 1. Optimistic Update for immediate UI feedback
      if (state is CartLoaded) {
        final currentState = state as CartLoaded;
        final index = currentState.items.indexWhere((item) => item.id == event.itemId);
        if (index != -1) {
          final items = List<CartItemEntity>.from(currentState.items);
          final oldItem = items[index];
          // Create an updated item manually for optimistic UI
          items[index] = CartItemEntity(
            id: oldItem.id,
            product: oldItem.product,
            quantity: event.quantity,
            note: oldItem.note,
            characteristics: oldItem.characteristics,
          );
          emit(CartLoaded(items));
        }
      }

      // 2. Perform actual API update safely
      try {
        await _cartRepository.updateCartQuantity(event.itemId, event.quantity);
        // Refresh with total truth from server
        final items = await _cartRepository.getCart();
        emit(CartLoaded(items));
      } catch (e) {
        if (kDebugMode) debugPrint('❌ CartBloc.updateItem error: $e');
        // Rollback state if network failed
        final items = await _cartRepository.getCart().catchError((_) => <CartItemEntity>[]);
        if (items.isNotEmpty) {
          emit(CartLoaded(items));
        } else {
          emit(CartFailure(e.toString()));
        }
      }
    });

    on<CartRemoveItemRequested>((event, emit) async {
      try {
        await _cartRepository.removeFromCart(event.itemId);
        final items = await _cartRepository.getCart();
        emit(CartLoaded(items));
      } catch (e) {
        if (kDebugMode) debugPrint('❌ CartBloc.removeItem error: $e');
        emit(CartFailure(e.toString()));
      }
    });

    on<CartClearRequested>((event, emit) async {
      try {
        await _cartRepository.clearCart();
        emit(const CartLoaded([]));
      } catch (e) {
        emit(CartFailure(e.toString()));
      }
    });
  }
}

