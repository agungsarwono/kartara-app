import 'package:pocketbase/pocketbase.dart';
import 'package:injectable/injectable.dart';

abstract class AuthRemoteDataSource {
  Future<void> login(String email, String password);
  Future<RecordModel> register(String name, String email, String password);
  void logout();
  RecordModel? getCurrentUser();
}

@LazySingleton(as: AuthRemoteDataSource)
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final PocketBase pb;

  AuthRemoteDataSourceImpl(this.pb);

  @override
  Future<void> login(String email, String password) async {
    try {
      await pb.collection('users').authWithPassword(email, password);
    } catch (e) {
      throw Exception('Gagal masuk: Email atau password salah.');
    }
  }

  @override
  Future<RecordModel> register(String name, String email, String password) async {
    try {
      final body = {
        'username': email.split('@')[0],
        'email': email,
        'emailVisibility': true,
        'password': password,
        'passwordConfirm': password,
        'name': name,
      };
      
      final record = await pb.collection('users').create(body: body);
      // Auto login after register
      await pb.collection('users').authWithPassword(email, password);
      return record;
    } catch (e) {
      throw Exception('Gagal mendaftar: Email mungkin sudah digunakan.');
    }
  }

  @override
  void logout() {
    pb.authStore.clear();
  }

  @override
  RecordModel? getCurrentUser() {
    if (pb.authStore.isValid && pb.authStore.model is RecordModel) {
      return pb.authStore.model as RecordModel;
    }
    return null;
  }
}
