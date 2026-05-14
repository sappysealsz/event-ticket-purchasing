import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/event_provider.dart';
import '../providers/ticket_provider.dart';
import '../utils/constants.dart';
import '../widgets/event_card.dart';
import '../widgets/loading_widget.dart';
import '../widgets/app_error_widget.dart';
import 'event_detail_screen.dart';
import 'order_history_screen.dart';

class EventsListScreen extends StatefulWidget {
  const EventsListScreen({super.key});

  @override
  State<EventsListScreen> createState() => _EventsListScreenState();
}

class _EventsListScreenState extends State<EventsListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadEvents());
  }

  void _loadEvents() {
    final auth   = context.read<AuthProvider>();
    final events = context.read<EventProvider>();
    events.setToken(auth.user?.token);
    events.loadEvents();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kSurfaceColor,
      appBar: AppBar(
        backgroundColor: kPrimaryColor,
        foregroundColor: Colors.white,
        title: const Text('Upcoming Events',
            style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            tooltip: 'My Orders',
            icon: const Icon(Icons.receipt_long_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const OrderHistoryScreen()),
            ),
          ),
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await context.read<AuthProvider>().logout();
              if (context.mounted) {
                Navigator.of(context).popUntil((route) => route.isFirst);
              }
            },
          ),
        ],
      ),
      body: Consumer<EventProvider>(
        builder: (context, provider, _) {
          switch (provider.status) {
            case EventStatus.loading:
              return const LoadingWidget(message: 'Loading events…');

            case EventStatus.error:
              return AppErrorWidget(
                message: provider.errorMessage ?? kServerError,
                onRetry: provider.loadEvents,
              );

            case EventStatus.success when provider.events.isEmpty:
              return const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.event_busy, size: 64, color: Colors.grey),
                    SizedBox(height: 16),
                    Text('No upcoming events',
                        style: TextStyle(color: Colors.grey, fontSize: 16)),
                  ],
                ),
              );

            default:
              return RefreshIndicator(
                onRefresh: provider.loadEvents,
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  itemCount: provider.events.length,
                  itemBuilder: (context, i) {
                    final event = provider.events[i];
                    return EventCard(
                      event: event,
                      onTap: () {
                        context.read<TicketProvider>().clearSelections();
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                EventDetailScreen(eventId: event.id),
                          ),
                        );
                      },
                    );
                  },
                ),
              );
          }
        },
      ),
    );
  }
}
