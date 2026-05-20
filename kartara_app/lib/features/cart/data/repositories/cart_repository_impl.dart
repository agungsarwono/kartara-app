import 'package:dartz/dartz.dart';
import 'package:pocketbase/pocketbase.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/cart_item.dart';
import '../../domain/repositories/cart_repository.dart';
import '../datasources/cart_remote_data_source.dart';

class CartRepositoryImpl implements CartRepository {
  final CartRemoteDataSource remoteDataSource;
  final PocketBase pb;

  CartRepositoryImpl({
    required this.remoteDataSource,
    required this.pb,
  });

  String? get _userId => pb.authStore.model?.id;

  @override
  Future<Either<Failure, List<CartItem>>> getCartItems() async {
    try {
      if (_userId == null) return const Left(AuthFailure('User not logged in'));
      final items = await remoteDataSource.getCartItems(_userId!);
      return Right(items);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> addToCart(String productId, int quantity, {String? note}) async {
    try {
      if (_userId == null) return const Left(AuthFailure('User not logged in'));
      await remoteDataSource.addToCart(_userId!, productId, quantity, note: note);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateQuantity(String cartItemId, int quantity) async {
    try {
      if (_userId == null) return const Left(AuthFailure('User not logged in'));
      await remoteDataSource.updateQuantity(cartItemId, quantity);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> removeFromCart(String cartItemId) async {
    try {
      if (_userId == null) return const Left(AuthFailure('User not logged in'));
      await remoteDataSource.removeFromCart(cartItemId);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
