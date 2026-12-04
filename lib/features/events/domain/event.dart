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
}

class Booking {
  const Booking({
    required this.id,
    required this.event,
    required this.quantity,
    required this.total,
    required this.createdAt,
  });

  final String id;
  final Event event;
  final int quantity;
  final double total;
  final DateTime createdAt;
}
