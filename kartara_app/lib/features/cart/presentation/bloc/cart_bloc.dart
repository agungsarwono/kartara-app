import 'package:flutter_bloc/flutter_bloc.dart';
import 'cart_event.dart';
import 'cart_state.dart';
import '../../domain/repositories/cart_repository.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  final CartRepository repository;

  CartBloc(this.repository) : super(CartInitial()) {
    on<LoadCart>((event, emit) async {
      emit(CartLoading());
      final result = await repository.getCartItems();
      result.fold(
        (failure) => emit(CartError(failure.message)),
        (items) => emit(CartLoaded(items)),
      );
    });

    on<AddToCart>((event, emit) async {
      // Don't emit loading state to keep UI snappy, or emit a small overlay loading if needed.
      final result = await repository.addToCart(event.productId, event.quantity, note: event.note);
      result.fold(
        (failure) => emit(CartError(failure.message)),
        (_) => add(LoadCart()), // Refresh cart
      );
    });

    on<UpdateCartQuantity>((event, emit) async {
      final result = await repository.updateQuantity(event.cartItemId, event.quantity);
      result.fold(
        (failure) => emit(CartError(failure.message)),
        (_) => add(LoadCart()),
      );
    });

    on<RemoveFromCart>((event, emit) async {
      final result = await repository.removeFromCart(event.cartItemId);
      result.fold(
        (failure) => emit(CartError(failure.message)),
        (_) => add(LoadCart()),
      );
    });
  }
}
