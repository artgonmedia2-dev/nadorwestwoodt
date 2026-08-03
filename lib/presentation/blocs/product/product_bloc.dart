import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nador_mobile/domain/entities/product_entity.dart';
import 'package:nador_mobile/domain/repositories/product_repository.dart';
import 'package:nador_mobile/core/services/notification_service.dart';

// Events
abstract class ProductEvent extends Equatable {
  const ProductEvent();
  @override
  List<Object?> get props => [];
}
class ProductListRequested extends ProductEvent {
  final int? categoryId;
  final String? query;
  const ProductListRequested({this.categoryId, this.query});
  @override
  List<Object?> get props => [categoryId, query];
}
class ProductDetailRequested extends ProductEvent {
  final int productId;
  const ProductDetailRequested(this.productId);
  @override
  List<Object?> get props => [productId];
}
class ProductWishlistRequested extends ProductEvent {}
class ProductToggleWishlistRequested extends ProductEvent {
  final int productId;
  final bool isAdding;
  const ProductToggleWishlistRequested(this.productId, this.isAdding);
  @override
  List<Object?> get props => [productId, isAdding];
}
class ProductSubmitQuoteRequested extends ProductEvent {
  final int productId;
  final Map<String, dynamic> quoteData;
  const ProductSubmitQuoteRequested(this.productId, this.quoteData);
  @override
  List<Object?> get props => [productId, quoteData];
}
class ProductDownloadOfflineRequested extends ProductEvent {}


// States
abstract class ProductState extends Equatable {
  const ProductState();
  @override
  List<Object?> get props => [];
}
class ProductInitial extends ProductState {}
class ProductLoading extends ProductState {}
class ProductListLoaded extends ProductState {
  final List<ProductEntity> products;
  const ProductListLoaded(this.products);
  @override
  List<Object?> get props => [products];
}

class ProductWishlistLoaded extends ProductListLoaded {
  const ProductWishlistLoaded(super.products);
}

class ProductDetailLoaded extends ProductState {
  final ProductEntity product;
  const ProductDetailLoaded(this.product);
  @override
  List<Object?> get props => [product];
}
class ProductFailure extends ProductState {
  final String message;
  const ProductFailure(this.message);
  @override
  List<Object?> get props => [message];
}

// Quote States extending ProductDetailLoaded to prevent UI rebuild empty states
class ProductQuoteSubmitting extends ProductDetailLoaded {
  const ProductQuoteSubmitting(super.product);
}
class ProductQuoteSuccess extends ProductDetailLoaded {
  const ProductQuoteSuccess(super.product);
}
class ProductQuoteFailure extends ProductDetailLoaded {
  final String error;
  const ProductQuoteFailure(super.product, this.error);
  @override
  List<Object?> get props => [product, error];
}
class ProductOfflineDownloadSuccess extends ProductState {}
class ProductOfflineDownloadFailure extends ProductState {
  final String message;
  const ProductOfflineDownloadFailure(this.message);
  @override
  List<Object?> get props => [message];
}


// Bloc
class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final ProductRepository _productRepository;

  ProductBloc(this._productRepository) : super(ProductInitial()) {
    on<ProductListRequested>((event, emit) async {
      emit(ProductLoading());
      try {
        final products = await _productRepository.getProducts(
          categoryId: event.categoryId,
          query: event.query,
        );
        emit(ProductListLoaded(products));
      } catch (e) {
        emit(ProductFailure(e.toString()));
      }
    });

    on<ProductDetailRequested>((event, emit) async {
      emit(ProductLoading());
      try {
        final product = await _productRepository.getProductDetails(event.productId);
        emit(ProductDetailLoaded(product));
      } catch (e) {
        emit(ProductFailure(e.toString()));
      }
    });

    on<ProductWishlistRequested>((event, emit) async {
      emit(ProductLoading());
      try {
        final wishlist = await _productRepository.getWishlist();
        emit(ProductWishlistLoaded(wishlist));
      } catch (e) {
        emit(ProductFailure(e.toString()));
      }
    });

    on<ProductToggleWishlistRequested>((event, emit) async {
      try {
        if (event.isAdding) {
          await _productRepository.addToWishlist(event.productId);
          await NotificationService.addLocalNotification(
            title: 'Ajouté aux favoris ❤️',
            body: 'Le produit a été ajouté à votre liste de souhaits.',
            data: {'type': 'wishlist'},
          );
        } else {
          await _productRepository.removeFromWishlist(event.productId);
          await NotificationService.addLocalNotification(
            title: 'Retiré des favoris',
            body: 'Le produit a été retiré de votre liste de souhaits.',
            data: {'type': 'wishlist'},
          );
        }
        // Optionally refetch wishlist if in wishlist screen
      } catch (e) {
        emit(ProductFailure(e.toString()));
      }
    });

    on<ProductSubmitQuoteRequested>((event, emit) async {
      if (state is ProductDetailLoaded) {
        final currentProduct = (state as ProductDetailLoaded).product;
        emit(ProductQuoteSubmitting(currentProduct));
        try {
          await _productRepository.submitQuoteRequest(event.quoteData);

          // Notification for quote submitted
          await NotificationService.addLocalNotification(
            title: 'Demande de devis envoyée 📩',
            body: 'Votre demande de devis a été soumise. Nous vous répondrons dans les plus brefs délais.',
            data: {'type': 'quote'},
          );

          emit(ProductQuoteSuccess(currentProduct));
          emit(ProductDetailLoaded(currentProduct)); // Reset to normal
        } catch (e) {
          emit(ProductQuoteFailure(currentProduct, e.toString()));
          emit(ProductDetailLoaded(currentProduct)); // Reset to normal
        }
      }
    });

    on<ProductDownloadOfflineRequested>((event, emit) async {
      final previousState = state;
      emit(ProductLoading());
      try {
        // Fetch all products without pagination/category to cache
        final products = await _productRepository.getProducts();
        for (var p in products) {
          // Cache each detail (could be optimized if API allows bulk detail fetch)
          await _productRepository.getProductDetails(p.id);
        }
        emit(ProductOfflineDownloadSuccess());
      } catch (e) {
        emit(ProductOfflineDownloadFailure(e.toString()));
      } finally {
        // Revert to previous state or initial so UI doesn't break
        if (previousState is ProductDetailLoaded || previousState is ProductListLoaded) {
          emit(previousState);
        } else {
          emit(ProductInitial());
        }
      }
    });
  }
}
