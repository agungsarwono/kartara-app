import 'package:dartz/dartz.dart';
import 'package:pocketbase/pocketbase.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/address.dart';
import '../../domain/repositories/address_repository.dart';
import '../datasources/address_remote_data_source.dart';

class AddressRepositoryImpl implements AddressRepository {
  final AddressRemoteDataSource remoteDataSource;
  final PocketBase pb;

  AddressRepositoryImpl({required this.remoteDataSource, required this.pb});

  String? get _userId => pb.authStore.record?.id;

  @override
  Future<Either<Failure, List<Address>>> getAddresses() async {
    try {
      if (_userId == null) return const Left(AuthFailure('User not logged in'));
      final addresses = await remoteDataSource.getAddresses(_userId!);
      return Right(addresses);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Address>> createAddress(Address address) async {
    try {
      if (_userId == null) return const Left(AuthFailure('User not logged in'));
      final created = await remoteDataSource.createAddress(_userId!, address);
      return Right(created);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Address>> updateAddress(Address address) async {
    try {
      final updated = await remoteDataSource.updateAddress(address);
      return Right(updated);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteAddress(String id) async {
    try {
      await remoteDataSource.deleteAddress(id);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> setDefault(String id) async {
    try {
      if (_userId == null) return const Left(AuthFailure('User not logged in'));
      await remoteDataSource.setDefault(_userId!, id);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
