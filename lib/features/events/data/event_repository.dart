import '../domain/event.dart';

abstract class EventRepository {
  Future<List<Event>> getEvents();
}

/// Local sample data for UI development only.
/// Replace this implementation with an API-backed repository when backend
/// endpoints and response contracts have been supplied.
class DemoEventRepository implements EventRepository {
  @override
  Future<List<Event>> getEvents() async => demoEvents;
}

final List<Event> demoEvents = [
  Event(
    id: 'ev-001',
    title: 'Addis Music Festival',
    category: 'Music',
    description: 'A full day of live performances, emerging artists, great food, and unforgettable moments in the heart of Addis Ababa.',
    venue: 'Millennium Hall',
    city: 'Addis Ababa',
    startsAt: DateTime(2027, 1, 18, 16),
    price: 850,
    imageUrl: 'https://images.unsplash.com/photo-1459749411175-04bf5292ceea?w=1200',
    organizer: 'Degash Live',
    featured: true,
  ),
  Event(
    id: 'ev-002',
    title: 'Creative Business Summit',
    category: 'Business',
    description: 'Meet founders, makers, and business leaders for practical conversations about building the next generation of Ethiopian companies.',
    venue: 'Skylight Hotel',
    city: 'Addis Ababa',
    startsAt: DateTime(2027, 1, 24, 9),
    price: 1200,
    imageUrl: 'https://images.unsplash.com/photo-1505373877841-8d25f7d46678?w=1200',
    organizer: 'NextGen Ethiopia',
    featured: true,
  ),
  Event(
    id: 'ev-003',
    title: 'Taste of Addis',
    category: 'Food',
    description: 'Explore local flavours, meet independent chefs, and enjoy a lively celebration of food and culture.',
    venue: 'Friendship Park',
    city: 'Addis Ababa',
    startsAt: DateTime(2027, 2, 2, 11),
    price: 350,
    imageUrl: 'https://images.unsplash.com/photo-1555939594-58d7cb561ad1?w=1200',
    organizer: 'City Experiences',
  ),
  Event(
    id: 'ev-004',
    title: 'Run for Tomorrow',
    category: 'Sports',
    description: 'A community running event for every level. Bring your friends and be part of a positive city movement.',
    venue: 'Meskel Square',
    city: 'Addis Ababa',
    startsAt: DateTime(2027, 2, 9, 7),
    price: 200,
    imageUrl: 'https://images.unsplash.com/photo-1530549387789-4c1017266635?w=1200',
    organizer: 'Move Addis',
  ),
  Event(
    id: 'ev-005',
    title: 'Art & Design Weekend',
    category: 'Arts',
    description: 'Discover contemporary art, installations, independent designers, and creative workshops.',
    venue: 'Zoma Museum',
    city: 'Addis Ababa',
    startsAt: DateTime(2027, 2, 15, 10),
    price: 450,
    imageUrl: 'https://images.unsplash.com/photo-1531058020387-3be344556be6?w=1200',
    organizer: 'Addis Art Collective',
  ),
];
