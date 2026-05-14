import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/event.dart';
import '../providers/auth_provider.dart';
import '../providers/event_provider.dart';
import '../providers/ticket_provider.dart';
import '../utils/constants.dart';
import '../widgets/loading_widget.dart';
import '../widgets/app_error_widget.dart';
import '../widgets/ticket_selector.dart';
import 'checkout_screen.dart';

class EventDetailScreen extends StatefulWidget {
  final int eventId;
  const EventDetailScreen({super.key, required this.eventId});

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadEvent());
  }

  Future<void> _loadEvent() async {
    final auth   = context.read<AuthProvider>();
    final events = context.read<EventProvider>();
    events.setToken(auth.user?.token);
    await events.loadEvent(widget.eventId);

    if (mounted) {
      final event = context.read<EventProvider>().selectedEvent;
      if (event != null) {
        context.read<TicketProvider>().setTicketTypes(event.ticketTypes);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kSurfaceColor,
      body: Consumer<EventProvider>(
        builder: (context, provider, _) {
          if (provider.status == EventStatus.loading) {
            return const LoadingWidget(message: 'Loading event…');
          }
          if (provider.status == EventStatus.error) {
            return CustomScrollView(
              slivers: [
                SliverAppBar(
                  backgroundColor: kPrimaryColor,
                  foregroundColor: Colors.white,
                  pinned: true,
                ),
                SliverFillRemaining(
                  child: AppErrorWidget(
                    message: provider.errorMessage ?? kServerError,
                    onRetry: _loadEvent,
                  ),
                ),
              ],
            );
          }
          final event = provider.selectedEvent;
          if (event == null) return const SizedBox.shrink();
          return _EventContent(event: event);
        },
      ),
      // Checkout bottom bar — shown only when tickets are selected
      bottomNavigationBar: Consumer<TicketProvider>(
        builder: (context, ticketProvider, _) {
          if (!ticketProvider.hasSelections) return const SizedBox.shrink();
          return _CheckoutBar(ticketProvider: ticketProvider);
        },
      ),
    );
  }
}

// ─── Event content (CustomScrollView) ────────────────────────────────────────

class _EventContent extends StatelessWidget {
  final Event event;
  const _EventContent({required this.event});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        _buildSliverAppBar(),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              _MetaCard(event: event),
              const SizedBox(height: 20),
              _Section(title: 'About this event', body: event.description),
              const SizedBox(height: 20),
              _TicketSection(event: event),
            ]),
          ),
        ),
      ],
    );
  }

  SliverAppBar _buildSliverAppBar() => SliverAppBar(
        expandedHeight: 240,
        pinned: true,
        backgroundColor: kPrimaryColor,
        foregroundColor: Colors.white,
        flexibleSpace: FlexibleSpaceBar(
          title: Text(
            event.title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              shadows: [Shadow(blurRadius: 6, color: Colors.black45)],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          background: event.imageUrl.isNotEmpty
              ? Image.network(
                  event.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (ctx, err, st) =>
                      Container(color: kPrimaryColor),
                )
              : Container(color: kPrimaryColor),
        ),
      );
}

// ─── Sub-widgets ─────────────────────────────────────────────────────────────

class _MetaCard extends StatelessWidget {
  final Event event;
  const _MetaCard({required this.event});

  @override
  Widget build(BuildContext context) {
    final d   = event.eventDate;
    const mon = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final date =
        '${mon[d.month - 1]} ${d.day}, ${d.year}  •  '
        '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

    return Card(
      elevation: 0,
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _MetaRow(Icons.calendar_today_outlined, date),
            const Divider(height: 20),
            _MetaRow(Icons.location_on_outlined, event.location),
          ],
        ),
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  final IconData icon;
  final String   text;
  const _MetaRow(this.icon, this.text);

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: kPrimaryColor),
          const SizedBox(width: 10),
          Expanded(
              child: Text(text,
                  style:
                      const TextStyle(fontSize: 14, color: Colors.black87))),
        ],
      );
}

class _Section extends StatelessWidget {
  final String title;
  final String body;
  const _Section({required this.title, required this.body});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 17)),
          const SizedBox(height: 8),
          Text(body.isEmpty ? 'No description provided.' : body,
              style: const TextStyle(
                  color: Colors.black87, height: 1.6)),
        ],
      );
}

class _TicketSection extends StatelessWidget {
  final Event event;
  const _TicketSection({required this.event});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Select Tickets',
              style:
                  TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
          const SizedBox(height: 12),
          if (event.ticketTypes.isEmpty)
            const Text('No tickets available for this event.',
                style: TextStyle(color: Colors.grey))
          else
            ...event.ticketTypes.map((t) => TicketSelector(ticket: t)),
        ],
      );
}

// ─── Checkout bottom bar ─────────────────────────────────────────────────────

class _CheckoutBar extends StatelessWidget {
  final TicketProvider ticketProvider;
  const _CheckoutBar({required this.ticketProvider});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Total',
                    style: TextStyle(color: Colors.grey, fontSize: 12)),
                Text(
                  '\$${ticketProvider.totalPrice.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                    color: kPrimaryColor,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 20),
            Expanded(
              child: ElevatedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const CheckoutScreen()),
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Proceed to Checkout',
                    style: TextStyle(fontSize: 15)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
