import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../utils/app_theme.dart';
import '../services/firestore_service.dart';
import '../models/reservation.dart';
import '../models/menu_package.dart';

class ReservationUpdateScreen extends StatefulWidget {
  const ReservationUpdateScreen({super.key});

  @override
  State<ReservationUpdateScreen> createState() =>
      _ReservationUpdateScreenState();
}

class _ReservationUpdateScreenState extends State<ReservationUpdateScreen> {
  late Reservation _reservation;
  MenuPackage? _package;
  bool _isLoading = true;

  DateTime _selectedDate = DateTime.now();
  String _selectedTime = '12:00 PM';
  int _guestCount = 2;
  String _specialRequests = '';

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
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Load arguments and fetch data
    if (_isLoading && mounted) {
      final args = ModalRoute.of(context)!.settings.arguments as Reservation;
      _reservation = args;
      _loadPackage(args.packageId);

      // Init state
      _selectedDate = _reservation.date;
      _selectedTime = _reservation.timeSlot;
      _guestCount = _reservation.numberOfGuests;
      _specialRequests = _reservation.specialRequests;
    }
  }

  Future<void> _loadPackage(String id) async {
    try {
      final pkgs = await FirestoreService().getPackages().first;
      final pkg = pkgs.firstWhere((MenuPackage p) => p.id == id,
          orElse: () => MenuPackage(
              id: 'unknown',
              name: 'Unknown Package',
              description: '',
              price: 0,
              category: '',
              imageUrl: '',
              includes: []));

      if (mounted) {
        setState(() {
          _package = pkg;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading package: $e');
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) =>
          Theme(data: Theme.of(context), child: child!),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _saveChanges() async {
    if (_package == null) return;

    final newTotal = _package!.price * _guestCount;

    final updated = _reservation.copyWith(
      date: _selectedDate,
      timeSlot: _selectedTime,
      numberOfGuests: _guestCount,
      totalPrice: newTotal,
      specialRequests: _specialRequests,
    );

    try {
      await FirestoreService().addReservation(updated); // Acts as update
      if (mounted) {
        Navigator.pop(context); // Return to My Reservations
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Reservation updated successfully!')));
      }
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || _package == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Update Reservation')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Header info
            Text('Ref: ${_reservation.confirmationNumber}',
                style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 20),

            // Package Card (Static)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Package',
                      style: TextStyle(color: Colors.grey, fontSize: 12)),
                  Text(_package!.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(_package!.description,
                      style: const TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Price Preview
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange.shade200)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Updated Total Price'),
                  Text(
                      'RM ${(_package!.price * _guestCount).toStringAsFixed(2)}',
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.clientSecondary))
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Fields
            GestureDetector(
              onTap: () => _selectDate(context),
              child: AbsorbPointer(
                child: TextFormField(
                  controller: TextEditingController(
                      text: DateFormat('MMMM d, yyyy').format(_selectedDate)),
                  decoration: const InputDecoration(
                      labelText: 'Select Date',
                      prefixIcon: Icon(Icons.calendar_today)),
                ),
              ),
            ),
            const SizedBox(height: 16),

            DropdownButtonFormField<String>(
              value: _timeSlots.contains(_selectedTime)
                  ? _selectedTime
                  : _timeSlots[0],
              items: _timeSlots
                  .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                  .toList(),
              onChanged: (v) => setState(() => _selectedTime = v!),
              decoration: const InputDecoration(
                  labelText: 'Select Time',
                  prefixIcon: Icon(Icons.access_time)),
            ),
            const SizedBox(height: 16),

            DropdownButtonFormField<int>(
              value: _guestCount,
              items: [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
                  .map((i) =>
                      DropdownMenuItem(value: i, child: Text('$i Guests')))
                  .toList(),
              onChanged: (v) => setState(() => _guestCount = v!),
              decoration: const InputDecoration(
                  labelText: 'Number of Guests',
                  prefixIcon: Icon(Icons.people)),
            ),
            const SizedBox(height: 16),

            TextFormField(
              initialValue: _specialRequests,
              onChanged: (v) => _specialRequests = v,
              maxLines: 2,
              decoration: const InputDecoration(
                  labelText: 'Special Requests', alignLabelWithHint: true),
            ),

            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveChanges,
                child: const Text('Save Changes'),
              ),
            )
          ],
        ),
      ),
    );
  }
}
