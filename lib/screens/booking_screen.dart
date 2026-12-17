// Keep the course Material API.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/booking.dart';
import '../models/hotel.dart';
import '../providers/booking_store.dart';

String shortDate(DateTime day) => day.toIso8601String().split('T').first;

class BookingScreen extends StatefulWidget {
  const BookingScreen(this.hotel, {super.key});
  final Hotel hotel;
  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  DateTimeRange? dates;
  int guests = 1;
  Future<void> pickDates() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final range = await showDateRangePicker(
      context: context,
      firstDate: today,
      lastDate: DateTime(today.year + 2, today.month, today.day),
      initialDateRange: dates,
    );
    if (range == null || !mounted) return;
    if (!range.end.isAfter(range.start)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choose at least one night.')),
      );
      return;
    }
    setState(() => dates = range);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<BookingStore>();
    final range = dates;
    final rate = widget.hotel.hasPrice ? widget.hotel.pricePerNight : 100.0;
    final quote = range == null
        ? null
        : Booking(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            hotel: widget.hotel.name,
            arrival: range.start,
            departure: range.end,
            guests: guests,
            nightly: rate,
          );
    return Scaffold(
      appBar: AppBar(title: const Text('Plan a stay')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            widget.hotel.name,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const Text(
            'Local demo booking. No payment or reservation is sent to the hotel.',
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: pickDates,
            icon: const Icon(Icons.date_range),
            label: Text(
              range == null
                  ? 'Choose check-in and check-out'
                  : '${shortDate(range.start)} → ${shortDate(range.end)}',
            ),
          ),
          DropdownButton<int>(
            value: guests,
            isExpanded: true,
            items: [
              for (var n = 1; n <= 4; n++)
                DropdownMenuItem(value: n, child: Text('Guests: $n')),
            ],
            onChanged: (n) => setState(() => guests = n ?? 1),
          ),
          Text(
            widget.hotel.hasPrice
                ? 'Estimate uses the displayed nightly rate.'
                : 'Demo rate: USD 100 per room per night.',
          ),
          const Text('Up to two guests per room.'),
          if (quote != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Text(
                '${quote.nights} nights × ${quote.rooms} rooms × USD ${rate.toStringAsFixed(2)}\nTotal: USD ${quote.total.toStringAsFixed(2)}',
              ),
            ),
          if (store.error != null) Text(store.error!),
          if (!store.loaded && !store.busy)
            TextButton(
              onPressed: store.load,
              child: const Text('Retry private storage'),
            ),
          FilledButton(
            onPressed: quote == null || !store.loaded || store.busy
                ? null
                : () async {
                    final ok = await context.read<BookingStore>().save(quote);
                    if (ok && context.mounted) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => const BookingHistory(),
                        ),
                      );
                    }
                  },
            child: const Text('Save demo booking'),
          ),
        ],
      ),
    );
  }
}

class BookingHistory extends StatelessWidget {
  const BookingHistory({super.key});
  @override
  Widget build(BuildContext context) {
    final store = context.watch<BookingStore>();
    return Scaffold(
      appBar: AppBar(title: const Text('My demo bookings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (store.busy) const LinearProgressIndicator(),
          if (store.error != null) Text(store.error!),
          if (!store.loaded && !store.busy)
            TextButton(onPressed: store.load, child: const Text('Retry')),
          if (store.loaded && store.items.isEmpty)
            const Text('No demo bookings yet. Choose a hotel to start.'),
          for (final item in store.items)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.hotel,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      '${shortDate(item.arrival)} → ${shortDate(item.departure)}',
                    ),
                    Text(
                      '${item.guests} guests · USD ${item.total.toStringAsFixed(2)}',
                    ),
                    if (item.cancelled)
                      const Text('Cancelled')
                    else
                      TextButton(
                        onPressed: store.busy ? null : () => store.cancel(item),
                        child: const Text('Cancel demo booking'),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
