import 'package:flutter/material.dart';
import '../utils/constants.dart';

class ConfirmationScreen extends StatelessWidget {
  final int    orderId;
  final double totalAmount;

  const ConfirmationScreen({
    super.key,
    required this.orderId,
    required this.totalAmount,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kSurfaceColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              // Success icon
              Container(
                width: 100,
                height: 100,
                decoration: const BoxDecoration(
                  color: kSuccessColor,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_rounded,
                    size: 60, color: Colors.white),
              ),
              const SizedBox(height: 28),
              const Text(
                'Order Confirmed!',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: kSuccessColor,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Your tickets are on their way.',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 36),
              // Order detail card
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      _DetailRow(
                        label: 'Reference #',
                        value: '#$orderId',
                        bold: true,
                      ),
                      const Divider(height: 24),
                      _DetailRow(
                        label: 'Amount Paid',
                        value: '\$${totalAmount.toStringAsFixed(2)}',
                        bold: true,
                        valueColor: kPrimaryColor,
                      ),
                      const Divider(height: 24),
                      _DetailRow(
                        label: 'Status',
                        value: 'Paid',
                        bold: false,
                        valueColor: kSuccessColor,
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () =>
                      Navigator.of(context).popUntil((route) => route.isFirst),
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Back to Events',
                      style: TextStyle(fontSize: 16)),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String  label;
  final String  value;
  final bool    bold;
  final Color?  valueColor;

  const _DetailRow({
    required this.label,
    required this.value,
    required this.bold,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(color: Colors.grey, fontSize: 14)),
        Text(
          value,
          style: TextStyle(
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            fontSize: 15,
            color: valueColor ?? Colors.black87,
          ),
        ),
      ],
    );
  }
}
