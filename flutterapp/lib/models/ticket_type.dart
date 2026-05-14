class TicketType {
  final int    id;
  final int    eventId;
  final String name;
  final double price;
  final int    quantity;
  final int    available;

  const TicketType({
    required this.id,
    required this.eventId,
    required this.name,
    required this.price,
    required this.quantity,
    required this.available,
  });

  bool get isSoldOut => available <= 0;

  factory TicketType.fromJson(Map<String, dynamic> json) => TicketType(
        id:        json['id']        as int,
        eventId:   json['event_id']  as int,
        name:      json['name']      as String,
        price:     double.parse(json['price'].toString()),
        quantity:  json['quantity']  as int,
        available: json['available'] as int,
      );
}
