import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../booking/presentation/ticket_detail_page.dart';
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
  @override
  Widget build(BuildContext context) {
    const pages = [_DiscoverPage(), _ExplorePage(), _TicketsPage(), _ProfilePage()];
    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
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
    final user = ref.watch(currentUserProvider);
    return SafeArea(child: events.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => _ErrorState(onRetry: () => ref.invalidate(eventsProvider)),
      data: (items) {
        final featured = items.where((event) => event.featured).toList();
        return CustomScrollView(slivers: [
          SliverPadding(padding: const EdgeInsets.fromLTRB(20, 18, 20, 8), sliver: SliverToBoxAdapter(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('YOUR CITY, YOUR MOMENTS', style: TextStyle(fontSize: 10, letterSpacing: 1.8, color: AppTheme.muted, fontWeight: FontWeight.w700)),
                const SizedBox(height: 5),
                Text('Hello, ${user?.fullName.split(' ').first ?? 'there'} 👋', style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w800, color: AppTheme.ink)),
                const Text('Discover experiences.', style: TextStyle(color: AppTheme.muted)),
              ])),
              const CircleAvatar(backgroundColor: Color(0xFFEAE7FF), child: Icon(Icons.confirmation_number, color: AppTheme.brand)),
            ]),
            const SizedBox(height: 22),
            TextField(readOnly: true, onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const _SearchPage())), decoration: const InputDecoration(hintText: 'Search events, artists, places...', prefixIcon: Icon(Icons.search), suffixIcon: Icon(Icons.tune))),
            const SizedBox(height: 24),
            const _SectionTitle(title: 'Featured events'),
          ]))),
          SliverToBoxAdapter(child: SizedBox(height: 248, child: featured.isEmpty ? const Center(child: Text('More featured events coming soon')) : ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20), scrollDirection: Axis.horizontal, itemCount: featured.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14), itemBuilder: (context, index) => _FeaturedCard(event: featured[index]),
          ))),
          const SliverPadding(padding: EdgeInsets.fromLTRB(20, 24, 20, 8), sliver: SliverToBoxAdapter(child: _SectionTitle(title: 'Explore categories'))),
          SliverToBoxAdapter(child: SizedBox(height: 48, child: ListView(padding: const EdgeInsets.symmetric(horizontal: 20), scrollDirection: Axis.horizontal, children: const [
            _CategoryChip(label: 'Music', icon: Icons.music_note), _CategoryChip(label: 'Business', icon: Icons.business_center_outlined), _CategoryChip(label: 'Food', icon: Icons.restaurant), _CategoryChip(label: 'Sports', icon: Icons.sports_basketball), _CategoryChip(label: 'Arts', icon: Icons.palette_outlined),
          ]))),
          const SliverPadding(padding: EdgeInsets.fromLTRB(20, 24, 20, 12), sliver: SliverToBoxAdapter(child: _SectionTitle(title: 'Coming up next'))),
          SliverPadding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 24), sliver: SliverList.separated(
            itemCount: items.length, separatorBuilder: (_, __) => const SizedBox(height: 12), itemBuilder: (context, index) => _EventListCard(event: items[index]),
          )),
        ]);
      },
    ));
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
  String _sort = 'Soonest';
  String _dateRange = 'Any date';
  double _maxPrice = 5000;
  @override
  Widget build(BuildContext context) {
    final events = ref.watch(eventsProvider);
    return SafeArea(child: Padding(padding: const EdgeInsets.fromLTRB(20, 20, 20, 0), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Explore', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
      const SizedBox(height: 16),
      TextField(onChanged: (value) => setState(() => _query = value.trim().toLowerCase()), decoration: const InputDecoration(hintText: 'Search events, venue, city...', prefixIcon: Icon(Icons.search))),
      const SizedBox(height: 12),
      SizedBox(height: 42, child: ListView(scrollDirection: Axis.horizontal, children: ['All', 'Music', 'Business', 'Food', 'Sports', 'Arts'].map((category) => Padding(
        padding: const EdgeInsets.only(right: 8), child: ChoiceChip(label: Text(category), selected: _category == category, onSelected: (_) => setState(() => _category = category)),
      )).toList())),
      Row(children: [
        const Text('Maximum price', style: TextStyle(fontSize: 12, color: AppTheme.muted)),
        Expanded(child: Slider(value: _maxPrice, min: 100, max: 5000, divisions: 49, label: 'ETB ${_maxPrice.round()}', onChanged: (v) => setState(() => _maxPrice = v))),
        Text(_maxPrice.round().toString(), style: const TextStyle(fontWeight: FontWeight.w700)),
      ]),
      Row(children: [
        const Text('Sort by', style: TextStyle(color: AppTheme.muted)), const Spacer(),
        DropdownButton<String>(value: _sort, underline: const SizedBox.shrink(), items: const [
          DropdownMenuItem(value: 'Soonest', child: Text('Soonest')), DropdownMenuItem(value: 'Price: low to high', child: Text('Price: low to high')), DropdownMenuItem(value: 'Price: high to low', child: Text('Price: high to low')),
        ], onChanged: (value) => setState(() => _sort = value ?? 'Soonest')),
      ]),
      Row(children: [
        const Text('Date', style: TextStyle(color: AppTheme.muted)),
        const SizedBox(width: 12),
        DropdownButton<String>(value: _dateRange, underline: const SizedBox.shrink(), items: const [
          DropdownMenuItem(value: 'Any date', child: Text('Any date')),
          DropdownMenuItem(value: 'Next 7 days', child: Text('Next 7 days')),
          DropdownMenuItem(value: 'This month', child: Text('This month')),
          DropdownMenuItem(value: 'Past events', child: Text('Past events')),
        ], onChanged: (value) => setState(() => _dateRange = value ?? 'Any date')),
      ]),
      const SizedBox(height: 8),
      Expanded(child: events.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => _ErrorState(onRetry: () => ref.invalidate(eventsProvider)),
        data: (items) {
          final filtered = items.where((event) {
            final matches = event.title.toLowerCase().contains(_query) || event.city.toLowerCase().contains(_query) || event.venue.toLowerCase().contains(_query) || event.category.toLowerCase().contains(_query);
            final now = DateTime.now();
            final matchesDate = switch (_dateRange) {
              'Next 7 days' => event.startsAt.isAfter(now) && event.startsAt.isBefore(now.add(const Duration(days: 7))),
              'This month' => event.startsAt.year == now.year && event.startsAt.month == now.month,
              'Past events' => event.startsAt.isBefore(now),
              _ => true,
            };
            return matches && matchesDate && (_category == 'All' || event.category == _category) && event.price <= _maxPrice;
          }).toList();
          if (_sort == 'Price: low to high') filtered.sort((a, b) => a.price.compareTo(b.price));
          if (_sort == 'Price: high to low') filtered.sort((a, b) => b.price.compareTo(a.price));
          if (_sort == 'Soonest') filtered.sort((a, b) => a.startsAt.compareTo(b.startsAt));
          if (filtered.isEmpty) return const _EmptyState(icon: Icons.search_off, title: 'No events found', message: 'Try changing your search or filters.');
          return ListView.separated(padding: const EdgeInsets.only(bottom: 20), itemCount: filtered.length, separatorBuilder: (_, __) => const SizedBox(height: 12), itemBuilder: (context, index) => _EventListCard(event: filtered[index]));
        },
      )),
    ])));
  }
}

