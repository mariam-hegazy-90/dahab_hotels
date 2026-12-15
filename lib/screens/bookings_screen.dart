import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/bookings_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/state_views.dart';

/// Everything the person booked, newest first, with a way to cancel one.
class BookingsScreen extends ConsumerWidget {
  const BookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookings = ref.watch(bookingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My bookings')),
      body: SafeArea(
        child: bookings.isEmpty
            ? const EmptyView(
                icon: Icons.event_note_outlined,
                message: 'No bookings yet. Open a hotel and tap Book.',
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 8, 16, 6),
                    child: Text(
                      'حجز تجريبي: بيتسجل على الجهاز بس ومفيش حجز فعلي بيتبعت للفندق.',
                      textAlign: TextAlign.right,
                      style: AppTextStyles.label,
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      itemCount: bookings.length,
                      itemBuilder: (context, index) {
                        final booking = bookings[index];
                        return Card(
                          elevation: 0,
                          color: Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest,
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            leading: const Icon(
                              Icons.event_available,
                              color: AppColors.brand,
                            ),
                            title: Text(
                              booking.hotelName,
                              style: AppTextStyles.cardTitle,
                            ),
                            subtitle: Text(
                              '${booking.summary}\n'
                              'Check-out ${booking.departureLabel}',
                              style: AppTextStyles.caption,
                            ),
                            isThreeLine: true,
                            trailing: IconButton(
                              tooltip: 'Cancel booking',
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () async {
                                await ref
                                    .read(bookingsProvider.notifier)
                                    .cancel(booking.id);
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text('Booking cancelled')),
                                );
                              },
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
