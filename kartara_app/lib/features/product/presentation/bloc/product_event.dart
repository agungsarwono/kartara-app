import 'package:equatable/equatable.dart';

abstract class ProductEvent extends Equatable {
  const ProductEvent();

  @override
  List<Object?> get props => [];
}

class LoadProducts extends ProductEvent {
  final bool forceRefresh;
  const LoadProducts({this.forceRefresh = false});
  
  @override
  List<Object?> get props => [forceRefresh];
}

class LoadProductDetails extends ProductEvent {
  final String id;
  const LoadProductDetails(this.id);
  
  @override
  List<Object?> get props => [id];
}
