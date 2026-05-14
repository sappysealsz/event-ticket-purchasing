import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/ticket_type.dart';
import '../providers/ticket_provider.dart';
import '../utils/constants.dart';

class TicketSelector extends StatelessWidget {
  final TicketType ticket;
  const TicketSelector({super.key, required this.ticket});

  @override
  Widget build(BuildContext context) {
    return Consumer<TicketProvider>(
      builder: (context, provider, _) {
        final qty          = provider.getQuantity(ticket.id);
        final canIncrement = !ticket.isSoldOut && qty < ticket.available;
        final canDecrement = qty > 0;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(
              color: ticket.isSoldOut
                  ? Colors.grey.shade300
                  : qty > 0
                      ? kPrimaryColor
                      : kPrimaryColor.withValues(alpha: 0.35),
              width: qty > 0 ? 2 : 1,
            ),
            borderRadius: BorderRadius.circular(12),
            color: ticket.isSoldOut ? Colors.grey.shade50 : Colors.white,
          ),
          child: Column(
            children: [
              Row(
                children: [
                  // Name + price
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ticket.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '\$${ticket.price.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: kPrimaryColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Controls or sold-out chip
                  if (ticket.isSoldOut)
                    const Chip(
                      label: Text(
                        'Sold Out',
                        style: TextStyle(fontSize: 12),
                      ),
                      backgroundColor: Colors.grey,
                      labelStyle: TextStyle(color: Colors.white),
                    )
                  else
                    Row(
                      children: [
                        _CircleButton(
                          icon: Icons.remove,
                          enabled: canDecrement,
                          onTap: () => provider.decrement(ticket.id),
                        ),
                        SizedBox(
                          width: 36,
                          child: Text(
                            '$qty',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        _CircleButton(
                          icon: Icons.add,
                          enabled: canIncrement,
                          onTap: () => provider.increment(ticket.id),
                        ),
                      ],
                    ),
                ],
              ),
              // Low-stock warning
              if (!ticket.isSoldOut && ticket.available <= 10) ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.warning_amber, size: 14, color: Colors.orange),
                    const SizedBox(width: 4),
                    Text(
                      'Only ${ticket.available} left!',
                      style: const TextStyle(
                        color: Colors.orange,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _CircleButton extends StatelessWidget {
  final IconData     icon;
  final bool         enabled;
  final VoidCallback onTap;

  const _CircleButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: enabled ? kPrimaryColor : Colors.grey.shade300,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 16, color: Colors.white),
      ),
    );
  }
}
