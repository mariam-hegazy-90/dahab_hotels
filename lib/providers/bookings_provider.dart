import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/booking.dart';
import 'preferences_provider.dart';

/// The bookings saved on the phone. A Notifier because the person adds and
/// cancels them, and every change is written to shared_preferences at once.
class BookingsNotifier extends Notifier<List<Booking>> {
  static const String _bookingsKey = 'bookings';

  @override
  List<Booking> build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final saved = prefs.getStringList(_bookingsKey) ?? const <String>[];
    return saved.map(Booking.fromStorage).whereType<Booking>().toList();
  }

  Future<void> add(Booking booking) async {
    // Newest first, so the last booking is the one at the top of the list.
    state = <Booking>[booking, ...state];
    await _save();
  }

  Future<void> cancel(String id) async {
    state = state.where((booking) => booking.id != id).toList();
    await _save();
  }

  Future<void> _save() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setStringList(
      _bookingsKey,
      state.map((booking) => booking.toStorage()).toList(),
    );
  }
}

final bookingsProvider = NotifierProvider<BookingsNotifier, List<Booking>>(
  BookingsNotifier.new,
);
