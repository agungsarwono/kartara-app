import 'dart:convert';
import 'package:pocketbase/pocketbase.dart';
import '../../domain/entities/order.dart';

class OrderModel extends Order {
  const OrderModel({
    required super.id,
    required super.orderNumber,
    required super.items,
    required super.subtotal,
    required super.shippingCost,
    required super.discount,
    required super.total,
    required super.status,
    required super.paymentMethod,
    super.paymentBank,
    required super.paymentStatus,
    required super.shippingAddress,
    super.courier,
    super.trackingNumber,
    super.notes,
    super.estimatedArrival,
    required super.createdAt,
  });

  factory OrderModel.fromRecord(RecordModel record) {
    // Parse items JSON
    final itemsRaw = record.get<List<dynamic>>('items');
    final items = itemsRaw.map((e) {
      if (e is String) return OrderItem.fromJson(jsonDecode(e));
      return OrderItem.fromJson(Map<String, dynamic>.from(e));
    }).toList();

    // Parse shipping_address JSON
    final addrRaw = record.get<dynamic>('shipping_address');
    ShippingAddress addr;
    if (addrRaw is String) {
      addr = ShippingAddress.fromJson(jsonDecode(addrRaw));
    } else {
      addr = ShippingAddress.fromJson(Map<String, dynamic>.from(addrRaw ?? {}));
    }

    return OrderModel(
      id: record.id,
      orderNumber: record.getStringValue('order_number'),
      items: items,
      subtotal: record.getDoubleValue('subtotal'),
      shippingCost: record.getDoubleValue('shipping_cost'),
      discount: record.getDoubleValue('discount'),
      total: record.getDoubleValue('total'),
      status: record.getStringValue('status'),
      paymentMethod: record.getStringValue('payment_method'),
      paymentBank: record.getStringValue('payment_bank'),
      paymentStatus: record.getStringValue('payment_status'),
      shippingAddress: addr,
      courier: record.getStringValue('courier'),
      trackingNumber: record.getStringValue('tracking_number'),
      notes: record.getStringValue('notes'),
      createdAt: DateTime.tryParse(record.get<String>('created')) ?? DateTime.now(),
    );
  }
}
