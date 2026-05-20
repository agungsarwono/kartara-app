import 'package:dartz/dartz.dart' hide Order;
import 'package:pocketbase/pocketbase.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/order.dart';
import '../../domain/repositories/order_repository.dart';
import '../datasources/order_remote_data_source.dart';

class OrderRepositoryImpl implements OrderRepository {
  final OrderRemoteDataSource remoteDataSource;
  final PocketBase pb;

  OrderRepositoryImpl({required this.remoteDataSource, required this.pb});

  String? get _userId => pb.authStore.record?.id;

  @override
  Future<Either<Failure, List<Order>>> getOrders() async {
    try {
      if (_userId == null) return const Left(AuthFailure('User not logged in'));
      final orders = await remoteDataSource.getOrders(_userId!);
      return Right(orders);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Order>> getOrderById(String id) async {
    try {
      final order = await remoteDataSource.getOrderById(id);
      return Right(order);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Order>> createOrder({
    required List<OrderItem> items,
    required double subtotal,
    required double shippingCost,
    required double discount,
    required double total,
    required String paymentMethod,
    String? paymentBank,
    required ShippingAddress shippingAddress,
    String? notes,
  }) async {
    try {
      if (_userId == null) return const Left(AuthFailure('User not logged in'));
      final body = {
        'items': items.map((e) => e.toJson()).toList(),
        'subtotal': subtotal,
        'shipping_cost': shippingCost,
        'discount': discount,
        'total': total,
        'payment_method': paymentMethod,
        'payment_bank': paymentBank ?? '',
        'shipping_address': shippingAddress.toJson(),
        'notes': notes ?? '',
      };
      final order = await remoteDataSource.createOrder(_userId!, body);
      return Right(order);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
