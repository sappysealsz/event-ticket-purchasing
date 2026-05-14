import 'package:flutter/material.dart';
import '../models/event.dart';
import '../utils/constants.dart';

class EventCard extends StatelessWidget {
  final Event        event;
  final VoidCallback onTap;

  const EventCard({super.key, required this.event, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      clipBehavior: Clip.antiAlias,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _EventImage(imageUrl: event.imageUrl),
            _EventInfo(event: event),
          ],
        ),
      ),
    );
  }
}

class _EventImage extends StatelessWidget {
  final String imageUrl;
  const _EventImage({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    if (imageUrl.isEmpty) return _placeholder();
    return Image.network(
      imageUrl,
      height: 190,
      width: double.infinity,
      fit: BoxFit.cover,
      loadingBuilder: (_, child, progress) =>
          progress == null ? child : _placeholder(),
      errorBuilder: (ctx, err, st) => _placeholder(),
    );
  }

  Widget _placeholder() => Container(
        height: 190,
        color: kPrimaryColor.withValues(alpha: 0.12),
        child: const Center(
          child: Icon(Icons.event, size: 60, color: kPrimaryColor),
        ),
      );
}

class _EventInfo extends StatelessWidget {
  final Event event;
  const _EventInfo({required this.event});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            event.title,
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          _IconRow(Icons.calendar_today, _formatDate(event.eventDate)),
          const SizedBox(height: 4),
          _IconRow(Icons.location_on, event.location, ellipsis: true),
          if (event.minPrice != null) ...[
            const SizedBox(height: 10),
            Text(
              'From \$${event.minPrice!.toStringAsFixed(2)}',
              style: const TextStyle(
                color: kPrimaryColor,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatDate(DateTime d) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return '${days[d.weekday - 1]}, ${months[d.month - 1]} ${d.day}, ${d.year}';
  }
}

class _IconRow extends StatelessWidget {
  final IconData icon;
  final String   text;
  final bool     ellipsis;

  const _IconRow(this.icon, this.text, {this.ellipsis = false});

  @override
  Widget build(BuildContext context) {
    final child = Text(
      text,
      style: const TextStyle(color: Colors.grey, fontSize: 13),
      maxLines: ellipsis ? 1 : null,
      overflow: ellipsis ? TextOverflow.ellipsis : TextOverflow.clip,
    );
    return Row(
      children: [
        Icon(icon, size: 14, color: Colors.grey),
        const SizedBox(width: 5),
        ellipsis ? Expanded(child: child) : child,
      ],
    );
  }
}
