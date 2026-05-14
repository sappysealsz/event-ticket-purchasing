class OrderItem {
  final int     id;
  final int     orderId;
  final int     ticketTypeId;
  final int     quantity;
  final double  unitPrice;
  final String? ticketName;
  final String? eventTitle;

  const OrderItem({
    required this.id,
    required this.orderId,
    required this.ticketTypeId,
    required this.quantity,
    required this.unitPrice,
    this.ticketName,
    this.eventTitle,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
        id:            json['id']             as int,
        orderId:       json['order_id']       as int,
        ticketTypeId:  json['ticket_type_id'] as int,
        quantity:      json['quantity']       as int,
        unitPrice:     double.parse(json['unit_price'].toString()),
        ticketName:    json['ticket_name']    as String?,
        eventTitle:    json['event_title']    as String?,
      );
}

class Order {
  final int           id;
  final int           userId;
  final double        totalAmount;
  final String        status;
  final DateTime      createdAt;
  final List<OrderItem> items;

  const Order({
    required this.id,
    required this.userId,
    required this.totalAmount,
    required this.status,
    required this.createdAt,
    this.items = const [],
  });

  factory Order.fromJson(Map<String, dynamic> json) => Order(
        id:          json['id']           as int,
        userId:      json['user_id']      as int,
        totalAmount: double.parse(json['total_amount'].toString()),
        status:      json['status']       as String,
        createdAt:   DateTime.parse(json['created_at'] as String),
        items:       (json['items'] as List<dynamic>?)
                ?.map((i) => OrderItem.fromJson(i as Map<String, dynamic>))
                .toList() ??
            const [],
      );
}
