import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../services/firestore_service.dart';
import '../models/menu_package.dart';

class AdminMenuManagementScreen extends StatefulWidget {
  const AdminMenuManagementScreen({super.key});

  @override
  State<AdminMenuManagementScreen> createState() =>
      _AdminMenuManagementScreenState();
}

class _AdminMenuManagementScreenState extends State<AdminMenuManagementScreen> {
  final service = FirestoreService();

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.getAdminTheme(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Menu Management'),
          actions: [
            TextButton.icon(
                onPressed: () {
                  Navigator.pushNamed(context, '/admin_add_edit_menu')
                      .then((_) => setState(() {}));
                },
                icon: const Icon(Icons.add, color: Colors.white),
                label: const Text('Add', style: TextStyle(color: Colors.white)))
          ],
        ),
        body: StreamBuilder<List<MenuPackage>>(
          stream: service.getPackages(),
          builder: (context, snapshot) {
            if (snapshot.hasError)
              return Center(child: Text('Error: ${snapshot.error}'));
            if (snapshot.connectionState == ConnectionState.waiting)
              return const Center(child: CircularProgressIndicator());

            final packages = snapshot.data ?? [];
            if (packages.isEmpty)
              return const Center(child: Text('No packages found.'));

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: packages.length,
              itemBuilder: (context, index) {
                final pkg = packages[index];
                return _buildAdminPackageCard(pkg);
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildAdminPackageCard(MenuPackage pkg) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image Header (Small)
          Container(
            height: 120,
            decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(12)),
                image: const DecorationImage(
                  image: AssetImage('assets/images/placeholder_food.png'),
                  fit: BoxFit.cover,
                )),
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Chip(
                    label: Text(pkg.category), backgroundColor: Colors.white),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(pkg.name,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('RM ${pkg.price.toStringAsFixed(2)} / guest',
                    style: const TextStyle(
                        color: AppTheme.clientPrimary,
                        fontWeight: FontWeight
                            .bold)), // Keeping price orange for visibility
                const SizedBox(height: 8),
                Text(pkg.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.grey)),

                const Divider(height: 24),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pushNamed(context, '/admin_add_edit_menu',
                                  arguments: pkg)
                              .then((_) => setState(() {}));
                        },
                        icon: const Icon(Icons.edit, size: 18),
                        label: const Text('Edit'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          showDialog(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                    title: const Text('Delete Package?'),
                                    content: const Text(
                                        'This action cannot be undone.'),
                                    actions: [
                                      TextButton(
                                          onPressed: () => Navigator.pop(ctx),
                                          child: const Text('Cancel')),
                                      TextButton(
                                          onPressed: () async {
                                            await service.deletePackage(pkg.id);
                                            if (context.mounted)
                                              Navigator.pop(ctx);
                                          },
                                          child: const Text('Delete',
                                              style: TextStyle(
                                                  color: Colors.red))),
                                    ],
                                  ));
                        },
                        icon: const Icon(Icons.delete,
                            color: Colors.red, size: 18),
                        label: const Text('Delete',
                            style: TextStyle(color: Colors.red)),
                        style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.red)),
                      ),
                    )
                  ],
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
