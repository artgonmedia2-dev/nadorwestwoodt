import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nador_mobile/domain/entities/product_entity.dart';
import 'package:nador_mobile/domain/entities/category_entity.dart';
import 'package:nador_mobile/domain/entities/banner_entity.dart';
import 'package:nador_mobile/domain/repositories/product_repository.dart';

// Events
abstract class HomeEvent extends Equatable {
  const HomeEvent();
  @override
  List<Object?> get props => [];
}
class HomeFetchDataRequested extends HomeEvent {}

// States
abstract class HomeState extends Equatable {
  const HomeState();
  @override
  List<Object?> get props => [];
}
class HomeInitial extends HomeState {}
class HomeLoading extends HomeState {}
class HomeLoaded extends HomeState {
  final List<BannerEntity> banners;
  final List<CategoryEntity> categories;
  final List<ProductEntity> featuredProducts;
  final List<String> productTypes;

  const HomeLoaded({
    required this.banners,
    required this.categories,
    required this.featuredProducts,
    required this.productTypes,
  });

  @override
  List<Object?> get props => [banners, categories, featuredProducts, productTypes];
}
class HomeFailure extends HomeState {
  final String message;
  const HomeFailure(this.message);
  @override
  List<Object?> get props => [message];
}

// Bloc
class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final ProductRepository _productRepository;

  HomeBloc(this._productRepository) : super(HomeInitial()) {
    on<HomeFetchDataRequested>((event, emit) async {
      emit(HomeLoading());
      try {
        final feedData = await _productRepository.getHomeFeed();
        
        final banners = (feedData['banners'] as List?)?.cast<BannerEntity>() ?? [];
        final categories = (feedData['categories'] as List?)?.cast<CategoryEntity>() ?? [];
        final featuredProducts = (feedData['featured_products'] as List?)?.cast<ProductEntity>() ?? [];
        final productTypes = (feedData['product_types'] as List?)?.cast<String>() ?? [];

        emit(HomeLoaded(
          banners: banners,
          categories: categories,
          featuredProducts: featuredProducts,
          productTypes: productTypes,
        ));
      } catch (e) {
        emit(HomeFailure(e.toString()));
      }
    });
  }
}
