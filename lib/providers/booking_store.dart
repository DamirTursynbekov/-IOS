import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/booking.dart';

class BookingStore extends ChangeNotifier {
  final storage = const FlutterSecureStorage();
  static const key = 'staygo.private.reservations.v1';
  List<Booking> _items = [];
  List<Booking> get items => List.unmodifiable(_items);
  bool busy = false;
  bool loaded = false;
  String? error;

  Future<void> load() async {
    if (busy) return;
    busy = true;
    error = null;
    notifyListeners();
    try {
      final raw = await storage.read(key: key);
      final rows = jsonDecode(raw ?? '[]') as List;
      _items = rows
          .map((row) => Booking.fromJson(row as Map<String, dynamic>))
          .toList();
      loaded = true;
    } catch (_) {
      error = 'Private booking history could not be opened. Please retry.';
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<bool> save(Booking item) async {
    if (busy || !loaded) return false;
    final next = [item, ..._items.where((b) => b.id != item.id)];
    busy = true;
    error = null;
    notifyListeners();
    try {
      await storage.write(
        key: key,
        value: jsonEncode(next.map((b) => b.toJson()).toList()),
      );
      _items = next;
      return true;
    } catch (_) {
      error = 'Could not save your booking.';
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<bool> cancel(Booking item) =>
      save(Booking.fromJson({...item.toJson(), 'cancelled': true}));
}
