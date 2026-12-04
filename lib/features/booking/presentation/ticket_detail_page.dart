import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/theme/app_theme.dart';
import '../../events/domain/event.dart';

class TicketDetailPage extends StatelessWidget {
  const TicketDetailPage({super.key, required this.booking});
  final Booking booking;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ticket details')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('DEGASH · LOCAL DEMO TICKET', textAlign: TextAlign.center, style: TextStyle(fontSize: 11, letterSpacing: 1.3, fontWeight: FontWeight.w800, color: AppTheme.brand)),
                const SizedBox(height: 18),
                Text(booking.eventTitle, textAlign: TextAlign.center, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text(DateFormat('EEE, d MMM yyyy · h:mm a').format(booking.eventDate), textAlign: TextAlign.center, style: const TextStyle(color: AppTheme.muted)),
                const SizedBox(height: 5),
                Text(booking.venue, textAlign: TextAlign.center, style: const TextStyle(color: AppTheme.muted)),
                const SizedBox(height: 24),
                Center(child: QrImageView(data: booking.id, version: QrVersions.auto, size: 190)),
                const SizedBox(height: 12),
                Text(booking.id, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1)),
                const SizedBox(height: 18),
                const Divider(),
                _TicketLine(label: 'Quantity', value: '${booking.quantity}'),
                _TicketLine(label: 'Total', value: 'ETB ${booking.total.toStringAsFixed(2)}'),
                _TicketLine(label: 'Status', value: 'Local demo reservation'),
                const SizedBox(height: 16),
                const Text('This QR code is generated on this device for demonstration. It is not a venue-validated admission pass and no payment was processed.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: AppTheme.muted)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TicketLine extends StatelessWidget {
  const _TicketLine({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(children: [Expanded(child: Text(label, style: const TextStyle(color: AppTheme.muted))), Text(value, style: const TextStyle(fontWeight: FontWeight.w700))]),
  );
}