class _SearchPage extends ConsumerStatefulWidget {
  const _SearchPage();
  @override
  ConsumerState<_SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<_SearchPage> {
  String _query = '';
  @override
  Widget build(BuildContext context) {
    final events = ref.watch(eventsProvider);
    return Scaffold(appBar: AppBar(title: const Text('Search events')), body: Padding(padding: const EdgeInsets.all(20), child: Column(children: [
      TextField(autofocus: true, onChanged: (value) => setState(() => _query = value.toLowerCase()), decoration: const InputDecoration(hintText: 'Try music, food, business...', prefixIcon: Icon(Icons.search))),
      const SizedBox(height: 16),
      Expanded(child: events.when(loading: () => const Center(child: CircularProgressIndicator()), error: (error, stack) => const Center(child: Text('Could not load local events.')), data: (items) {
        final matches = items.where((event) => event.title.toLowerCase().contains(_query) || event.category.toLowerCase().contains(_query) || event.city.toLowerCase().contains(_query) || event.venue.toLowerCase().contains(_query)).toList();
        return ListView.separated(itemCount: matches.length, separatorBuilder: (_, __) => const SizedBox(height: 10), itemBuilder: (context, index) => _EventListCard(event: matches[index]));
      })),
    ])));
  }
}

class _TicketsPage extends ConsumerWidget {
  const _TicketsPage();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookings = ref.watch(bookingsProvider);
    return SafeArea(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('My tickets', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
      const SizedBox(height: 6),
      const Text('Your local reservations, saved on this device.', style: TextStyle(color: AppTheme.muted)),
      const SizedBox(height: 20),
      Expanded(child: bookings.when(loading: () => const Center(child: CircularProgressIndicator()), error: (error, stack) => const Center(child: Text('Could not load your tickets.')), data: (items) => items.isEmpty
        ? const _EmptyState(icon: Icons.confirmation_number_outlined, title: 'No tickets yet', message: 'Explore events and reserve your first demo ticket.')
        : ListView.separated(itemCount: items.length, separatorBuilder: (_, __) => const SizedBox(height: 12), itemBuilder: (context, index) {
          final booking = items[index];
          return Card(child: ListTile(
            contentPadding: const EdgeInsets.all(12),
            leading: ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.network(booking.imageUrl, width: 64, height: 64, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox(width: 64, height: 64, child: Icon(Icons.event)))),
            title: Text(booking.eventTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text('${booking.quantity} ticket(s) · Demo reservation'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => TicketDetailPage(booking: booking))),
          ));
        })),
    ])));
  }
}

