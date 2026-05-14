import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/order_provider.dart';
import '../providers/ticket_provider.dart';
import '../utils/constants.dart';
import 'confirmation_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  bool _submitting = false;

  Future<void> _confirmPurchase() async {
    if (_submitting) return; // prevent double-tap
    setState(() => _submitting = true);

    final auth          = context.read<AuthProvider>();
    final ticketProv    = context.read<TicketProvider>();
    final orderProv     = context.read<OrderProvider>();
    final token         = auth.user?.token ?? '';
    final items         = ticketProv.orderItems;

    final success = await orderProv.placeOrder(token: token, items: items);

    if (!mounted) return;

    if (success) {
      final result = orderProv.lastOrderResult!;
      ticketProv.clearSelections();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ConfirmationScreen(
            orderId:     result['order_id'] as int,
            totalAmount: double.parse(result['total'].toString()),
          ),
        ),
      );
    } else {
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(orderProv.errorMessage ?? kServerError),
          backgroundColor: kErrorColor,
        ),
      );
      orderProv.resetStatus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ticketProv = context.watch<TicketProvider>();

    return Scaffold(
      backgroundColor: kSurfaceColor,
      appBar: AppBar(
        backgroundColor: kPrimaryColor,
        foregroundColor: Colors.white,
        title: const Text('Review Order'),
      ),
      body: ticketProv.orderItems.isEmpty
          ? const Center(
              child: Text('Your cart is empty.',
                  style: TextStyle(color: Colors.grey, fontSize: 16)),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 120),
              children: [
                const Text(
                  'Order Summary',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                ),
                const SizedBox(height: 12),
                ...ticketProv.ticketTypes
                    .where((t) => (ticketProv.quantities[t.id] ?? 0) > 0)
                    .map((t) {
                  final qty      = ticketProv.quantities[t.id]!;
                  final subtotal = t.price * qty;
                  return Card(
                    elevation: 0,
                    margin: const EdgeInsets.only(bottom: 10),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      title: Text(t.name,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(
                        '\$${t.price.toStringAsFixed(2)} × $qty',
                        style: const TextStyle(color: Colors.grey),
                      ),
                      trailing: Text(
                        '\$${subtotal.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: kPrimaryColor,
                        ),
                      ),
                    ),
                  );
                }),
                const Divider(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 18)),
                    Text(
                      '\$${ticketProv.totalPrice.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 22,
                        color: kPrimaryColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                // Mock payment notice
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade50,
                    border: Border.all(color: Colors.amber.shade200),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: const [
                      Icon(Icons.info_outline, color: Colors.amber),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'This is a mock payment — no real charge will occur.',
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        color: Colors.white,
        child: SafeArea(
          child: ElevatedButton(
            onPressed: _submitting ? null : _confirmPurchase,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: _submitting
                ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2.5),
                  )
                : Text(
                    'Confirm Purchase — \$${ticketProv.totalPrice.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 16),
                  ),
          ),
        ),
      ),
    );
  }
}
