import 'package:flutter/foundation.dart';
import '../models/order.dart';
import '../services/api_service.dart';
import '../services/order_service.dart';
import '../utils/constants.dart';

enum OrderStatus { idle, loading, success, error }

class OrderProvider extends ChangeNotifier {
  OrderStatus            _status          = OrderStatus.idle;
  List<Order>            _orders          = [];
  Map<String, dynamic>?  _lastOrderResult;
  String?                _errorMessage;

  OrderStatus           get status          => _status;
  List<Order>           get orders          => _orders;
  Map<String, dynamic>? get lastOrderResult => _lastOrderResult;
  String?               get errorMessage    => _errorMessage;

  /// Returns true on success; caller should navigate to confirmation screen.
  Future<bool> placeOrder({
    required String              token,
    required List<Map<String, int>> items,
  }) async {
    _status       = OrderStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _lastOrderResult = await OrderService(token: token).createOrder(items);
      _status = OrderStatus.success;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _status       = OrderStatus.error;
      _errorMessage = e.message;
      notifyListeners();
      return false;
    } catch (_) {
      _status       = OrderStatus.error;
      _errorMessage = kServerError;
      notifyListeners();
      return false;
    }
  }

  Future<void> loadOrders(String token) async {
    _status       = OrderStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _orders = await OrderService(token: token).getOrders();
      _status = OrderStatus.success;
    } on ApiException catch (e) {
      _status       = OrderStatus.error;
      _errorMessage = e.message;
    } catch (_) {
      _status       = OrderStatus.error;
      _errorMessage = kServerError;
    }
    notifyListeners();
  }

  void resetStatus() {
    _status       = OrderStatus.idle;
    _errorMessage = null;
    notifyListeners();
  }
}
