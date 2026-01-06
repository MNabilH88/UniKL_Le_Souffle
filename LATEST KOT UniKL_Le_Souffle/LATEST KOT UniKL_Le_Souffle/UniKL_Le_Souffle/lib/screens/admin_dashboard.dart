import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../services/mock_data.dart';
import '../services/firestore_service.dart';
import '../models/reservation.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final service = MockDataService();

  @override
  Widget build(BuildContext context) {
    // Calculate Stats
    final revenue = service.reservations
        .where((r) => r.status == 'Confirmed')
        .fold(0.0, (sum, r) => sum + r.totalPrice);

    final activeBookings = service.reservations
        .where((r) => r.status == 'Confirmed' || r.status == 'Pending')
        .length;

    final usersCount = service.users.where((u) => u.role == 'user').length;
    final packageCount = service.packages.length;

    return Theme(
      data: AppTheme.getAdminTheme(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Admin Panel'),
          automaticallyImplyLeading: false, // Hide back button
          actions: [
            StreamBuilder<List<Reservation>>(
              stream: FirestoreService().getReservations(),
              builder: (context, snapshot) {
                final pendingCount = (snapshot.data ?? [])
                    .where((r) => r.status == 'Pending')
                    .length;
                return Stack(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.notifications_none),
                      onPressed: () {
                        Navigator.pushNamed(
                            context, '/admin_reservations_management');
                      },
                    ),
                    if (pendingCount > 0)
                      Positioned(
                        right: 8,
                        top: 8,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 16,
                            minHeight: 16,
                          ),
                          child: Text(
                            '$pendingCount',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () {
                service.logout();
                Navigator.pushNamedAndRemoveUntil(
                    context, '/guest_home', (route) => false);
              },
            )
          ],
        ),
        body: StreamBuilder(
            stream: FirestoreService().getReservations(),
            builder: (context, resSnapshot) {
              return StreamBuilder(
                  stream: FirestoreService().getUsers(),
                  builder: (context, userSnapshot) {
                    return StreamBuilder(
                        stream: FirestoreService().getPackages(),
                        builder: (context, pkgSnapshot) {
                          final reservations = resSnapshot.data ?? [];
                          final users = userSnapshot.data ?? [];
                          final packages = pkgSnapshot.data ?? [];

                          final revenue = reservations
                              .where((r) => r.status == 'Confirmed')
                              .fold(0.0, (sum, r) => sum + r.totalPrice);

                          final activeBookings = reservations
                              .where((r) =>
                                  r.status == 'Confirmed' ||
                                  r.status == 'Pending')
                              .length;

                          final usersCount =
                              users.where((u) => u.role == 'user').length;
                          final packageCount = packages.length;

                          return SingleChildScrollView(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Management Dashboard',
                                    style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.grey)),
                                const SizedBox(height: 16),

                                // Stats Grid
                                GridView.count(
                                  crossAxisCount: 2,
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  mainAxisSpacing: 16,
                                  crossAxisSpacing: 16,
                                  childAspectRatio: 1.1,
                                  children: [
                                    _buildStatCard(
                                        'RM ${revenue.toStringAsFixed(2)}',
                                        'Total Revenue',
                                        Icons.trending_up,
                                        Colors.green),
                                    _buildStatCard(
                                        '$activeBookings',
                                        'Active Bookings',
                                        Icons.calendar_today,
                                        Colors.blue),
                                    _buildStatCard(
                                        '$usersCount',
                                        'Registered Users',
                                        Icons.people,
                                        Colors.orange),
                                    _buildStatCard(
                                        '$packageCount',
                                        'Menu Packages',
                                        Icons.restaurant_menu,
                                        Colors.purple),
                                  ],
                                ),
                                const SizedBox(height: 30),

                                const Text('Management Actions',
                                    style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.grey)),
                                const SizedBox(height: 16),

                                _buildActionTile(
                                    'Manage Menu Packages',
                                    Icons.restaurant,
                                    Colors.orange,
                                    () => Navigator.pushNamed(
                                            context, '/admin_menu_management')
                                        .then((_) => setState(() {}))),
                                const SizedBox(height: 12),
                                _buildActionTile(
                                    'Manage All Reservations',
                                    Icons.calendar_month,
                                    Colors.blue,
                                    () => Navigator.pushNamed(context,
                                            '/admin_reservations_management')
                                        .then((_) => setState(() {}))),
                                const SizedBox(height: 12),
                                _buildActionTile(
                                    'Manage User Accounts',
                                    Icons.people_outline,
                                    Colors.grey,
                                    () => Navigator.pushNamed(
                                            context, '/admin_user_management')
                                        .then((_) => setState(() {}))),
                              ],
                            ),
                          );
                        });
                  });
            }),
      ),
    );
  }

  Widget _buildStatCard(
      String value, String label, IconData icon, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            backgroundColor: color.withOpacity(0.1),
            child: Icon(icon, color: color),
          ),
          const SizedBox(height: 12),
          Text(value,
              style:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(label,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildActionTile(
      String title, IconData icon, Color color, VoidCallback onTap) {
    return Material(
      color: Colors.white, // For ripple effect
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade200),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                    color: color, borderRadius: BorderRadius.circular(8)),
                child: Icon(icon, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 16),
              Expanded(
                  child: Text(title,
                      style: const TextStyle(fontWeight: FontWeight.bold))),
              const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
