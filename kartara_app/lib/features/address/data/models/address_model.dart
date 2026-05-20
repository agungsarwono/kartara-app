import 'package:pocketbase/pocketbase.dart';
import '../../domain/entities/address.dart';

class AddressModel extends Address {
  const AddressModel({
    required super.id,
    required super.label,
    required super.recipientName,
    required super.phone,
    required super.address,
    required super.city,
    required super.province,
    required super.postalCode,
    super.isDefault,
  });

  factory AddressModel.fromRecord(RecordModel record) {
    return AddressModel(
      id: record.id,
      label: record.getStringValue('label'),
      recipientName: record.getStringValue('recipient_name'),
      phone: record.getStringValue('phone'),
      address: record.getStringValue('address'),
      city: record.getStringValue('city'),
      province: record.getStringValue('province'),
      postalCode: record.getStringValue('postal_code'),
      isDefault: record.getBoolValue('is_default'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'label': label,
      'recipient_name': recipientName,
      'phone': phone,
      'address': address,
      'city': city,
      'province': province,
      'postal_code': postalCode,
      'is_default': isDefault,
    };
  }
}
