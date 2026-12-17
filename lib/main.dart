// Keep the course Material API.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'models/hotel.dart';
import 'providers/booking_store.dart';
import 'screens/home_screen.dart';
import 'screens/hotel_link_screen.dart';
import 'services/staygo_links.dart';
import 'state/hotel_store.dart';
import 'state/preferences_store.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await PreferencesStore.load();
  final store = HotelStore(preferences: preferences);
  store.restoreFavorites(
    preferences.readItems('saved_favorites_json', Hotel.fromSavedJson),
  );
  store.addListener(
    () => preferences.saveItems(
      'saved_favorites_json',
      store.favorites.map((hotel) => hotel.toSavedJson()).toList(),
    ),
  );
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: preferences),
        ChangeNotifierProvider.value(value: store),
        ChangeNotifierProvider(create: (_) => BookingStore()..load()),
      ],
      child: const StayGoApp(),
    ),
  );
  await store.load();
}

class StayGoApp extends StatelessWidget {
  const StayGoApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'StayGo',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    themeMode: context.watch<PreferencesStore>().darkMode
        ? ThemeMode.dark
        : ThemeMode.light,
    home: const HomeScreen(),
    onGenerateRoute: (settings) {
      final id = hotelIdFromLink(settings.name ?? '');
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => id == null
            ? Scaffold(
                appBar: AppBar(),
                body: const Center(child: Text('Hotel not found')),
              )
            : HotelLinkScreen(hotelId: id, store: context.read<HotelStore>()),
      );
    },
  );
}
