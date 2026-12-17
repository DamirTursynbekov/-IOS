import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:final_project_android_hotelbooking/models/booking.dart';
import 'package:final_project_android_hotelbooking/providers/booking_store.dart';
import 'package:final_project_android_hotelbooking/state/preferences_store.dart';
import 'package:final_project_android_hotelbooking/state/hotel_store.dart';

import 'support/fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  Booking example(int days) => Booking(
    id: '1',
    hotel: 'Example',
    arrival: DateTime(2027, 3, 1),
    departure: DateTime(2027, 3, 1 + days),
    guests: 3,
    nightly: 120.5,
  );
  test(
    'Three guests need two rooms for two nights',
    () => expect(example(2).total, 482),
  );
  test(
    'Zero nights is rejected',
    () => expect(() => example(0), throwsFormatException),
  );
  test('Saved and cancelled bookings survive store recreation', () async {
    FlutterSecureStorage.setMockInitialValues({});
    final store = BookingStore();
    await store.load();
    expect(await store.save(example(2)), isTrue);
    final reopened = BookingStore();
    await reopened.load();
    expect(reopened.items.single.guests, 3);
    expect(await reopened.cancel(reopened.items.single), isTrue);
    await store.load();
    expect(store.items.single.cancelled, isTrue);
  });
  test('Offline restart restores the hotel directory and its rates', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await PreferencesStore.load();
    final live = HotelStore(service: fixtureService(), preferences: prefs);
    await live.load();
    await live.ratesSettled;
    await prefs.pendingWrites;
    final offline = HotelStore(
      service: fixtureService(offline: () => true),
      preferences: await PreferencesStore.load(),
    );
    await offline.load();
    expect(offline.showingCache, isTrue);
    expect(offline.hotels.first.name, live.hotels.first.name);
    expect(offline.hotels.first.pricePerNight, live.hotels.first.pricePerNight);
  });
}
