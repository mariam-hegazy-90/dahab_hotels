import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/auth_provider.dart';
import '../providers/bookings_provider.dart';
import '../providers/favorites_provider.dart';
import '../router/routes.dart';
import '../theme/app_theme.dart';

/// Who is signed in, plus the log out button.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final favorites = ref.watch(favoritesProvider);
    final bookings = ref.watch(bookingsProvider);
    final name = auth.name ?? 'Guest';
    final initial = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const SizedBox(height: 24),
            CircleAvatar(
              radius: 44,
              backgroundColor: AppColors.brandDeep,
              child: Text(
                initial,
                style: const TextStyle(
                  fontSize: 34,
                  color: AppColors.card,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              name,
              textAlign: TextAlign.center,
              style: AppTextStyles.screenTitle,
            ),
            const SizedBox(height: 6),
            Text(
              '${favorites.length} saved hotel${favorites.length == 1 ? '' : 's'}',
              textAlign: TextAlign.center,
              style: AppTextStyles.caption,
            ),
            const SizedBox(height: 18),
            _buildDetails(context, auth),
            const SizedBox(height: 12),
            Card(
              elevation: 0,
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: ListTile(
                leading: const Icon(Icons.event_note_outlined),
                title: const Text('My bookings'),
                subtitle: Text(
                  bookings.length == 1
                      ? '1 booking'
                      : '${bookings.length} bookings',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.pushNamed(AppRoutes.bookingsName),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 0,
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: const ListTile(
                leading: Icon(Icons.school_outlined),
                title: Text('Mobile applications course project'),
                subtitle: Text('Dahab hotels directory'),
              ),
            ),
            const SizedBox(height: 32),
            OutlinedButton.icon(
              icon: const Icon(Icons.logout),
              label: const Text('Log out'),
              onPressed: () => ref.read(authProvider.notifier).signOut(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetails(BuildContext context, AuthState auth) {
    final email = auth.email;
    final phone = auth.phone;
    final hasEmail = email != null && email.isNotEmpty;
    final hasPhone = phone != null && phone.isNotEmpty;
    if (!hasEmail && !hasPhone) return const SizedBox.shrink();

    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (email != null && email.isNotEmpty)
            ListTile(
              leading: const Icon(Icons.email_outlined),
              title: const Text('Email'),
              subtitle: Text(email),
            ),
          if (phone != null && phone.isNotEmpty)
            ListTile(
              leading: const Icon(Icons.phone_outlined),
              title: const Text('Phone'),
              subtitle: Text(phone),
            ),
        ],
      ),
    );
  }
}
