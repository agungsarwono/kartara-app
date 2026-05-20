import 'package:equatable/equatable.dart';
import '../../domain/entities/order.dart';

abstract class OrderEvent extends Equatable {
  const OrderEvent();
  @override
  List<Object?> get props => [];
}

class LoadOrders extends OrderEvent {}

class LoadOrderDetail extends OrderEvent {
  final String id;
  const LoadOrderDetail(this.id);
  @override
  List<Object?> get props => [id];
}

class PlaceOrder extends OrderEvent {
  final List<OrderItem> items;
  final double subtotal;
  final double shippingCost;
  final double discount;
  final double total;
  final String paymentMethod;
  final String? paymentBank;
  final ShippingAddress shippingAddress;
  final String? notes;

  const PlaceOrder({
    required this.items,
    required this.subtotal,
    required this.shippingCost,
    required this.discount,
    required this.total,
    required this.paymentMethod,
    this.paymentBank,
    required this.shippingAddress,
    this.notes,
  });

  @override
  List<Object?> get props => [items, total, paymentMethod];
}
