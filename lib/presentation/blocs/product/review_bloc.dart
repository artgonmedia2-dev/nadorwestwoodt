import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nador_mobile/data/datasources/product_api_service.dart';

// Events
abstract class ReviewEvent {}
class ReviewFetchRequested extends ReviewEvent {
  final int productId;
  ReviewFetchRequested(this.productId);
}
class ReviewSubmitRequested extends ReviewEvent {
  final int productId;
  final int rating;
  final String comment;
  ReviewSubmitRequested(this.productId, this.rating, this.comment);
}

// States
abstract class ReviewState {}
class ReviewInitial extends ReviewState {}
class ReviewLoading extends ReviewState {}
class ReviewLoaded extends ReviewState {
  final List<dynamic> reviews;
  ReviewLoaded(this.reviews);
}
class ReviewSubmitSuccess extends ReviewState {}
class ReviewFailure extends ReviewState {
  final String message;
  ReviewFailure(this.message);
}

// Bloc
class ReviewBloc extends Bloc<ReviewEvent, ReviewState> {
  final ProductApiService _apiService;

  ReviewBloc(this._apiService) : super(ReviewInitial()) {
    on<ReviewFetchRequested>((event, emit) async {
      emit(ReviewLoading());
      try {
        final response = await _apiService.getReviews(event.productId);
        emit(ReviewLoaded(response));
      } catch (e) {
        emit(ReviewFailure(e.toString()));
      }
    });

    on<ReviewSubmitRequested>((event, emit) async {
      emit(ReviewLoading());
      try {
        await _apiService.submitReview(event.productId, event.rating, event.comment);
        emit(ReviewSubmitSuccess());
        add(ReviewFetchRequested(event.productId));
      } catch (e) {
        emit(ReviewFailure(e.toString()));
      }
    });
  }
}
