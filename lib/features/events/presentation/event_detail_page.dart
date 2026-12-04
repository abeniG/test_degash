import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../domain/event.dart';
import 'event_providers.dart';

class EventDetailPage extends ConsumerStatefulWidget {
  const EventDetailPage({super.key, required this.event});
  final Event event;

  @override
  ConsumerState<EventDetailPage> createState() => _EventDetailPageState();
}

class _EventDetailPageState extends ConsumerState<EventDetailPage> {
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final total = event.price * _quantity;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(event.title, maxLines: 1, overflow: TextOverflow.ellipsis),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(event.imageUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const ColoredBox(color: AppTheme.ink)),
                  const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.black26, Colors.transparent]))),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 120),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Text(event.category.toUpperCase(), style: const TextStyle(color: AppTheme.brand, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
                const SizedBox(height: 8),
                Text(event.title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
                const SizedBox(height: 18),
                _InfoRow(icon: Icons.calendar_month_outlined, title: DateFormat('EEEE, d MMMM yyyy · h:mm a').format(event.startsAt)),
                _InfoRow(icon: Icons.location_on_outlined, title: '${event.venue}, ${event.city}'),
                _InfoRow(icon: Icons.groups_outlined, title: 'Organized by ${event.organizer}'),
                const SizedBox(height: 22),
                const Text('About this event', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text(event.description, style: const TextStyle(height: 1.6, color: AppTheme.muted)),
                const SizedBox(height: 26),
                const Text('Select tickets', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Standard admission', style: TextStyle(fontWeight: FontWeight.w800)),
                              const SizedBox(height: 4),
                              Text('ETB ${event.price.toStringAsFixed(0)} / ticket', style: const TextStyle(color: AppTheme.muted)),
                            ],
                          ),
                        ),
                        IconButton(onPressed: _quantity > 1 ? () => setState(() => _quantity--) : null, icon: const Icon(Icons.remove_circle_outline)),
                        Text('$_quantity', style: const TextStyle(fontWeight: FontWeight.w800)),
                        IconButton(onPressed: _quantity < 8 ? () => setState(() => _quantity++) : null, icon: const Icon(Icons.add_circle_outline)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text('Demo checkout only. No payment will be collected and no valid entry ticket is issued.', style: TextStyle(color: AppTheme.muted, fontSize: 12)),
              ]),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 10, 20, 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('TOTAL', style: TextStyle(fontSize: 10, color: AppTheme.muted, letterSpacing: 1.2, fontWeight: FontWeight.w800)),
                  Text('ETB ${total.toStringAsFixed(0)}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                ],
              ),
            ),
            FilledButton(
              onPressed: _bookDemoTicket,
              style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16)),
              child: const Text('Reserve (demo)'),
            ),
          ],
        ),
      ),
    );
  }

  void _bookDemoTicket() {
    final event = widget.event;
    final booking = Booking(
      id: 'demo-${DateTime.now().microsecondsSinceEpoch}',
      event: event,
      quantity: _quantity,
      total: event.price * _quantity,
      createdAt: DateTime.now(),
    );
    ref.read(bookingsProvider.notifier).update((items) => [booking, ...items]);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Demo booking saved to My Tickets. No payment was made.')),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.title});
  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(
          children: [
            Icon(icon, color: AppTheme.brand),
            const SizedBox(width: 12),
            Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w600))),
          ],
        ),
      );
}
