import 'package:flutter_bloc/flutter_bloc.dart';
import 'product_event.dart';
import 'product_state.dart';
import '../../domain/repositories/product_repository.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final ProductRepository repository;

  ProductBloc(this.repository) : super(ProductInitial()) {
    on<LoadProducts>((event, emit) async {
      emit(ProductLoading());
      final result = await repository.getProducts(forceRefresh: event.forceRefresh);
      result.fold(
        (failure) => emit(ProductError(failure.message)),
        (products) => emit(ProductsLoaded(products)),
      );
    });

    on<LoadProductDetails>((event, emit) async {
      emit(ProductLoading());
      final result = await repository.getProductById(event.id);
      result.fold(
        (failure) => emit(ProductError(failure.message)),
        (product) => emit(ProductDetailsLoaded(product)),
      );
    });
  }
}
