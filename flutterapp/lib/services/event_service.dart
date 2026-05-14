import '../models/event.dart';
import 'api_service.dart';

class EventService {
  final String? token;
  EventService({this.token});

  Future<List<Event>> getEvents() async {
    final response = await ApiService(token: token).get('/events');
    final data = response['data'] as List<dynamic>;
    return data
        .map((e) => Event.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Event> getEvent(int id) async {
    final response = await ApiService(token: token).get('/events/$id');
    return Event.fromJson(response['data'] as Map<String, dynamic>);
  }
}
