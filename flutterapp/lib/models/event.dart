import 'ticket_type.dart';

class Event {
  final int            id;
  final String         title;
  final String         description;
  final String         location;
  final DateTime       eventDate;
  final String         imageUrl;
  final double?        minPrice;
  final List<TicketType> ticketTypes;

  const Event({
    required this.id,
    required this.title,
    required this.description,
    required this.location,
    required this.eventDate,
    required this.imageUrl,
    this.minPrice,
    this.ticketTypes = const [],
  });

  factory Event.fromJson(Map<String, dynamic> json) => Event(
        id:          json['id']          as int,
        title:       json['title']       as String,
        description: (json['description'] as String?) ?? '',
        location:    (json['location']    as String?) ?? '',
        eventDate:   DateTime.parse(json['event_date'] as String),
        imageUrl:    (json['image_url']   as String?) ?? '',
        minPrice:    json['min_price'] != null
            ? double.parse(json['min_price'].toString())
            : null,
        ticketTypes: (json['ticket_types'] as List<dynamic>?)
                ?.map((t) => TicketType.fromJson(t as Map<String, dynamic>))
                .toList() ??
            const [],
      );
}
