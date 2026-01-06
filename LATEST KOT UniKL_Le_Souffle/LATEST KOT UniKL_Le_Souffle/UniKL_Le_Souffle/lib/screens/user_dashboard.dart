import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../services/mock_data.dart';
import '../models/user.dart';
import '../models/reservation.dart';
import '../services/firestore_service.dart';

class UserDashboard extends StatefulWidget {
  const UserDashboard({super.key});

  @override
  State<UserDashboard> createState() => _UserDashboardState();
}

class _UserDashboardState extends State<UserDashboard> {
  final User? currentUser = MockDataService().currentUser;

  @override
  Widget build(BuildContext context) {
    if (currentUser == null) {
      return const Scaffold(body: Center(child: Text('Please log in')));
    }

    return Theme(
      data: AppTheme.getClientTheme(),
      child: Scaffold(
        backgroundColor: const Color(0xFFF9FAFB),
        body: StreamBuilder<List<Reservation>>(
          stream: FirestoreService().getReservations(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final allReservations = snapshot.data ?? [];
            final myReservations = allReservations
                .where((r) => r.userId == currentUser!.id)
                .toList();

            // Determine active bookings
            final int activeBookings = myReservations
                .where((r) => r.status == 'Confirmed' || r.status == 'Pending')
                .length;
            final int totalHistory = myReservations.length;

            // Get upcoming confirmed reservation
            Reservation? upcoming;
            final now = DateTime.now();
            try {
              upcoming = myReservations.firstWhere((r) =>
                  r.status == 'Confirmed' &&
                  r.date.isAfter(now.subtract(const Duration(hours: 2))));
            } catch (e) {
              upcoming = null;
            }

            return Column(
              children: [
                // ... exactly the same header ...
                Container(
                  padding: const EdgeInsets.fromLTRB(24, 60, 24, 30),
                  color: AppTheme.clientSecondary,
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.restaurant,
                                  color: Colors.white, size: 32),
                              const SizedBox(width: 10),
                              const Text(
                                'UniKL Le Soufflé',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          GestureDetector(
                            onTap: () {
                              MockDataService().logout();
                              Navigator.pushNamedAndRemoveUntil(
                                  context, '/guest_home', (route) => false);
                            },
                            child: const Row(
                              children: [
                                Icon(Icons.logout, color: Colors.white70),
                                SizedBox(width: 5),
                                Text('Logout',
                                    style: TextStyle(color: Colors.white70)),
                              ],
                            ),
                          )
                        ],
                      ),
                      const SizedBox(height: 30),
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: Colors.white24,
                            radius: 30,
                            child: const Icon(Icons.person_outline,
                                size: 36, color: Colors.white),
                          ),
                          const SizedBox(width: 16),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Welcome back,',
                                style: TextStyle(
                                    color: Colors.white70, fontSize: 14),
                              ),
                              Text(
                                currentUser?.name ?? 'Guest',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold),
                              ),
                            ],
                          )
                        ],
                      )
                    ],
                  ),
                ),

                // Overlapping Stats Cards
                Transform.translate(
                  offset: const Offset(0, -30),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            count: activeBookings.toString(),
                            label: 'Active Bookings',
                            icon: Icons.calendar_today,
                            color: Colors.blue.shade100,
                            iconColor: Colors.blue,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildStatCard(
                            count: totalHistory.toString(),
                            label: 'Total Reservations',
                            icon: Icons.restaurant_menu,
                            color: Colors.green.shade100,
                            iconColor: Colors.green,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Scrollable Content
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    children: [
                      const Text('Quick Actions',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),

                      ElevatedButton(
                        onPressed: () =>
                            Navigator.pushNamed(context, '/menu_browsing'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.clientSecondary,
                          padding: const EdgeInsets.all(16),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.restaurant_menu),
                            SizedBox(width: 10),
                            Text('Browse Menu & Make Reservation'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton(
                        onPressed: () =>
                            Navigator.pushNamed(context, '/my_reservations'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.all(16),
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.calendar_view_day,
                                color: Colors.black87),
                            SizedBox(width: 10),
                            Text('View My Reservations',
                                style: TextStyle(color: Colors.black87)),
                          ],
                        ),
                      ),

                      const SizedBox(height: 30),

                      // Upcoming Card
                      if (upcoming == null)
                        _buildEmptyState()
                      else
                        _buildUpcomingCard(upcoming),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildStatCard(
      {required String count,
      required String label,
      required IconData icon,
      required Color color,
      required Color iconColor}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 5)),
        ],
      ),
      child: Column(
        children: [
          CircleAvatar(
            backgroundColor: color,
            child: Icon(icon, color: iconColor),
          ),
          const SizedBox(height: 12),
          Text(count,
              style:
                  const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.grey.shade100,
            child: const Icon(Icons.calendar_today, color: Colors.grey),
          ),
          const SizedBox(height: 16),
          const Text('No upcoming reservations',
              style: TextStyle(color: Colors.grey, fontSize: 16)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, '/menu_browsing'),
            child: const Text('Make a Reservation'),
          ),
        ],
      ),
    );
  }

  Widget _buildUpcomingCard(Reservation r) {
    // Find package name
    final pkg = MockDataService().packages.firstWhere(
        (p) => p.id == r.packageId,
        orElse: () => MockDataService().packages[0]);

    return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.orange.shade100),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Upcoming Reservation',
                style: TextStyle(
                    color: Colors.orange, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.restaurant, color: Colors.orange),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(pkg.name,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    Text(
                        '${r.date.day}/${r.date.month}/${r.date.year} • ${r.timeSlot}',
                        style: const TextStyle(color: Colors.grey)),
                    Text('${r.numberOfGuests} Guests',
                        style: const TextStyle(color: Colors.grey)),
                  ],
                )
              ],
            )
          ],
        ));
  }
}
