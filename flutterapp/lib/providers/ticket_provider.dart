import 'package:flutter/foundation.dart';
import '../models/ticket_type.dart';

class TicketProvider extends ChangeNotifier {
  final Map<int, int> _quantities = {};
  List<TicketType>    _ticketTypes = [];

  List<TicketType>    get ticketTypes => _ticketTypes;
  Map<int, int>       get quantities  => Map.unmodifiable(_quantities);

  double get totalPrice {
    var total = 0.0;
    for (final t in _ticketTypes) {
      total += t.price * (_quantities[t.id] ?? 0);
    }
    return total;
  }

  /// Ordered list of items ready to POST to the orders API.
  List<Map<String, int>> get orderItems => _quantities.entries
      .where((e) => e.value > 0)
      .map((e) => {'ticket_type_id': e.key, 'quantity': e.value})
      .toList();

  bool get hasSelections => _quantities.values.any((q) => q > 0);

  int getQuantity(int ticketTypeId) => _quantities[ticketTypeId] ?? 0;

  void setTicketTypes(List<TicketType> types) {
    _ticketTypes = types;
    _quantities.clear();
    notifyListeners();
  }

  void increment(int ticketTypeId) {
    final ticket  = _ticketTypes.firstWhere((t) => t.id == ticketTypeId);
    final current = _quantities[ticketTypeId] ?? 0;
    if (current < ticket.available) {
      _quantities[ticketTypeId] = current + 1;
      notifyListeners();
    }
  }

  void decrement(int ticketTypeId) {
    final current = _quantities[ticketTypeId] ?? 0;
    if (current > 0) {
      _quantities[ticketTypeId] = current - 1;
      notifyListeners();
    }
  }

  void clearSelections() {
    _quantities.clear();
    notifyListeners();
  }
}
