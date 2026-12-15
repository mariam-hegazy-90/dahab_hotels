import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'preferences_provider.dart';

/// The names of the saved hotels. A Notifier, because the person changes
/// this list with the heart button, and the change must be saved too.
class FavoritesNotifier extends Notifier<Set<String>> {
  static const String _favoritesKey = 'favorite_hotels';

  @override
  Set<String> build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final saved = prefs.getStringList(_favoritesKey) ?? const <String>[];
    return saved.toSet();
  }

  Future<void> toggle(String hotelName) async {
    final next = <String>{...state};
    if (next.contains(hotelName)) {
      next.remove(hotelName);
    } else {
      next.add(hotelName);
    }
    state = next;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setStringList(_favoritesKey, next.toList()..sort());
  }
}

final favoritesProvider =
    NotifierProvider<FavoritesNotifier, Set<String>>(FavoritesNotifier.new);
