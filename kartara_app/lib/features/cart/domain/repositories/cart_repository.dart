import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/cart_item.dart';

abstract class CartRepository {
  Future<Either<Failure, List<CartItem>>> getCartItems();
  Future<Either<Failure, void>> addToCart(String productId, int quantity, {String? note});
  Future<Either<Failure, void>> updateQuantity(String cartItemId, int quantity);
  Future<Either<Failure, void>> removeFromCart(String cartItemId);
}