class _ProfilePage extends ConsumerWidget {
  const _ProfilePage();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    if (user == null) return const SizedBox.shrink();
    return SafeArea(child: ListView(padding: const EdgeInsets.all(20), children: [
      const Text('Profile', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
      const SizedBox(height: 24),
      Center(child: Column(children: [
        CircleAvatar(radius: 40, backgroundColor: const Color(0xFFEAE7FF), child: Text(user.fullName.isEmpty ? '?' : user.fullName[0].toUpperCase(), style: const TextStyle(fontSize: 30, color: AppTheme.brand, fontWeight: FontWeight.w800))),
        const SizedBox(height: 12), Text(user.fullName, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
        Text(user.email, style: const TextStyle(color: AppTheme.muted)),
        if (user.phone != null && user.phone!.isNotEmpty) Text(user.phone!, style: const TextStyle(color: AppTheme.muted)),
      ])),
      const SizedBox(height: 28),
      _ProfileRow(icon: Icons.edit_outlined, title: 'Edit profile', onTap: () => _editProfile(context, ref, user)),
      _ProfileRow(icon: Icons.lock_outline, title: 'Change password', onTap: () => _changePassword(context, ref, user)),
      _ProfileRow(icon: Icons.notifications_outlined, title: 'Notifications', onTap: () => _notificationSetting(context, ref, user.id)),
      _ProfileRow(icon: Icons.help_outline, title: 'Help & support', onTap: () => showAboutDialog(context: context, applicationName: 'Degash', applicationVersion: '1.0.0', children: const [Text('Offline event discovery and local ticket reservation demo.')])),
      _ProfileRow(icon: Icons.privacy_tip_outlined, title: 'Privacy', onTap: () => _showPrivacy(context)),
      const SizedBox(height: 20),
      OutlinedButton.icon(onPressed: () async {
        await ref.read(localAuthRepositoryProvider).logout();
        ref.read(currentUserProvider.notifier).state = null;
        ref.invalidate(bookingsProvider);
      }, icon: const Icon(Icons.logout), label: const Text('Sign out'), style: OutlinedButton.styleFrom(foregroundColor: Colors.red)),
      const SizedBox(height: 12),
      const Text('Your profile and bookings are stored locally on this device. There is no cloud sync.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: AppTheme.muted)),
    ]));
  }

  Future<void> _editProfile(BuildContext context, WidgetRef ref, dynamic user) async {
    final name = TextEditingController(text: user.fullName);
    final phone = TextEditingController(text: user.phone ?? '');
    final result = await showDialog<bool>(context: context, builder: (dialogContext) => AlertDialog(title: const Text('Edit profile'), content: Column(mainAxisSize: MainAxisSize.min, children: [
      TextField(controller: name, decoration: const InputDecoration(labelText: 'Full name')),
      const SizedBox(height: 12), TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Phone')),
    ]), actions: [
      TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
      FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Save')),
    ]));
    if (result == true && context.mounted) {
      try {
        final updated = await ref.read(localAuthRepositoryProvider).updateProfile(user: user, fullName: name.text, phone: phone.text);
        ref.read(currentUserProvider.notifier).state = updated;
      } catch (error) {
        if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
    name.dispose(); phone.dispose();
  }

  Future<void> _changePassword(BuildContext context, WidgetRef ref, dynamic user) async {
    final current = TextEditingController();
    final next = TextEditingController();
    final result = await showDialog<bool>(context: context, builder: (dialogContext) => AlertDialog(title: const Text('Change password'), content: Column(mainAxisSize: MainAxisSize.min, children: [
      TextField(controller: current, obscureText: true, decoration: const InputDecoration(labelText: 'Current password')),
      const SizedBox(height: 12), TextField(controller: next, obscureText: true, decoration: const InputDecoration(labelText: 'New password (8+ characters)')),
    ]), actions: [
      TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
      FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Update')),
    ]));
    if (result == true && context.mounted) {
      try {
        await ref.read(localAuthRepositoryProvider).changePassword(user: user, currentPassword: current.text, newPassword: next.text);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password updated on this device.')));
      } catch (error) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
    current.dispose(); next.dispose();
  }

  Future<void> _notificationSetting(BuildContext context, WidgetRef ref, String userId) async {
    final repository = ref.read(localAuthRepositoryProvider);
    final current = await repository.notificationsEnabled(userId);
    if (!context.mounted) return;
    final selected = await showDialog<bool>(context: context, builder: (dialogContext) => AlertDialog(
      title: const Text('Notifications'),
      content: SwitchListTile(contentPadding: EdgeInsets.zero, value: current, title: const Text('Event reminders'), onChanged: (value) => Navigator.pop(dialogContext, value)),
      actions: [TextButton(onPressed: () => Navigator.pop(dialogContext, null), child: const Text('Close'))],
    ));
    if (selected != null) {
      await repository.setNotificationsEnabled(userId, selected);
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(selected ? 'Event reminders preference enabled.' : 'Event reminders preference disabled.')));
    }
  }

  void _showPrivacy(BuildContext context) {
    showDialog<void>(context: context, builder: (dialogContext) => AlertDialog(
      title: const Text('Your privacy'),
      content: const Text('Degash stores account details, preferences, and reservations in the app database on this device. There is no server account, cloud backup, or cross-device synchronization. Anyone with access to an unlocked device or its app data may be able to access locally stored information.'),
      actions: [TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Close'))],
    ));
  }
}

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({required this.event});
  final Event event;
  @override
  Widget build(BuildContext context) => GestureDetector(onTap: () => _openEvent(context, event), child: Container(
    width: 310, clipBehavior: Clip.antiAlias, decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), color: AppTheme.ink),
    child: Stack(fit: StackFit.expand, children: [
      Image.network(event.imageUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const ColoredBox(color: AppTheme.ink)),
      const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Color(0xE6000000)]))),
      Positioned(left: 18, right: 18, bottom: 18, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(30)), child: Text(event.category.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1))),
        const SizedBox(height: 9), Text(event.title, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
        const SizedBox(height: 5), Text('${DateFormat('EEE, d MMM').format(event.startsAt)} · ${event.city}', style: const TextStyle(color: Colors.white70)),
      ])),
    ]),
  ));
}

