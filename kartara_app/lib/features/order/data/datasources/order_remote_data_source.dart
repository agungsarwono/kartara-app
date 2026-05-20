import 'dart:math';
import 'package:pocketbase/pocketbase.dart';
import '../models/order_model.dart';

abstract class OrderRemoteDataSource {
  Future<List<OrderModel>> getOrders(String userId);
  Future<OrderModel> getOrderById(String id);
  Future<OrderModel> createOrder(String userId, Map<String, dynamic> body);
}

class OrderRemoteDataSourceImpl implements OrderRemoteDataSource {
  final PocketBase pb;

  OrderRemoteDataSourceImpl(this.pb);

  @override
  Future<List<OrderModel>> getOrders(String userId) async {
    final result = await pb.collection('orders').getFullList(
      filter: 'user = "$userId"',
    );
    return result.map((e) => OrderModel.fromRecord(e)).toList();
  }

  @override
  Future<OrderModel> getOrderById(String id) async {
    final record = await pb.collection('orders').getOne(id);
    return OrderModel.fromRecord(record);
  }

  @override
  Future<OrderModel> createOrder(String userId, Map<String, dynamic> body) async {
    // Generate order number: KRK-XXXX-YYY
    final rng = Random();
    final num1 = rng.nextInt(9000) + 1000;
    final num2 = rng.nextInt(900) + 100;
    body['order_number'] = 'KRK-$num1-$num2';
    body['user'] = userId;
    body['status'] = 'pending';
    body['payment_status'] = 'menunggu';

    final record = await pb.collection('orders').create(body: body);
    return OrderModel.fromRecord(record);
  }
}
