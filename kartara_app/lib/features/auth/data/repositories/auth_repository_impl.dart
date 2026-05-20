import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;

  AuthRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, void>> login(String email, String password) async {
    try {
      await remoteDataSource.login(email, password);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, User>> register(String name, String email, String password) async {
    try {
      final record = await remoteDataSource.register(name, email, password);
      final user = User(
        id: record.id,
        name: record.getStringValue('name'),
        email: record.getStringValue('email'),
        role: record.getStringValue('role'),
        avatar: record.getStringValue('avatar'),
        phone: record.getStringValue('phone'),
      );
      return Right(user);
    } catch (e) {
      return Left(AuthFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      remoteDataSource.logout();
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, User?>> getCachedUser() async {
    try {
      final record = remoteDataSource.getCurrentUser();
      if (record != null) {
        final user = User(
          id: record.id,
          name: record.getStringValue('name'),
          email: record.getStringValue('email'),
          role: record.getStringValue('role'),
          avatar: record.getStringValue('avatar'),
          phone: record.getStringValue('phone'),
        );
        return Right(user);
      }
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }
}
