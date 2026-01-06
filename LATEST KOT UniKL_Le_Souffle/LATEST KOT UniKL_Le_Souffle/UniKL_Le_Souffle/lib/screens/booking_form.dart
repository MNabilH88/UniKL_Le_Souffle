import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../utils/app_theme.dart';
import '../services/firestore_service.dart';
import '../services/mock_data.dart';
import '../models/menu_package.dart';
import '../models/reservation.dart';

class BookingFormScreen extends StatefulWidget {
  const BookingFormScreen({super.key});

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final _formKey = GlobalKey<FormState>();

  // Form Fields
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  String _selectedTime = '12:00 PM';
  int _guestCount = 2;
  final _nameController =
      TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _specialRequestsController = TextEditingController();

  final int _maxGuestPerSlot = 10;
  Map<String, int> _slotOccupancy = {};
  bool _isLoadingAvailability = false;

  final List<String> _timeSlots = [
    '11:00 AM',
    '11:30 AM',
    '12:00 PM',
    '12:30 PM',
    '01:00 PM',
    '01:30 PM',
    '06:00 PM',
    '06:30 PM',
    '07:00 PM',
    '07:30 PM',
    '08:00 PM'
  ];

  @override
  void initState() {
    super.initState();
    // Pre-fill with current user info
    final user = MockDataService().currentUser;
    if (user != null) {
      _nameController.text = user.name;
      _emailController.text = user.email;
      _phoneController.text = user.phone;
    }
    _checkAvailability();
  }

  Future<void> _checkAvailability() async {
    setState(() => _isLoadingAvailability = true);
    try {
      final reservations =
          await FirestoreService().getReservationsForDate(_selectedDate);

      final Map<String, int> occupancy = {};
      for (var r in reservations) {
        if (r.status != 'Cancelled') {
          occupancy[r.timeSlot] =
              (occupancy[r.timeSlot] ?? 0) + r.numberOfGuests;
        }
      }

      setState(() {
        _slotOccupancy = occupancy;
        _isLoadingAvailability = false;

        final currentOccupancy = _slotOccupancy[_selectedTime] ?? 0;
        if (currentOccupancy + _guestCount > _maxGuestPerSlot) {

        }
      });
    } catch (e) {
      print('Error checking availability: $e');
      setState(() => _isLoadingAvailability = false);
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: AppTheme.getClientTheme().copyWith(
            colorScheme:
                const ColorScheme.light(primary: AppTheme.clientPrimary),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
      _checkAvailability();
    }
  }

  bool _isBooking = false;

  Future<void> _submitBooking(MenuPackage pkg) async {
    if (_formKey.currentState!.validate()) {
      // Final availability check before submitting
      final currentOccupancy = _slotOccupancy[_selectedTime] ?? 0;
      if (currentOccupancy + _guestCount > _maxGuestPerSlot) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text(
                  'Selected time slot is fully booked for this number of guests. Please choose another time or reduce guests.')),
        );
        return;
      }

      setState(() => _isBooking = true);
      final total = pkg.price * _guestCount;

      // Create Reservation Object
      final id = DateTime.now().millisecondsSinceEpoch.toString();

      final newReservation = Reservation(
        id: id,
        confirmationNumber:
            'RB-${DateTime.now().year}-${id.substring(8)}', // simple gen
        userId: MockDataService().currentUser?.id ?? 'guest',
        packageId: pkg.id,
        date: _selectedDate,
        timeSlot: _selectedTime,
        numberOfGuests: _guestCount,
        totalPrice: total,
        status: 'Pending',
        createdAt: DateTime.now(),
        bookerName: _nameController.text,
        bookerEmail: _emailController.text,
        bookerPhone: _phoneController.text,
        specialRequests: _specialRequestsController.text,
      );

