class Event {
  const Event({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.venue,
    required this.city,
    required this.startsAt,
    required this.price,
    required this.imageUrl,
    required this.organizer,
    this.featured = false,
  });

  final String id;
  final String title;
  final String category;
  final String description;
  final String venue;
  final String city;
  final DateTime startsAt;
  final double price;
  final String imageUrl;
  final String organizer;
  final bool featured;

  factory Event.fromMap(Map<String, Object?> map) => Event(
    id: map['id']! as String,
    title: map['title']! as String,
    category: map['category']! as String,
    description: map['description']! as String,
    venue: map['venue']! as String,
    city: map['city']! as String,
    startsAt: DateTime.parse(map['starts_at']! as String),
    price: (map['price']! as num).toDouble(),
    imageUrl: map['image_url']! as String,
    organizer: map['organizer']! as String,
    featured: (map['featured'] as int? ?? 0) == 1,
  );
}

class Booking {
  const Booking({
    required this.id,
    required this.eventId,
    required this.eventTitle,
    required this.eventDate,
    required this.venue,
    required this.imageUrl,
    required this.quantity,
    required this.unitPrice,
    required this.total,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String eventId;
  final String eventTitle;
  final DateTime eventDate;
  final String venue;
  final String imageUrl;
  final int quantity;
  final double unitPrice;
  final double total;
  final String status;
  final DateTime createdAt;

  factory Booking.fromMap(Map<String, Object?> map) => Booking(
    id: map['id']! as String,
    eventId: map['event_id']! as String,
    eventTitle: map['event_title']! as String,
    eventDate: DateTime.parse(map['event_date']! as String),
    venue: map['venue']! as String,
    imageUrl: map['image_url']! as String,
    quantity: map['quantity']! as int,
    unitPrice: (map['unit_price']! as num).toDouble(),
    total: (map['total']! as num).toDouble(),
    status: map['status']! as String,
    createdAt: DateTime.parse(map['created_at']! as String),
  );
}
