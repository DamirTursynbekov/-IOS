// Keep the course Material API.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:final_project_android_hotelbooking/main.dart';
import 'package:final_project_android_hotelbooking/providers/booking_store.dart';
import 'package:final_project_android_hotelbooking/state/preferences_store.dart';
import 'package:final_project_android_hotelbooking/state/hotel_store.dart';
import 'package:final_project_android_hotelbooking/widgets/hotel_card.dart';
import 'package:final_project_android_hotelbooking/screens/booking_screen.dart';

import 'support/fixtures.dart';

void main() {
  for (final size in [const Size(320, 568), const Size(1024, 768)]) {
    testWidgets('Debounced search, details and bookmarks at $size', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({});
      final store = HotelStore(service: fixtureService());
      await store.load();
      await store.ratesSettled;
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: await PreferencesStore.load()),
            ChangeNotifierProvider.value(value: store),
            ChangeNotifierProvider(create: (_) => BookingStore()),
          ],
          child: const StayGoApp(),
        ),
      );
      await tester.enterText(find.byType(TextField), 'unlisted');
      await tester.pump(const Duration(milliseconds: 340));
      expect(find.text('No matching hotels.'), findsNothing);
      await tester.pump(const Duration(milliseconds: 20));
      expect(find.text('No matching hotels.'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Test Stay 0');
      await tester.pump(const Duration(milliseconds: 360));
      final title = find.descendant(
        of: find.byType(HotelCard),
        matching: find.text('Test Stay 0'),
      );
      if (size.width < 400) {
        await tester.drag(find.byType(CustomScrollView), const Offset(0, -370));
      }
      await tester.ensureVisible(title.first);
      await tester.pumpAndSettle();
      await tester.tap(title.first);
      await tester.pumpAndSettle();
      expect(find.text('Hotel details'), findsOneWidget);
      await tester.tap(find.byTooltip('Save hotel'));
      expect(store.favorites, hasLength(1));
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Saved'));
      await tester.pumpAndSettle();
      expect(find.text('Test Stay 0'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets(
    'Dates and guests determine quote, save opens history, cancellation updates it',
    (tester) async {
      FlutterSecureStorage.setMockInitialValues({});
      final store = BookingStore();
      await store.load();
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: store,
          child: MaterialApp(
            home: BookingScreen(hotelFixture(0).copyWith(pricePerNight: 125)),
          ),
        ),
      );
      await tester.tap(find.text('Choose check-in and check-out'));
      await tester.pumpAndSettle();
      final start = DateUtils.dateOnly(DateTime.now())
          .add(const Duration(days: 10));
      Navigator.of(tester.element(find.byType(DateRangePickerDialog))).pop(
        DateTimeRange(start: start, end: start.add(const Duration(days: 2))),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DropdownButton<int>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Guests: 3').last);
      await tester.pumpAndSettle();
      expect(find.textContaining('Total: USD 500.00'), findsOneWidget);
      await tester.tap(find.text('Save demo booking'));
      await tester.pumpAndSettle();
      expect(find.text('My demo bookings'), findsOneWidget);
      await tester.tap(find.text('Cancel demo booking'));
      await tester.pumpAndSettle();
      expect(find.text('Cancelled'), findsOneWidget);
    },
  );
}
