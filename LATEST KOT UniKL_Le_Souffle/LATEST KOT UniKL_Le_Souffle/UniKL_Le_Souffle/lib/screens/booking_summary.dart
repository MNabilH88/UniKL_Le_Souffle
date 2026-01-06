import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../utils/app_theme.dart';
import '../models/reservation.dart';
import '../models/menu_package.dart';
import '../services/firestore_service.dart';

class BookingSummaryScreen extends StatefulWidget {
  const BookingSummaryScreen({super.key});

  @override
  State<BookingSummaryScreen> createState() => _BookingSummaryScreenState();
}

class _BookingSummaryScreenState extends State<BookingSummaryScreen> {
  late Reservation _reservation;
  MenuPackage? _pkg;
  bool _isLoading = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isLoading) {
      final args = ModalRoute.of(context)!.settings.arguments as Reservation?;
      if (args != null) {
        _reservation = args;
        _loadPackage(_reservation.packageId);
      } else {
        setState(() => _isLoading = false);
      }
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
          _pkg = pkg;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading package: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && _pkg == null) {
      // Check if arguments were null
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args == null)
        return const Scaffold(
            body: Center(child: Text('Error: No reservation data')));

      return Theme(
          data: AppTheme.getClientTheme(),
          child:
              const Scaffold(body: Center(child: CircularProgressIndicator())));
    }

    return Theme(
      data: AppTheme.getClientTheme(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Booking Confirmed')),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                // Confirmation Header
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppTheme.clientPrimary,
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(20)),
                  ),
                  child: Column(
                    children: [
                      const CircleAvatar(
                        backgroundColor: Colors.white,
                        radius: 30,
                        child: Icon(Icons.check,
                            size: 40, color: AppTheme.clientPrimary),
                      ),
                      const SizedBox(height: 16),
                      const Text('Reservation Confirmed!',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text('Ref: ${_reservation.confirmationNumber}',
                          style: const TextStyle(color: Colors.white70)),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.grey.shade200),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.05), blurRadius: 10)
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildRow(
                          Icons.restaurant, 'Package', _pkg?.name ?? 'Unknown'),
                      const Divider(height: 30),
                      _buildRow(
                          Icons.person,
                          'Booker Name',
                          _reservation.bookerName.isNotEmpty
                              ? _reservation.bookerName
                              : 'Guest'),
                      const Divider(height: 30),
                      _buildRow(
                          Icons.calendar_today,
                          'Date',
                          DateFormat('EEE, MMM d, yyyy')
                              .format(_reservation.date)),
                      const Divider(height: 30),
                      _buildRow(
                          Icons.access_time, 'Time', _reservation.timeSlot),
                      const Divider(height: 30),
                      _buildRow(Icons.people, 'Guests',
                          '${_reservation.numberOfGuests} Guests'),
                      const Divider(height: 30),
                      _buildRow(Icons.attach_money, 'Total Paid',
                          'RM ${_reservation.totalPrice.toStringAsFixed(2)}',
                          highlight: true),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pushNamedAndRemoveUntil(
                          context, '/user_dashboard', (route) => false);
                    },
                    child: const Text('Back to Home'),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pushNamed(context, '/my_reservations');
                    },
                    child: const Text('View All Bookings'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRow(IconData icon, String label, String value,
      {bool highlight = false}) {
    return Row(
      children: [
        Icon(icon, color: highlight ? AppTheme.clientPrimary : Colors.grey),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(color: Colors.grey, fontSize: 12)),
            Text(value,
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color:
                        highlight ? AppTheme.clientPrimary : Colors.black87)),
          ],
        )
      ],
    );
  }
}
