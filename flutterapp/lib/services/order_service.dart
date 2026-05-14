import '../models/order.dart';
import 'api_service.dart';

class OrderService {
  final String token;
  OrderService({required this.token});

  Future<Map<String, dynamic>> createOrder(List<Map<String, int>> items) async {
    final response = await ApiService(token: token).post('/orders', {'items': items});
    return response['data'] as Map<String, dynamic>;
  }

  Future<List<Order>> getOrders() async {
    final response = await ApiService(token: token).get('/orders');
    final data = response['data'] as List<dynamic>;
    return data
        .map((o) => Order.fromJson(o as Map<String, dynamic>))
        .toList();
  }

  Future<Order> getOrder(int id) async {
    final response = await ApiService(token: token).get('/orders/$id');
    return Order.fromJson(response['data'] as Map<String, dynamic>);
  }
}
