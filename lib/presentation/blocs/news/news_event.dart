import 'package:equatable/equatable.dart';

abstract class NewsEvent extends Equatable {
  const NewsEvent();

  @override
  List<Object> get props => [];
}

class NewsFetchRequested extends NewsEvent {
  final int page;

  const NewsFetchRequested({this.page = 1});

  @override
  List<Object> get props => [page];
}

class NewsDetailRequested extends NewsEvent {
  final int id;

  const NewsDetailRequested(this.id);

  @override
  List<Object> get props => [id];
}
