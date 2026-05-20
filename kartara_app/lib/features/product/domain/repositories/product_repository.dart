import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/product.dart';

abstract class ProductRepository {
  Future<Either<Failure, List<Product>>> getProducts({bool forceRefresh = false});
  Future<Either<Failure, Product>> getProductById(String id);
}
