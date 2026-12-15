import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'preferences_provider.dart';

/// What the app knows about the person using it.
class AuthState {
  const AuthState({
    this.name,
    this.email,
    this.phone,
    this.hasOnboarded = false,
  });

  final String? name;
  final String? email;
  final String? phone;
  final bool hasOnboarded;

  bool get isSignedIn => name != null && name!.trim().isNotEmpty;
}

/// Holds the auth state and writes it to the phone, so it survives a restart.
class AuthNotifier extends Notifier<AuthState> {
  static const String _nameKey = 'user_name';
  static const String _emailKey = 'user_email';
  static const String _phoneKey = 'user_phone';
  static const String _onboardedKey = 'has_seen_onboarding';

  @override
  AuthState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return AuthState(
      name: prefs.getString(_nameKey),
      email: prefs.getString(_emailKey),
      phone: prefs.getString(_phoneKey),
      hasOnboarded: prefs.getBool(_onboardedKey) ?? false,
    );
  }

  Future<void> completeOnboarding() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_onboardedKey, true);
    state = AuthState(
      name: state.name,
      email: state.email,
      phone: state.phone,
      hasOnboarded: true,
    );
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String phone,
  }) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_nameKey, name);
    await prefs.setString(_emailKey, email);
    await prefs.setString(_phoneKey, phone);
    await prefs.setBool(_onboardedKey, true);
    state = AuthState(
      name: name,
      email: email,
      phone: phone,
      hasOnboarded: true,
    );
  }

  Future<void> signOut() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.remove(_nameKey);
    await prefs.remove(_emailKey);
    await prefs.remove(_phoneKey);
    state = AuthState(hasOnboarded: state.hasOnboarded);
  }
}

final authProvider =
    NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);
