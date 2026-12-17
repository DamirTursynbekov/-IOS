import 'dart:async';

// Keep the course Material API.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/hotel.dart';
import '../providers/booking_store.dart';
import '../services/hotel_places_service.dart';
import '../state/hotel_store.dart';
import '../state/preferences_store.dart';
import '../widgets/hotel_card.dart';
import 'hotel_screen.dart';
import 'booking_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int tab = 0;
  String query = '';
  bool budget = false;
  bool rated = false;
  Timer? timer;
  final search = TextEditingController();
  @override
  void dispose() {
    timer?.cancel();
    search.dispose();
    super.dispose();
  }

  void open(Hotel hotel) {
    final store = context.read<HotelStore>();
    store.loadRateIfNeeded(hotel);
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => HotelScreen(
          hotel: hotel,
          store: store,
          isFavorite: store.isFavorite(hotel.id),
          onToggleFavorite: () => store.toggleFavorite(hotel),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<HotelStore>();
    final count = context
        .watch<BookingStore>()
        .items
        .where((b) => !b.cancelled)
        .length;
    final results = tab == 1
        ? store.favorites
        : store.availableHotels
              .where(
                (hotel) =>
                    '${hotel.name} ${hotel.city}'.toLowerCase().contains(
                      query,
                    ) &&
                    (!budget ||
                        (hotel.hasPrice && hotel.pricePerNight <= 200)) &&
                    (!rated || hotel.rating >= 4),
              )
              .toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(['StayGo', 'Saved hotels', 'My profile'][tab]),
        actions: [
          IconButton(
            tooltip: 'Bookings',
            icon: Badge(
              label: Text('$count'),
              isLabelVisible: count > 0,
              child: const Icon(Icons.event_available),
            ),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const BookingHistory()),
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.travel_explore),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_border),
            label: 'Saved',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
      body: SafeArea(
        child: tab == 2
            ? const _Profile()
            : RefreshIndicator(
                onRefresh: store.reset,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    if (tab == 0)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Popular stays',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineMedium,
                              ),
                              DropdownButton<HotelCity>(
                                isExpanded: true,
                                value: store.city,
                                items: [
                                  for (final city in hotelCities)
                                    DropdownMenuItem(
                                      value: city,
                                      child: Text(city.name),
                                    ),
                                ],
                                onChanged: (c) {
                                  if (c != null) store.browseCity(c);
                                },
                              ),
                              TextField(
                                controller: search,
                                decoration: const InputDecoration(
                                  labelText: 'Search name or city',
                                  prefixIcon: Icon(Icons.search),
                                ),
                                onChanged: (value) {
                                  timer?.cancel();
                                  timer = Timer(
                                    const Duration(milliseconds: 350),
                                    () => setState(
                                      () => query = value.trim().toLowerCase(),
                                    ),
                                  );
                                },
                              ),
                              Wrap(
                                spacing: 8,
                                children: [
                                  FilterChip(
                                    label: const Text('USD 200 or less'),
                                    selected: budget,
                                    onSelected: (v) =>
                                        setState(() => budget = v),
                                  ),
                                  FilterChip(
                                    label: const Text('Rating 4+'),
                                    selected: rated,
                                    onSelected: (v) =>
                                        setState(() => rated = v),
                                  ),
                                ],
                              ),
                              if (store.showingCache)
                                TextButton.icon(
                                  onPressed: store.reset,
                                  icon: const Icon(Icons.cloud_off),
                                  label: const Text('Saved catalog · Retry'),
                                ),
                            ],
                          ),
                        ),
                      ),
                    if (tab == 0 &&
                        (store.state == HotelLoadState.loading ||
                            store.state == HotelLoadState.initial))
                      const SliverToBoxAdapter(
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (tab == 0 && store.state == HotelLoadState.error)
                      SliverToBoxAdapter(
                        child: Column(
                          children: [
                            Text(store.error ?? 'Connection failed'),
                            TextButton(
                              onPressed: store.reset,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      )
                    else if (results.isEmpty)
                      SliverToBoxAdapter(
                        child: Center(
                          child: Text(
                            tab == 1
                                ? 'No saved hotels yet.'
                                : 'No matching hotels.',
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.all(16),
                        sliver: SliverGrid.builder(
                          gridDelegate:
                              SliverGridDelegateWithMaxCrossAxisExtent(
                                maxCrossAxisExtent: 520,
                                mainAxisExtent:
                                    300 +
                                    MediaQuery.textScalerOf(context).scale(24),
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                              ),
                          itemCount: results.length,
                          itemBuilder: (_, i) {
                            final hotel = results[i];
                            return HotelCard(
                              hotel: hotel,
                              isFavorite: store.isFavorite(hotel.id),
                              onTap: () => open(hotel),
                              onFavorite: () => store.toggleFavorite(hotel),
                              isPriceLoading: store.isRateLoading(hotel.id),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _Profile extends StatelessWidget {
  const _Profile();
  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<PreferencesStore>();
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          prefs.displayName,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        TextFormField(
          initialValue: prefs.displayName,
          decoration: const InputDecoration(labelText: 'Display name'),
          onFieldSubmitted: prefs.saveDisplayName,
        ),
        SwitchListTile(
          title: const Text('Dark theme'),
          value: prefs.darkMode,
          onChanged: prefs.isSaving ? null : prefs.setDarkMode,
        ),
        if (prefs.error != null) Text(prefs.error!),
      ],
    );
  }
}
