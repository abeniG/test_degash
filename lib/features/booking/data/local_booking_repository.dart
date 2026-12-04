import '../../../core/database/local_database.dart';
import '../../authentication/data/local_auth_repository.dart';
import '../../events/domain/event.dart';

class LocalBookingRepository {
  Future<List<Booking>> getBookings(String userId) async {
    final db = await LocalDatabase.instance.database;
    final rows = await db.query('bookings', where: 'user_id = ?', whereArgs: [userId], orderBy: 'created_at DESC');
    return rows.map(Booking.fromMap).toList();
  }

  Future<Booking> createDemoBooking({
    required LocalUser user,
    required Event event,
    required int quantity,
  }) async {
    if (quantity < 1 || quantity > 8) throw ArgumentError('Choose between 1 and 8 tickets.');
    final db = await LocalDatabase.instance.database;
    final id = 'DG-${DateTime.now().microsecondsSinceEpoch}';
    final createdAt = DateTime.now();
    final total = event.price * quantity;
    final record = {
      'id': id,
      'user_id': user.id,
      'event_id': event.id,
      'event_title': event.title,
      'event_date': event.startsAt.toIso8601String(),
      'venue': '${event.venue}, ${event.city}',
      'image_url': event.imageUrl,
      'quantity': quantity,
      'unit_price': event.price,
      'total': total,
      'status': 'demo_reserved',
      'created_at': createdAt.toIso8601String(),
    };
    await db.insert('bookings', record);
    return Booking.fromMap({
      ...record,
      'event_date': record['event_date'],
      'created_at': record['created_at'],
    });
  }
}
