import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../authentication/data/local_auth_repository.dart';
import '../../booking/data/local_booking_repository.dart';
import '../data/local_event_repository.dart';
import '../domain/event.dart';

final localAuthRepositoryProvider = Provider((ref) => LocalAuthRepository());
final localEventRepositoryProvider = Provider((ref) => LocalEventRepository());
final localBookingRepositoryProvider = Provider((ref) => LocalBookingRepository());

final currentUserProvider = StateProvider<LocalUser?>((ref) => null);
final eventsProvider = FutureProvider<List<Event>>((ref) => ref.watch(localEventRepositoryProvider).getEvents());
final bookingsProvider = FutureProvider<List<Booking>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return [];
  return ref.watch(localBookingRepositoryProvider).getBookings(user.id);
});
