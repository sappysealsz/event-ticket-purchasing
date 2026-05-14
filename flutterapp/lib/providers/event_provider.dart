import 'package:flutter/foundation.dart';
import '../models/event.dart';
import '../services/api_service.dart';
import '../services/event_service.dart';
import '../utils/constants.dart';

enum EventStatus { idle, loading, success, error }

class EventProvider extends ChangeNotifier {
  EventStatus  _status        = EventStatus.idle;
  List<Event>  _events        = [];
  Event?       _selectedEvent;
  String?      _errorMessage;
  String?      _token;

  EventStatus  get status        => _status;
  List<Event>  get events        => _events;
  Event?       get selectedEvent => _selectedEvent;
  String?      get errorMessage  => _errorMessage;

  void setToken(String? token) => _token = token;

  Future<void> loadEvents() async {
    _status       = EventStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _events = await EventService(token: _token).getEvents();
      _status = EventStatus.success;
    } on ApiException catch (e) {
      _status       = EventStatus.error;
      _errorMessage = e.message;
    } catch (_) {
      _status       = EventStatus.error;
      _errorMessage = kServerError;
    }
    notifyListeners();
  }

  Future<void> loadEvent(int id) async {
    _status       = EventStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _selectedEvent = await EventService(token: _token).getEvent(id);
      _status        = EventStatus.success;
    } on ApiException catch (e) {
      _status       = EventStatus.error;
      _errorMessage = e.message;
    } catch (_) {
      _status       = EventStatus.error;
      _errorMessage = kServerError;
    }
    notifyListeners();
  }
}
