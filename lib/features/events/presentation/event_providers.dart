import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/event_repository.dart';
import '../domain/event.dart';

final eventRepositoryProvider = Provider<EventRepository>(
  (ref) => DemoEventRepository(),
);

final eventsProvider = FutureProvider<List<Event>>(
  (ref) => ref.watch(eventRepositoryProvider).getEvents(),
);

final bookingsProvider = StateProvider<List<Booking>>((ref) => []);
