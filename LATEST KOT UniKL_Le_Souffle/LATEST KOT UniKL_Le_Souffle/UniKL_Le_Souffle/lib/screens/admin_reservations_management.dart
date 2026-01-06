import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../utils/app_theme.dart';
import '../services/firestore_service.dart';
import '../models/reservation.dart';
import '../models/menu_package.dart';

class AdminReservationsManagementScreen extends StatefulWidget {
  const AdminReservationsManagementScreen({super.key});

  @override
  State<AdminReservationsManagementScreen> createState() =>
      _AdminReservationsManagementScreenState();
}

class _AdminReservationsManagementScreenState
    extends State<AdminReservationsManagementScreen> {
  final _firestoreService = FirestoreService();
  List<MenuPackage> _packages = [];

  // Filter
  String _filterStatus = 'All'; // All, Confirmed, Pending, Cancelled

  @override
  void initState() {
    super.initState();
    _loadPackages();
  }

  Future<void> _loadPackages() async {
    try {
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
    return Theme(
      data: AppTheme.getAdminTheme(),
      child: Scaffold(
        appBar: AppBar(title: const Text('All Reservations')),
        body: StreamBuilder<List<Reservation>>(
            stream: _firestoreService.getReservations(),
            builder: (context, snapshot) {
              if (snapshot.hasError)
                return Center(child: Text('Error: ${snapshot.error}'));
              if (snapshot.connectionState == ConnectionState.waiting)
                return const Center(child: CircularProgressIndicator());

              final allReservations = snapshot.data ?? [];
              List<Reservation> filteredList = allReservations;
              if (_filterStatus != 'All') {
                filteredList = allReservations
                    .where((r) => r.status == _filterStatus)
                    .toList();
              }
              // Sort by recent
              filteredList.sort((a, b) => b.createdAt.compareTo(a.createdAt));

              return Column(
                children: [
                  // Summary Cards
                  Container(
                    padding: const EdgeInsets.all(16),
                    color: Colors.white,
                    child: Row(
                      children: [
                        Expanded(
                            child: _buildSummaryCard(
                                'Confirmed',
                                Colors.green,
                                allReservations
                                    .where((r) => r.status == 'Confirmed')
                                    .length)),
                        const SizedBox(width: 10),
                        Expanded(
                            child: _buildSummaryCard(
                                'Pending',
                                Colors.orange,
                                allReservations
                                    .where((r) => r.status == 'Pending')
                                    .length)),
                        const SizedBox(width: 10),
                        Expanded(
                            child: _buildSummaryCard(
                                'Cancelled',
                                Colors.red,
                                allReservations
                                    .where((r) => r.status == 'Cancelled')
                                    .length)),
                      ],
                    ),
                  ),

                  // Filter Dropdown
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      children: [
                        const Text("Filter: "),
                        DropdownButton<String>(
                          value: _filterStatus,
                          items: ['All', 'Confirmed', 'Pending', 'Cancelled']
                              .map((s) =>
                                  DropdownMenuItem(value: s, child: Text(s)))
                              .toList(),
                          onChanged: (v) => setState(() => _filterStatus = v!),
                        )
                      ],
                    ),
                  ),

                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: filteredList.length,
                      itemBuilder: (context, index) {
                        return _buildAdminReservationCard(filteredList[index]);
                      },
                    ),
                  )
                ],
              );
            }),
      ),
    );
  }

  Widget _buildSummaryCard(String title, Color color, int count) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 4)
        ],
      ),
      child: Column(
        children: [
          Text(count.toString(),
              style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.bold, color: color)),
          Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildAdminReservationCard(Reservation r) {
    final pkg = _getPackage(r.packageId);
    final String bookerName =
        r.bookerName.isNotEmpty ? r.bookerName : 'Guest (${r.userId})';
    final String contact =
        r.bookerPhone.isNotEmpty ? r.bookerPhone : r.bookerEmail;

    Color statusColor;
    switch (r.status) {
      case 'Confirmed':
        statusColor = Colors.green;
        break;
      case 'Pending':
        statusColor = Colors.orange;
        break;
      default:
        statusColor = Colors.red;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                  color: Colors.purple,
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(16))),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Confirmation',
                          style:
                              TextStyle(color: Colors.white70, fontSize: 10)),
                      Text(r.confirmationNumber,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(4)),
                        child: Text(r.status,
                            style: TextStyle(
                                color: statusColor,
                                fontSize: 12,
                                fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.edit,
                            color: Colors.white, size: 20),
                        onPressed: () {
                          Navigator.pushNamed(context, '/reservation_update',
                              arguments: r);
                        },
                        constraints: const BoxConstraints(),
                        padding: EdgeInsets.zero,
                      ),
                    ],
                  )
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Booked by $bookerName',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  if (contact.isNotEmpty)
                    Text('Contact: $contact',
                        style:
                            const TextStyle(color: Colors.grey, fontSize: 12)),
                  const Divider(height: 20),
                  Row(
                    children: [
                      Expanded(
                          child: _buildInfo(Icons.calendar_today,
                              DateFormat('MMM d, yyyy').format(r.date))),
                      Expanded(
                          child: _buildInfo(Icons.access_time, r.timeSlot)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: _buildInfo(Icons.restaurant, pkg.name)),
                      Expanded(
                          child: _buildInfo(Icons.attach_money,
                              'RM ${r.totalPrice.toStringAsFixed(2)}')),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (r.specialRequests.isNotEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(8),
                      color: Colors.grey.shade100,
                      child: Text('Note: ${r.specialRequests}',
                          style: const TextStyle(fontStyle: FontStyle.italic)),
                    ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value:
                        ['Confirmed', 'Pending', 'Cancelled'].contains(r.status)
                            ? r.status
                            : 'Pending',
                    decoration: const InputDecoration(
                        labelText: 'Update Status',
                        border: OutlineInputBorder(),
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
                    items: ['Confirmed', 'Pending', 'Cancelled']
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (v) {
                      _firestoreService.updateReservationStatus(r.id, v!);
                      // Stream will auto update UI
                    },
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildInfo(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey),
        const SizedBox(width: 8),
        Expanded(child: Text(text, overflow: TextOverflow.ellipsis)),
      ],
    );
  }
}
