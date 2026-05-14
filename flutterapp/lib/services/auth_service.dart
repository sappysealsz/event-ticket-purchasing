import '../models/user.dart';
import 'api_service.dart';

class AuthService {
  Future<User> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await const ApiService().post('/auth/register', {
      'name':     name,
      'email':    email,
      'password': password,
    });
    final data = response['data'] as Map<String, dynamic>;
    return User.fromJson(data, data['token'] as String);
  }

  Future<User> login({required String email, required String password}) async {
    final response = await const ApiService().post('/auth/login', {
      'email':    email,
      'password': password,
    });
    final data = response['data'] as Map<String, dynamic>;
    return User.fromJson(data, data['token'] as String);
  }
}
