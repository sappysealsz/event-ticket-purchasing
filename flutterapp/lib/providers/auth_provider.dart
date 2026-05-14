import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../utils/constants.dart';

enum AuthStatus { idle, loading, authenticated, unauthenticated, error }

class AuthProvider extends ChangeNotifier {
  static const _storage = FlutterSecureStorage();
  final _service = AuthService();

  AuthStatus _status       = AuthStatus.idle;
  User?      _user;
  String?    _errorMessage;

  AuthStatus get status       => _status;
  User?      get user         => _user;
  String?    get errorMessage => _errorMessage;
  bool       get isAuthenticated => _status == AuthStatus.authenticated;

  /// Called once at app startup — restores session from secure storage.
  Future<void> initialize() async {
    _status = AuthStatus.idle;
    notifyListeners();

    try {
      final token = await _storage.read(key: kJwtKey);
      if (token == null) {
        _status = AuthStatus.unauthenticated;
        notifyListeners();
        return;
      }

      final id    = await _storage.read(key: kUserIdKey);
      final name  = await _storage.read(key: kUserNameKey);
      final email = await _storage.read(key: kUserEmailKey);

      if (id != null && name != null && email != null) {
        _user   = User(id: int.parse(id), name: name, email: email, token: token);
        _status = AuthStatus.authenticated;
      } else {
        await _storage.deleteAll();
        _status = AuthStatus.unauthenticated;
      }
    } catch (_) {
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _setLoading();
    try {
      final user = await _service.register(name: name, email: email, password: password);
      await _persistUser(user);
      _user   = user;
      _status = AuthStatus.authenticated;
    } on ApiException catch (e) {
      _setError(e.statusCode == 401 ? kUnauthorizedError : e.message);
    } catch (_) {
      _setError(kServerError);
    }
    notifyListeners();
  }

  Future<void> login({required String email, required String password}) async {
    _setLoading();
    try {
      final user = await _service.login(email: email, password: password);
      await _persistUser(user);
      _user   = user;
      _status = AuthStatus.authenticated;
    } on ApiException catch (e) {
      _setError(e.message);
    } catch (_) {
      _setError(kServerError);
    }
    notifyListeners();
  }

  Future<void> logout() async {
    await _storage.deleteAll();
    _user   = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    if (_status == AuthStatus.error) _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  // ─── Private helpers ───────────────────────────────────────────────────────

  Future<void> _persistUser(User user) async {
    await _storage.write(key: kJwtKey,       value: user.token);
    await _storage.write(key: kUserIdKey,    value: user.id.toString());
    await _storage.write(key: kUserNameKey,  value: user.name);
    await _storage.write(key: kUserEmailKey, value: user.email);
  }

  void _setLoading() {
    _status       = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();
  }

  void _setError(String message) {
    _status       = AuthStatus.error;
    _errorMessage = message;
  }
}

// Expose so screens don't need an extra import.
const kUnauthorizedError = 'Session expired. Please log in again.';
