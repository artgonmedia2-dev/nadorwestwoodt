import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nador_mobile/domain/entities/order_entity.dart';
import 'package:nador_mobile/domain/entities/address_entity.dart';
import 'package:nador_mobile/domain/repositories/order_repository.dart';
import 'package:nador_mobile/core/services/notification_service.dart';

// Events
abstract class OrderEvent extends Equatable {
  const OrderEvent();
  @override
  List<Object?> get props => [];
}
class OrderFetchHistoryRequested extends OrderEvent {}
class OrderDetailRequested extends OrderEvent {
  final int orderId;
  const OrderDetailRequested(this.orderId);
  @override
  List<Object?> get props => [orderId];
}
class OrderPlaceRequested extends OrderEvent {
  final int addressId;
  final String paymentMethod;
  final String? promoCode;
  const OrderPlaceRequested({required this.addressId, required this.paymentMethod, this.promoCode});
  @override
  List<Object?> get props => [addressId, paymentMethod, promoCode];
}
class AddressFetchRequested extends OrderEvent {}
class AddressCreateRequested extends OrderEvent {
  final AddressEntity address;
  const AddressCreateRequested(this.address);
  @override
  List<Object?> get props => [address];
}

// States
abstract class OrderState extends Equatable {
  const OrderState();
  @override
  List<Object?> get props => [];
}
class OrderInitial extends OrderState {}
class OrderLoading extends OrderState {}
class OrderHistoryLoaded extends OrderState {
  final List<OrderEntity> orders;
  const OrderHistoryLoaded(this.orders);
  @override
  List<Object?> get props => [orders];
}
class OrderDetailLoaded extends OrderState {
  final OrderEntity order;
  const OrderDetailLoaded(this.order);
  @override
  List<Object?> get props => [order];
}
class OrderSuccess extends OrderState {
  final OrderEntity order;
  const OrderSuccess(this.order);
  @override
  List<Object?> get props => [order];
}
class AddressLoaded extends OrderState {
  final List<AddressEntity> addresses;
  const AddressLoaded(this.addresses);
  @override
  List<Object?> get props => [addresses];
}
class OrderFailure extends OrderState {
  final String message;
  const OrderFailure(this.message);
  @override
  List<Object?> get props => [message];
}

// Bloc
class OrderBloc extends Bloc<OrderEvent, OrderState> {
  final OrderRepository _orderRepository;

  OrderBloc(this._orderRepository) : super(OrderInitial()) {
    on<OrderFetchHistoryRequested>((event, emit) async {
      emit(OrderLoading());
      try {
        final orders = await _orderRepository.getOrders();
        emit(OrderHistoryLoaded(orders));
      } catch (e) {
        emit(OrderFailure(e.toString()));
      }
    });

    on<OrderDetailRequested>((event, emit) async {
      emit(OrderLoading());
      try {
        final order = await _orderRepository.getOrderDetails(event.orderId);
        emit(OrderDetailLoaded(order));
      } catch (e) {
        emit(OrderFailure(e.toString()));
      }
    });

    on<OrderPlaceRequested>((event, emit) async {
      emit(OrderLoading());
      try {
        final order = await _orderRepository.placeOrder(
          addressId: event.addressId,
          paymentMethod: event.paymentMethod,
          promoCode: event.promoCode,
        );

        // Trigger local notification for order placed
        await NotificationService.addLocalNotification(
          title: 'Commande confirmée ✅',
          body: 'Votre commande #${order.id} a été passée avec succès. Nous la traitons dès maintenant.',
          data: {'type': 'order', 'order_id': order.id.toString()},
        );

        emit(OrderSuccess(order));
      } catch (e) {
        emit(OrderFailure(e.toString()));
      }
    });

    on<AddressFetchRequested>((event, emit) async {
      emit(OrderLoading());
      try {
        final addresses = await _orderRepository.getAddresses();
        emit(AddressLoaded(addresses));
      } catch (e) {
        emit(OrderFailure(e.toString()));
      }
    });

    on<AddressCreateRequested>((event, emit) async {
      emit(OrderLoading());
      try {
        await _orderRepository.createAddress(event.address);
        add(AddressFetchRequested());
      } catch (e) {
        emit(OrderFailure(e.toString()));
      }
    });
  }
}
