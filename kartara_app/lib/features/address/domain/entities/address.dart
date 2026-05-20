import 'package:equatable/equatable.dart';

class Address extends Equatable {
  final String id;
  final String label;
  final String recipientName;
  final String phone;
  final String address;
  final String city;
  final String province;
  final String postalCode;
  final bool isDefault;

  const Address({
    required this.id,
    required this.label,
    required this.recipientName,
    required this.phone,
    required this.address,
    required this.city,
    required this.province,
    required this.postalCode,
    this.isDefault = false,
  });

  String get shortAddress => '$address, $city, $province $postalCode';

  @override
  List<Object?> get props => [
        id, label, recipientName, phone, address,
        city, province, postalCode, isDefault,
      ];
}
