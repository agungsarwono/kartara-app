import 'package:dartz/dartz.dart' hide Order;
import '../../../../core/errors/failures.dart';
import '../entities/order.dart';

abstract class OrderRepository {
  Future<Either<Failure, List<Order>>> getOrders();
  Future<Either<Failure, Order>> getOrderById(String id);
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
  });
}
