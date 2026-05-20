import 'package:get_it/get_it.dart';
import 'package:pocketbase/pocketbase.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'features/auth/data/datasources/auth_remote_data_source.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';

import 'features/product/data/datasources/product_local_data_source.dart';
import 'features/product/data/datasources/product_remote_data_source.dart';
import 'features/product/domain/repositories/product_repository.dart';
import 'features/product/data/repositories/product_repository_impl.dart';
import 'features/product/presentation/bloc/product_bloc.dart';

import 'features/cart/data/datasources/cart_remote_data_source.dart';
import 'features/cart/domain/repositories/cart_repository.dart';
import 'features/cart/data/repositories/cart_repository_impl.dart';
import 'features/cart/presentation/bloc/cart_bloc.dart';

import 'features/chat/data/datasources/chat_remote_data_source.dart';
import 'features/chat/domain/repositories/chat_repository.dart';
import 'features/chat/data/repositories/chat_repository_impl.dart';
import 'features/chat/presentation/bloc/chat_bloc.dart';

import 'features/address/data/datasources/address_remote_data_source.dart';
import 'features/address/domain/repositories/address_repository.dart';
import 'features/address/data/repositories/address_repository_impl.dart';
import 'features/address/presentation/bloc/address_bloc.dart';

import 'features/order/data/datasources/order_remote_data_source.dart';
import 'features/order/domain/repositories/order_repository.dart';
import 'features/order/data/repositories/order_repository_impl.dart';
import 'features/order/presentation/bloc/order_bloc.dart';

final GetIt sl = GetIt.instance;

Future<void> configureDependencies() async {
  // External
  final pb = PocketBase('http://127.0.0.1:8090');
  sl.registerLazySingleton<PocketBase>(() => pb);
  
  const secureStorage = FlutterSecureStorage();
  sl.registerLazySingleton<FlutterSecureStorage>(() => secureStorage);

  // Auth Feature
  sl.registerLazySingleton<AuthRemoteDataSource>(() => AuthRemoteDataSourceImpl(sl()));
  sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl()));
  sl.registerFactory(() => AuthBloc(sl()));

  // Product Feature
  sl.registerLazySingleton<ProductLocalDataSource>(() => ProductLocalDataSourceImpl());
  sl.registerLazySingleton<ProductRemoteDataSource>(() => ProductRemoteDataSourceImpl(sl()));
  sl.registerLazySingleton<ProductRepository>(() => ProductRepositoryImpl(
    remoteDataSource: sl(),
    localDataSource: sl(),
  ));
  sl.registerFactory(() => ProductBloc(sl()));

  // Cart Feature
  sl.registerLazySingleton<CartRemoteDataSource>(() => CartRemoteDataSourceImpl(sl()));
  sl.registerLazySingleton<CartRepository>(() => CartRepositoryImpl(
    remoteDataSource: sl(),
    pb: sl(),
  ));
  sl.registerFactory(() => CartBloc(sl()));

  // Chat Feature
  sl.registerLazySingleton<ChatRemoteDataSource>(() => ChatRemoteDataSourceImpl(sl()));
  sl.registerLazySingleton<ChatRepository>(() => ChatRepositoryImpl(
    remoteDataSource: sl(),
    pb: sl(),
  ));
  sl.registerFactory(() => ChatBloc(sl()));

  // Address Feature
  sl.registerLazySingleton<AddressRemoteDataSource>(() => AddressRemoteDataSourceImpl(sl()));
  sl.registerLazySingleton<AddressRepository>(() => AddressRepositoryImpl(
    remoteDataSource: sl(),
    pb: sl(),
  ));
  sl.registerFactory(() => AddressBloc(sl()));

  // Order Feature
  sl.registerLazySingleton<OrderRemoteDataSource>(() => OrderRemoteDataSourceImpl(sl()));
  sl.registerLazySingleton<OrderRepository>(() => OrderRepositoryImpl(
    remoteDataSource: sl(),
    pb: sl(),
  ));
  sl.registerFactory(() => OrderBloc(sl()));
}