      try {
        await FirestoreService().addReservation(newReservation);
        MockDataService()
            .addReservation(newReservation); // Sync for local session
        if (mounted)
          Navigator.pushReplacementNamed(context, '/booking_summary',
              arguments: newReservation);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text('Error booking: $e')));
          setState(() => _isBooking = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final MenuPackage? pkg =
        ModalRoute.of(context)!.settings.arguments as MenuPackage?;
    if (pkg == null)
      return const Scaffold(
          body: Center(child: Text('Error: No package selected')));

    return Theme(
      data: AppTheme.getClientTheme(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Book Your Table')),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  // Price Summary Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.orange.shade200),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Total Price',
                                    style: TextStyle(color: Colors.grey)),
                                Text(
                                    'RM ${(pkg.price * _guestCount).toStringAsFixed(2)}',
                                    style: const TextStyle(
                                        fontSize: 20,
                                        color: AppTheme.clientSecondary,
                                        fontWeight: FontWeight.bold)),
                              ],
                            ),
                            const Icon(Icons.trending_up, color: Colors.orange)
                          ],
                        ),
                        const Divider(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                                '$_guestCount x RM ${pkg.price.toStringAsFixed(0)}'),
                            Text(
                                '+RM ${(pkg.price * _guestCount).toStringAsFixed(2)}'),
                          ],
                        )
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Form Fields
                  _buildSectionTitle('Select Date *'),
                  GestureDetector(
                    onTap: () => _selectDate(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today_outlined, size: 20),
                          const SizedBox(width: 12),
                          Text(DateFormat('EEEE, MMMM d, yyyy')
                              .format(_selectedDate)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  _buildSectionTitle('Select Time *'),
                  _isLoadingAvailability
                      ? const Padding(
                          padding: EdgeInsets.all(16),
                          child: LinearProgressIndicator())
                      : DropdownButtonFormField<String>(
                          value: _selectedTime,
                          items: _timeSlots.map((t) {
                            final occupied = _slotOccupancy[t] ?? 0;
                            final remaining = _maxGuestPerSlot - occupied;
                            // We can disable or show text
                            return DropdownMenuItem(
                                value: t,
                                enabled: remaining >=
                                    _guestCount,
                                child: Text(
                                  '$t (${remaining > 0 ? '$remaining seats left' : 'Full'})',
                                  style: TextStyle(
                                      color: remaining >= _guestCount
                                          ? Colors.black
                                          : Colors.grey),
                                ));
                          }).toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _selectedTime = v);
                          },
                          decoration: const InputDecoration(
                              prefixIcon: Icon(Icons.access_time)),
                          validator: (v) {
                            final occupied = _slotOccupancy[v] ?? 0;
                            if (occupied + _guestCount > _maxGuestPerSlot)
                              return 'Slot full';
                            return null;
                          },
                        ),
                  const SizedBox(height: 20),

                  _buildSectionTitle('Number of Guests *'),
                  DropdownButtonFormField<int>(
                    value: _guestCount,
                    items: [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
                        .map((i) => DropdownMenuItem(
                            value: i, child: Text('$i Guests')))
                        .toList(),
                    onChanged: (v) => setState(() => _guestCount = v!),
                    decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.people_outline)),
                  ),
                  const SizedBox(height: 20),

                  _buildSectionTitle('Contact Information'),
                  _buildContactField(
                    controller: _nameController,
                    label: 'Full Name *',
                    icon: Icons.person_outline,
                  ),
                  const SizedBox(height: 16),
                  _buildContactField(
                    controller: _emailController,
                    label: 'Email Address *',
                    icon: Icons.email_outlined,
                  ),
                  const SizedBox(height: 16),
                  _buildContactField(
                    controller: _phoneController,
                    label: 'Phone Number *',
                    icon: Icons.phone_outlined,
                  ),
                  const SizedBox(height: 16),
                  _buildSectionTitle('Special Requests'),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TextFormField(
                      controller: _specialRequestsController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText:
                            'Any allergies, dietary restrictions, or special occasions?',
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.all(16),
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                        onPressed:
                            _isBooking ? null : () => _submitBooking(pkg),
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          elevation: 2,
                        ),
                        child: _isBooking
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white))
                            : Text(
                                'Continue to Summary - RM ${(pkg.price * _guestCount).toStringAsFixed(2)}',
                                style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold))),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 4),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _buildContactField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextFormField(
        controller: controller,
        validator: (v) => v!.isEmpty ? 'Required' : null,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.grey.shade600),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          floatingLabelBehavior: FloatingLabelBehavior.auto,
        ),
      ),
    );
  }
} // End of Class
