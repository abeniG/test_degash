import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../domain/event.dart';
import 'event_detail_page.dart';
import 'event_providers.dart';

class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  int _index = 0;

  static const _pages = [
    _DiscoverPage(),
    _ExplorePage(),
    _TicketsPage(),
    _ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore), label: 'Explore'),
          NavigationDestination(icon: Icon(Icons.confirmation_number_outlined), selectedIcon: Icon(Icons.confirmation_number), label: 'Tickets'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

class _DiscoverPage extends ConsumerWidget {
  const _DiscoverPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events = ref.watch(eventsProvider);
    return SafeArea(
      child: events.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => _ErrorState(onRetry: () => ref.invalidate(eventsProvider)),
        data: (items) => CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('YOUR CITY, YOUR MOMENTS', style: TextStyle(fontSize: 10, letterSpacing: 1.8, color: AppTheme.muted, fontWeight: FontWeight.w700)),
                              SizedBox(height: 5),
                              Text('Discover experiences.', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800, color: AppTheme.ink)),
                            ],
                          ),
                        ),
                        CircleAvatar(
                          backgroundColor: const Color(0xFFEAE7FF),
                          child: Icon(Icons.notifications_none, color: Theme.of(context).colorScheme.primary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    TextField(
                      readOnly: true,
                      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const _SearchPage())),
                      decoration: const InputDecoration(
                        hintText: 'Search events, artists, places...',
                        prefixIcon: Icon(Icons.search),
                        suffixIcon: Icon(Icons.tune),
                      ),
                    ),
                    const SizedBox(height: 24),
                    _SectionTitle(title: 'Featured events', action: 'See all', onTap: () {}),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 248,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  itemCount: items.where((event) => event.featured).length,
                  separatorBuilder: (_, __) => const SizedBox(width: 14),
                  itemBuilder: (context, index) {
                    final featured = items.where((event) => event.featured).toList()[index];
                    return _FeaturedCard(event: featured);
                  },
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
              sliver: SliverToBoxAdapter(
                child: _SectionTitle(title: 'Explore categories', action: 'View all', onTap: () {}),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 48,
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  children: const [
                    _CategoryChip(label: 'Music', icon: Icons.music_note),
                    _CategoryChip(label: 'Business', icon: Icons.business_center_outlined),
                    _CategoryChip(label: 'Food', icon: Icons.restaurant),
                    _CategoryChip(label: 'Sports', icon: Icons.sports_basketball),
                    _CategoryChip(label: 'Arts', icon: Icons.palette_outlined),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
              sliver: SliverToBoxAdapter(child: _SectionTitle(title: 'Coming up next', action: 'Explore', onTap: () {})),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              sliver: SliverList.separated(
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) => _EventListCard(event: items[index]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExplorePage extends ConsumerStatefulWidget {
  const _ExplorePage();

  @override
  ConsumerState<_ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends ConsumerState<_ExplorePage> {
  String _query = '';
  String _category = 'All';

  @override
  Widget build(BuildContext context) {
    final events = ref.watch(eventsProvider);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Explore', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            TextField(
              onChanged: (value) => setState(() => _query = value.toLowerCase()),
              decoration: const InputDecoration(hintText: 'Search events...', prefixIcon: Icon(Icons.search)),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 42,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: ['All', 'Music', 'Business', 'Food', 'Sports', 'Arts'].map((category) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(category),
                      selected: _category == category,
                      onSelected: (_) => setState(() => _category = category),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: events.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => _ErrorState(onRetry: () => ref.invalidate(eventsProvider)),
                data: (items) {
                  final filtered = items.where((event) {
                    final matchesQuery = event.title.toLowerCase().contains(_query) ||
                        event.city.toLowerCase().contains(_query) ||
                        event.category.toLowerCase().contains(_query);
                    final matchesCategory = _category == 'All' || event.category == _category;
                    return matchesQuery && matchesCategory;
                  }).toList();
                  if (filtered.isEmpty) return const Center(child: Text('No events match your search.'));
                  return ListView.separated(
                    padding: const EdgeInsets.only(bottom: 20),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) => _EventListCard(event: filtered[index]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchPage extends StatelessWidget {
  const _SearchPage();

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Search events')),
        body: const Padding(
          padding: EdgeInsets.all(20),
          child: TextField(
            autofocus: true,
            decoration: InputDecoration(hintText: 'Try music, food, business...', prefixIcon: Icon(Icons.search)),
          ),
        ),
      );
}

class _TicketsPage extends ConsumerWidget {
  const _TicketsPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookings = ref.watch(bookingsProvider);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('My tickets', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            const Text('Your saved demo bookings in one place.', style: TextStyle(color: AppTheme.muted)),
            const SizedBox(height: 20),
            Expanded(
              child: bookings.isEmpty
                  ? const _EmptyState(icon: Icons.confirmation_number_outlined, title: 'No tickets yet', message: 'When you book an event, it will appear here.')
                  : ListView.separated(
                      itemCount: bookings.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final booking = bookings[index];
                        return Card(
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(16),
                            leading: const CircleAvatar(child: Icon(Icons.confirmation_number)),
                            title: Text(booking.event.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                            subtitle: Text('${booking.quantity} ticket(s) · Demo booking'),
                            trailing: Text('ETB ${booking.total.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w800)),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfilePage extends StatelessWidget {
  const _ProfilePage();

  @override
  Widget build(BuildContext context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Profile', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
              const SizedBox(height: 24),
              const Center(
                child: Column(
                  children: [
                    CircleAvatar(radius: 38, child: Icon(Icons.person, size: 38)),
                    SizedBox(height: 12),
                    Text('Welcome to Degash', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                    Text('Sign in integration will be added with the backend contract.', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.muted)),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              const _ProfileRow(icon: Icons.person_outline, title: 'Personal information'),
              const _ProfileRow(icon: Icons.notifications_outlined, title: 'Notifications'),
              const _ProfileRow(icon: Icons.help_outline, title: 'Help & support'),
              const _ProfileRow(icon: Icons.privacy_tip_outlined, title: 'Privacy'),
            ],
          ),
        ),
      );
}

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({required this.event});
  final Event event;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: () => _openEvent(context, event),
        child: Container(
          width: 310,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), color: AppTheme.ink),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(event.imageUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const ColoredBox(color: AppTheme.ink)),
              const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Color(0xE6000000)]))),
              Positioned(
                left: 18,
                right: 18,
                bottom: 18,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(30)), child: Text(event.category.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1))),
                    const SizedBox(height: 9),
                    Text(event.title, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 5),
                    Text('${DateFormat('EEE, d MMM').format(event.startsAt)}  ·  ${event.city}', style: const TextStyle(color: Colors.white70)),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}

class _EventListCard extends StatelessWidget {
  const _EventListCard({required this.event});
  final Event event;

  @override
  Widget build(BuildContext context) => InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => _openEvent(context, event),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.network(event.imageUrl, width: 104, height: 108, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(width: 104, height: 108, color: const Color(0xFFEAE7FF), child: const Icon(Icons.event, size: 32))),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(event.category.toUpperCase(), style: const TextStyle(color: AppTheme.brand, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1)),
                      const SizedBox(height: 5),
                      Text(event.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 6),
                      Text('${DateFormat('d MMM · h:mm a').format(event.startsAt)}', style: const TextStyle(color: AppTheme.muted, fontSize: 12)),
                      const SizedBox(height: 3),
                      Text('${event.venue}, ${event.city}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppTheme.muted, fontSize: 12)),
                      const SizedBox(height: 7),
                      Text('ETB ${event.price.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.label, required this.icon});
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 9),
        child: ActionChip(
          avatar: Icon(icon, size: 17),
          label: Text(label),
          onPressed: () {},
          backgroundColor: Colors.white,
          side: const BorderSide(color: Color(0xFFE9EBF2)),
        ),
      );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.action, required this.onTap});
  final String title;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
          TextButton(onPressed: onTap, child: Text(action)),
        ],
      );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.icon, required this.title, required this.message});
  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 52, color: AppTheme.muted),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text(message, textAlign: TextAlign.center, style: const TextStyle(color: AppTheme.muted)),
          ],
        ),
      );
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_outlined, size: 44),
            const SizedBox(height: 10),
            const Text('Could not load events'),
            TextButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      );
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({required this.icon, required this.title});
  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(icon),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {},
      );
}

void _openEvent(BuildContext context, Event event) {
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => EventDetailPage(event: event)));
}
