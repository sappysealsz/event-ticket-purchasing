import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/order.dart';
import '../providers/auth_provider.dart';
import '../providers/order_provider.dart';
import '../utils/constants.dart';
import '../widgets/loading_widget.dart';
import '../widgets/app_error_widget.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadOrders());
  }

  void _loadOrders() {
    final token = context.read<AuthProvider>().user?.token ?? '';
    context.read<OrderProvider>().loadOrders(token);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kSurfaceColor,
      appBar: AppBar(
        backgroundColor: kPrimaryColor,
        foregroundColor: Colors.white,
        title: const Text('My Orders'),
      ),
      body: Consumer<OrderProvider>(
        builder: (context, provider, _) {
          switch (provider.status) {
            case OrderStatus.loading:
              return const LoadingWidget(message: 'Loading orders…');

            case OrderStatus.error:
              return AppErrorWidget(
                message: provider.errorMessage ?? kServerError,
                onRetry: _loadOrders,
              );

            case OrderStatus.success when provider.orders.isEmpty:
              return const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.receipt_long, size: 64, color: Colors.grey),
                    SizedBox(height: 16),
                    Text('No orders yet.',
                        style:
                            TextStyle(color: Colors.grey, fontSize: 16)),
                    SizedBox(height: 8),
                    Text('Your ticket purchases will appear here.',
                        style:
                            TextStyle(color: Colors.grey, fontSize: 13)),
                  ],
                ),
              );

            default:
              return RefreshIndicator(
                onRefresh: () => context
                    .read<OrderProvider>()
                    .loadOrders(
                        context.read<AuthProvider>().user?.token ?? ''),
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  itemCount: provider.orders.length,
                  itemBuilder: (context, i) =>
                      _OrderCard(order: provider.orders[i]),
                ),
              );
          }
        },
      ),
    );
  }
}

// ─── Order card ───────────────────────────────────────────────────────────────

class _OrderCard extends StatelessWidget {
  final Order order;
  const _OrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final statusColor = order.status == 'paid'
        ? kSuccessColor
        : order.status == 'cancelled'
            ? kErrorColor
            : Colors.orange;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 0,
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ExpansionTile(
        tilePadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
        childrenPadding:
            const EdgeInsets.fromLTRB(18, 0, 18, 16),
        leading: Container(
          width: 44,
          height: 44,
          decoration: const BoxDecoration(
            color: kPrimaryColor,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.receipt_outlined,
              color: Colors.white, size: 22),
        ),
        title: Text(
          'Order #${order.id}',
          style: const TextStyle(
              fontWeight: FontWeight.bold, fontSize: 15),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              _formatDate(order.createdAt),
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: statusColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  order.status[0].toUpperCase() +
                      order.status.substring(1),
                  style: TextStyle(
                      color: statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ],
        ),
        trailing: Text(
          '\$${order.totalAmount.toStringAsFixed(2)}',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: kPrimaryColor,
          ),
        ),
        children: order.items.isEmpty
            ? const [
                Text('No item details available.',
                    style: TextStyle(color: Colors.grey)),
              ]
            : order.items.map((item) => _ItemRow(item: item)).toList(),
      ),
    );
  }

  String _formatDate(DateTime d) {
    const mon = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${mon[d.month - 1]} ${d.day}, ${d.year}';
  }
}

class _ItemRow extends StatelessWidget {
  final OrderItem item;
  const _ItemRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final name = item.ticketName ?? 'Ticket #${item.ticketTypeId}';
    final event = item.eventTitle;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          const Icon(Icons.confirmation_number_outlined,
              size: 16, color: Colors.grey),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 13)),
                if (event != null)
                  Text(event,
                      style: const TextStyle(
                          color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
          Text(
            '×${item.quantity}  \$${(item.unitPrice * item.quantity).toStringAsFixed(2)}',
            style: const TextStyle(
                color: Colors.grey, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
