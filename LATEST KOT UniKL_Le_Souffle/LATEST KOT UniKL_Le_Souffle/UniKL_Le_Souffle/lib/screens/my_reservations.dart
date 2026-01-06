import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../utils/app_theme.dart';
import '../services/firestore_service.dart';
import '../services/mock_data.dart'; // Still needed for currentUser ID
import '../models/reservation.dart';
import '../models/menu_package.dart';

class MyReservationsScreen extends StatefulWidget {
  const MyReservationsScreen({super.key});

  @override
  State<MyReservationsScreen> createState() => _MyReservationsScreenState();
}

class _MyReservationsScreenState extends State<MyReservationsScreen> {
  final _firestoreService = FirestoreService();
  List<MenuPackage> _packages = [];

  @override
  void initState() {
    super.initState();
    _loadPackages();
  }

  Future<void> _loadPackages() async {
    try {
      // One-time fetch of packages for lookup
      final pkgs = await _firestoreService.getPackages().first;
      if (mounted) {
        setState(() {
          _packages = pkgs;
        });
      }
    } catch (e) {
      print('Error loading packages: $e');
    }
  }

  // Helper to get package details
  MenuPackage _getPackage(String id) {
    return _packages.firstWhere((p) => p.id == id,
        orElse: () => MenuPackage(
            id: 'unknown',
            name: 'Unknown Package',
            description: '',
            price: 0,
            category: '',
            imageUrl: '',
            includes: []));
  }

  @override
  Widget build(BuildContext context) {
    final user = MockDataService().currentUser;
    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('My Reservations')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock_outline, size: 60, color: Colors.grey),
              const SizedBox(height: 16),
              const Text("Please log in to view your reservations",
                  style: TextStyle(fontSize: 16, color: Colors.grey)),
              const SizedBox(height: 24),
              ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/login');
                  },
                  child: const Text('Login Now')),
            ],
          ),
        ),
      );
    }

    return Theme(
      data: AppTheme.getClientTheme(),
      child: Scaffold(
        appBar: AppBar(title: const Text('My Reservations')),
        body: StreamBuilder<List<Reservation>>(
            stream: _firestoreService.getReservations(),
            builder: (context, snapshot) {
              if (snapshot.hasError)
                return Center(child: Text('Error: ${snapshot.error}'));
              if (snapshot.connectionState == ConnectionState.waiting)
                return const Center(child: CircularProgressIndicator());

              final allReservations = snapshot.data ?? [];
              // Client-side filtering
              final reservations =
                  allReservations.where((r) => r.userId == user.id).toList();

              // Separate active and past
              final now = DateTime.now();
              final active = reservations
                  .where((r) =>
                      r.status != 'Cancelled' &&
                      r.date.isAfter(now.subtract(const Duration(hours: 2))))
                  .toList();
              final past = reservations
                  .where((r) =>
                      r.status == 'Cancelled' ||
                      r.date.isBefore(now.subtract(const Duration(hours: 2))))
                  .toList();

              // Sort
              active.sort((a, b) => a.date.compareTo(b.date));
              past.sort((a, b) => b.date.compareTo(a.date));

              return RefreshIndicator(
                onRefresh: () async {
                  setState(() {});
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (active.isEmpty && past.isEmpty)
                        const Center(
                            child: Padding(
                                padding: EdgeInsets.all(40),
                                child: Text("No reservations yet."))),
                      if (active.isNotEmpty) ...[
                        const Text('Active Reservations',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 10),
                        ...active
                            .map(
                                (r) => _buildReservationCard(r, isActive: true))
                            .toList(),
                        const SizedBox(height: 30),
                      ],
                      if (past.isNotEmpty) ...[
                        const Text('Past Reservations',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 10),
                        ...past
                            .map((r) =>
                                _buildReservationCard(r, isActive: false))
                            .toList(),
                      ]
                    ],
                  ),
                ),
              );
            }),
      ),
    );
  }

  Widget _buildReservationCard(Reservation r, {required bool isActive}) {
    final pkg = _getPackage(r.packageId);
    Color statusColor;
    switch (r.status) {
      case 'Confirmed':
        statusColor = Colors.green;
        break;
      case 'Pending':
        statusColor = Colors.orange;
        break;
      default:
        statusColor = Colors.grey;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(r.status,
                      style: TextStyle(
                          color: statusColor, fontWeight: FontWeight.bold)),
                ),
                const Spacer(),
                Text(r.confirmationNumber,
                    style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
            const Divider(height: 24),
            // Body
            Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.restaurant, color: Colors.orange),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    children: [
                      Align(
                          alignment: Alignment.centerLeft,
                          child: Text(pkg.name,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16))),
                      const SizedBox(height: 4),
                      Align(
                          alignment: Alignment.centerLeft,
                          child: Text(DateFormat('MMM d, yyyy').format(r.date),
                              style: const TextStyle(color: Colors.black87))),
                      Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                              '${r.timeSlot} • ${r.numberOfGuests} Guests',
                              style: const TextStyle(color: Colors.grey))),
                    ],
                  ),
                ),
                Text('RM ${r.totalPrice.toStringAsFixed(0)}',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: AppTheme.clientSecondary)),
              ],
            ),

            // Actions
            if (isActive) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        // Cancel Logic
                        showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                                  title: const Text("Cancel Reservation?"),
                                  content: const Text(
                                      "Are you sure? this cannot be undone."),
                                  actions: [
                                    TextButton(
                                        onPressed: () => Navigator.pop(ctx),
                                        child: const Text("Back")),
                                    TextButton(
                                        onPressed: () {
                                          _firestoreService
                                              .updateReservationStatus(
                                                  r.id, 'Cancelled');
                                          Navigator.pop(ctx);
                                        },
                                        child: const Text("Cancel Reservation",
                                            style:
                                                TextStyle(color: Colors.red))),
                                  ],
                                ));
                      },
                      style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.red),
                          foregroundColor: Colors.red),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pushNamed(context, '/reservation_update',
                            arguments: r);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.clientPrimary,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Edit'),
                    ),
                  ),
                ],
              )
            ]
          ],
        ),
      ),
    );
  }
}
