import 'package:equatable/equatable.dart';

class OrderItem {
  final String productId;
  final String name;
  final int qty;
  final double price;
  final int weight;

  const OrderItem({
    required this.productId,
    required this.name,
    required this.qty,
    required this.price,
    required this.weight,
  });

  Map<String, dynamic> toJson() => {
    'product_id': productId,
    'name': name,
    'qty': qty,
    'price': price,
    'weight': weight,
  };

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
    productId: json['product_id'] ?? '',
    name: json['name'] ?? '',
    qty: json['qty'] ?? 0,
    price: (json['price'] as num?)?.toDouble() ?? 0,
    weight: json['weight'] ?? 0,
  );
}

class ShippingAddress {
  final String name;
  final String phone;
  final String address;
  final String city;
  final String province;
  final String postalCode;

  const ShippingAddress({
    required this.name,
    required this.phone,
    required this.address,
    required this.city,
    required this.province,
    required this.postalCode,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'phone': phone,
    'address': address,
    'city': city,
    'province': province,
    'postal_code': postalCode,
  };

  factory ShippingAddress.fromJson(Map<String, dynamic> json) => ShippingAddress(
    name: json['name'] ?? '',
    phone: json['phone'] ?? '',
    address: json['address'] ?? '',
    city: json['city'] ?? '',
    province: json['province'] ?? '',
    postalCode: json['postal_code'] ?? '',
  );

  String get fullAddress => '$address, $city, $province $postalCode';
}

class Order extends Equatable {
  final String id;
  final String orderNumber;
  final List<OrderItem> items;
  final double subtotal;
  final double shippingCost;
  final double discount;
  final double total;
  final String status;
  final String paymentMethod;
  final String? paymentBank;
  final String paymentStatus;
  final ShippingAddress shippingAddress;
  final String? courier;
  final String? trackingNumber;
  final String? notes;
  final DateTime? estimatedArrival;
  final DateTime createdAt;

  const Order({
    required this.id,
    required this.orderNumber,
    required this.items,
    required this.subtotal,
    required this.shippingCost,
    required this.discount,
    required this.total,
    required this.status,
    required this.paymentMethod,
    this.paymentBank,
    required this.paymentStatus,
    required this.shippingAddress,
    this.courier,
    this.trackingNumber,
    this.notes,
    this.estimatedArrival,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, orderNumber, status, paymentStatus, total];
}
