import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/booking.dart';
import '../models/hotel.dart';
import '../providers/bookings_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_button.dart';
import '../widgets/hotel_photo.dart';
import '../widgets/section_title.dart';

/// The booking form: arrival date, nights, guests and phone.
/// It saves a note on the phone. No payment, no server.
class BookingScreen extends ConsumerStatefulWidget {
  const BookingScreen({super.key, required this.hotel});

  final Hotel hotel;

  @override
  ConsumerState<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends ConsumerState<BookingScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _arrivalController = TextEditingController();
  final TextEditingController _nightsController = TextEditingController(
    text: '1',
  );
  final TextEditingController _guestsController = TextEditingController(
    text: '2',
  );
  final TextEditingController _phoneController = TextEditingController();
  DateTime? _arrival;
  bool _saving = false;

  @override
  void dispose() {
    _arrivalController.dispose();
    _nightsController.dispose();
    _guestsController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickArrival() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _arrival ?? today,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
      helpText: 'Arrival date',
    );
    if (picked == null) return;
    setState(() {
      _arrival = picked;
      _arrivalController.text = formatDate(picked);
    });
  }

  String? _validateArrival(String? value) {
    if (_arrival == null) return 'Please choose your arrival date';
    return null;
  }

  String? _validateNights(String? value) {
    final nights = int.tryParse((value ?? '').trim());
    if (nights == null) return 'Write how many nights';
    if (nights < 1) return 'At least one night';
    if (nights > 30) return 'Up to 30 nights';
    return null;
  }

  String? _validateGuests(String? value) {
    final guests = int.tryParse((value ?? '').trim());
    if (guests == null) return 'Write how many guests';
    if (guests < 1 || guests > 10) return 'From 1 to 10 guests';
    return null;
  }

  String? _validatePhone(String? value) {
    final digits = (value ?? '').replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return 'Please write your phone number';
    if (digits.length < 10 || digits.length > 15) {
      return 'Write a valid phone number with 10 to 15 digits';
    }
    return null;
  }

  Future<void> _saveBooking() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    setState(() => _saving = true);
    final booking = Booking(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      hotelName: widget.hotel.name,
      arrival: _arrival!,
      nights: int.parse(_nightsController.text.trim()),
      guests: int.parse(_guestsController.text.trim()),
      phone: _phoneController.text.trim(),
    );
    await ref.read(bookingsProvider.notifier).add(booking);
    if (!mounted) return;
    setState(() => _saving = false);

    // The confirmation. Then the form closes and the details page is back.
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Booking saved'),
        content: Text(
          '${booking.hotelName}\n${booking.summary}\n\n'
          'اتسجل على جهازك كحجز تجريبي — مفيش حجز فعلي اتبعت للفندق.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Done'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Book your stay')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _buildHotelCard(),
                const SizedBox(height: 20),
                const SectionTitle(text: 'Your stay'),
                const SizedBox(height: 12),
                _buildField(
                  controller: _arrivalController,
                  label: 'Arrival date',
                  icon: Icons.calendar_today_outlined,
                  validator: _validateArrival,
                  readOnly: true,
                  onTap: _pickArrival,
                ),
                const SizedBox(height: 12),
                _buildField(
                  controller: _nightsController,
                  label: 'Number of nights',
                  icon: Icons.nights_stay_outlined,
                  validator: _validateNights,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                _buildField(
                  controller: _guestsController,
                  label: 'Number of guests',
                  icon: Icons.people_outline,
                  validator: _validateGuests,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                _buildField(
                  controller: _phoneController,
                  label: 'Phone number',
                  icon: Icons.phone_outlined,
                  validator: _validatePhone,
                  keyboardType: TextInputType.phone,
                  action: TextInputAction.done,
                  onSubmitted: (_) => _saveBooking(),
                ),
                const SizedBox(height: 14),
                const Text(
                  'حجز تجريبي: بيتسجل على الجهاز بس ومفيش حجز فعلي بيتبعت للفندق.',
                  textAlign: TextAlign.right,
                  style: AppTextStyles.label,
                ),
                const SizedBox(height: 16),
                GradientButton(
                  label: _saving ? 'Saving...' : 'Save booking',
                  icon: Icons.check,
                  onPressed: _saving ? null : _saveBooking,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHotelCard() {
    return Row(
      children: <Widget>[
        HotelPhoto(
          path: widget.hotel.image,
          width: 72,
          height: 72,
          borderRadius: 12,
          iconSize: 24,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(widget.hotel.name, style: AppTextStyles.cardTitle),
              if (widget.hotel.address != null)
                Text(widget.hotel.address!, style: AppTextStyles.caption),
              if (widget.hotel.priceRange != null)
                Text(widget.hotel.priceRange!, style: AppTextStyles.price),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String? Function(String?) validator,
    TextInputType keyboardType = TextInputType.text,
    TextInputAction action = TextInputAction.next,
    bool readOnly = false,
    VoidCallback? onTap,
    ValueChanged<String>? onSubmitted,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: action,
      validator: validator,
      readOnly: readOnly,
      onTap: onTap,
      onFieldSubmitted: onSubmitted,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.favourite),
        ),
      ),
    );
  }
}