class _EventListCard extends StatelessWidget {
  const _EventListCard({required this.event});
  final Event event;
  @override
  Widget build(BuildContext context) => InkWell(borderRadius: BorderRadius.circular(20), onTap: () => _openEvent(context, event), child: Card(child: Padding(padding: const EdgeInsets.all(10), child: Row(children: [
    ClipRRect(borderRadius: BorderRadius.circular(14), child: Image.network(event.imageUrl, width: 104, height: 108, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(width: 104, height: 108, color: const Color(0xFFEAE7FF), child: const Icon(Icons.event, size: 32)))),
    const SizedBox(width: 14),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(event.category.toUpperCase(), style: const TextStyle(color: AppTheme.brand, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1)),
      const SizedBox(height: 5), Text(event.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
      const SizedBox(height: 6), Text(DateFormat('d MMM · h:mm a').format(event.startsAt), style: const TextStyle(color: AppTheme.muted, fontSize: 12)),
      const SizedBox(height: 3), Text('${event.venue}, ${event.city}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppTheme.muted, fontSize: 12)),
      const SizedBox(height: 7), Text('ETB ${event.price.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w800)),
    ])),
  ]))));
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.label, required this.icon});
  final String label;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(right: 9), child: ActionChip(
    avatar: Icon(icon, size: 17), label: Text(label),
    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Choose $label in Explore to filter events.'))),
    backgroundColor: Colors.white, side: const BorderSide(color: Color(0xFFE9EBF2)),
  ));
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});
  final String title;
  @override
  Widget build(BuildContext context) => Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800));
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.icon, required this.title, required this.message});
  final IconData icon; final String title; final String message;
  @override
  Widget build(BuildContext context) => Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
    Icon(icon, size: 52, color: AppTheme.muted), const SizedBox(height: 12),
    Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)), const SizedBox(height: 6),
    Text(message, textAlign: TextAlign.center, style: const TextStyle(color: AppTheme.muted)),
  ]));
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry});
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
    const Icon(Icons.cloud_off_outlined, size: 44), const SizedBox(height: 10), const Text('Could not load events'),
    TextButton(onPressed: onRetry, child: const Text('Try again')),
  ]));
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({required this.icon, required this.title, required this.onTap});
  final IconData icon; final String title; final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => ListTile(contentPadding: EdgeInsets.zero, leading: Icon(icon), title: Text(title), trailing: const Icon(Icons.chevron_right), onTap: onTap);
}

void _openEvent(BuildContext context, Event event) {
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => EventDetailPage(event: event)));
}
