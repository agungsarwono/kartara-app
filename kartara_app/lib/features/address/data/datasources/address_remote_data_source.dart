import 'package:pocketbase/pocketbase.dart';
import '../models/address_model.dart';
import '../../domain/entities/address.dart';

abstract class AddressRemoteDataSource {
  Future<List<AddressModel>> getAddresses(String userId);
  Future<AddressModel> createAddress(String userId, Address address);
  Future<AddressModel> updateAddress(Address address);
  Future<void> deleteAddress(String id);
  Future<void> setDefault(String userId, String id);
}

class AddressRemoteDataSourceImpl implements AddressRemoteDataSource {
  final PocketBase pb;

  AddressRemoteDataSourceImpl(this.pb);

  @override
  Future<List<AddressModel>> getAddresses(String userId) async {
    final result = await pb.collection('addresses').getFullList(
      filter: 'user = "$userId"',
      sort: '-is_default',
    );
    return result.map((e) => AddressModel.fromRecord(e)).toList();
  }

  @override
  Future<AddressModel> createAddress(String userId, Address address) async {
    final body = (address as AddressModel).toJson();
    body['user'] = userId;
    final record = await pb.collection('addresses').create(body: body);
    return AddressModel.fromRecord(record);
  }

  @override
  Future<AddressModel> updateAddress(Address address) async {
    final body = (address as AddressModel).toJson();
    final record = await pb.collection('addresses').update(address.id, body: body);
    return AddressModel.fromRecord(record);
  }

  @override
  Future<void> deleteAddress(String id) async {
    await pb.collection('addresses').delete(id);
  }

  @override
  Future<void> setDefault(String userId, String id) async {
    // First, unset all defaults for this user
    final all = await pb.collection('addresses').getFullList(
      filter: 'user = "$userId" && is_default = true',
    );
    for (final addr in all) {
      await pb.collection('addresses').update(addr.id, body: {'is_default': false});
    }
    // Then set the chosen one
    await pb.collection('addresses').update(id, body: {'is_default': true});
  }
}
