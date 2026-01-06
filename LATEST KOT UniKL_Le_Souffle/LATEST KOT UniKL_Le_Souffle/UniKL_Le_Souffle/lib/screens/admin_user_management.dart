import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../utils/app_theme.dart';
import '../services/firestore_service.dart';
import '../models/user.dart';

class AdminUserManagementScreen extends StatefulWidget {
  const AdminUserManagementScreen({super.key});

  @override
  State<AdminUserManagementScreen> createState() =>
      _AdminUserManagementScreenState();
}

class _AdminUserManagementScreenState extends State<AdminUserManagementScreen> {
  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.getAdminTheme(),
      child: Scaffold(
        appBar: AppBar(title: const Text('User Management')),
        body: StreamBuilder<List<User>>(
            stream: FirestoreService().getUsers(),
            builder: (context, snapshot) {
              if (snapshot.hasError)
                return Center(child: Text('Error: ${snapshot.error}'));
              if (snapshot.connectionState == ConnectionState.waiting)
                return const Center(child: CircularProgressIndicator());

              final allUsers = snapshot.data ?? [];
              final admins = allUsers.where((u) => u.role == 'admin').toList();
              final users = allUsers.where((u) => u.role == 'user').toList();

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text('Administrators (${admins.length})',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  ...admins.map((u) => _buildUserCard(u, canDelete: false)),
                  const SizedBox(height: 24),
                  Text('Users (${users.length})',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  ...users.map((u) => _buildUserCard(u, canDelete: true)),
                ],
              );
            }),
      ),
    );
  }

  Widget _buildUserCard(User user, {required bool canDelete}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor:
                      canDelete ? Colors.blue.shade100 : Colors.purple.shade100,
                  foregroundColor: canDelete ? Colors.blue : Colors.purple,
                  child: const Icon(Icons.person),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(user.name,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(width: 8),
                          if (!canDelete)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                  color: Colors.purple.shade50,
                                  borderRadius: BorderRadius.circular(4)),
                              child: const Text('Admin',
                                  style: TextStyle(
                                      fontSize: 10, color: Colors.purple)),
                            )
                          else
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                  color: Colors.blue.shade50,
                                  borderRadius: BorderRadius.circular(4)),
                              child: const Text('User',
                                  style: TextStyle(
                                      fontSize: 10, color: Colors.blue)),
                            )
                        ],
                      ),
                      Text('ID: ${user.id}',
                          style: const TextStyle(
                              fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            _buildInfoRow(Icons.email_outlined, user.email),
            const SizedBox(height: 8),
            _buildInfoRow(Icons.phone_outlined, user.phone),
            const SizedBox(height: 8),
            _buildInfoRow(Icons.calendar_today,
                'Joined ${DateFormat('MMM d, yyyy').format(user.joinDate)}'),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showEditUserDialog(user),
                    icon: const Icon(Icons.edit, size: 16),
                    label: const Text('Edit Details'),
                  ),
                ),
                if (canDelete) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                                    title: const Text('Delete User?'),
                                    content:
                                        const Text('This cannot be undone.'),
                                    actions: [
                                      TextButton(
                                          onPressed: () => Navigator.pop(ctx),
                                          child: const Text('Cancel')),
                                      TextButton(
                                          onPressed: () async {
                                            await FirestoreService()
                                                .deleteUser(user.id);
                                            Navigator.pop(ctx);
                                          },
                                          child: const Text('Delete',
                                              style: TextStyle(
                                                  color: Colors.red)))
                                    ]));
                      },
                      icon:
                          const Icon(Icons.delete, size: 16, color: Colors.red),
                      label: const Text('Delete',
                          style: TextStyle(color: Colors.red)),
                      style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.red)),
                    ),
                  ),
                ],
              ],
            )
          ],
        ),
      ),
    );
  }

  void _showEditUserDialog(User user) {
    final nameController = TextEditingController(text: user.name);
    final phoneController = TextEditingController(text: user.phone);
    final emailController = TextEditingController(text: user.email);
    final passwordController = TextEditingController();
    String role = user.role;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text('Edit User: ${user.name}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Full Name'),
                ),
                TextField(
                  controller: emailController,
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
                TextField(
                  controller: phoneController,
                  decoration: const InputDecoration(labelText: 'Phone'),
                ),
                TextField(
                  controller: passwordController,
                  decoration: const InputDecoration(
                    labelText: 'New Password (leave blank to keep current)',
                    hintText: 'Enter new password',
                  ),
                  obscureText: true,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: role,
                  decoration: const InputDecoration(labelText: 'Role'),
                  items: const [
                    DropdownMenuItem(value: 'user', child: Text('User')),
                    DropdownMenuItem(value: 'admin', child: Text('Admin')),
                  ],
                  onChanged: (val) {
                    if (val != null) setState(() => role = val);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final updatedUser = User(
                  id: user.id,
                  name: nameController.text.trim(),
                  email: emailController.text.trim(),
                  phone: phoneController.text.trim(),
                  password: '', // Password hash handled in service
                  role: role,
                  joinDate: user.joinDate,
                );

                await FirestoreService().updateUser(
                  updatedUser,
                  newPassword: passwordController.text.isNotEmpty
                      ? passwordController.text
                      : null,
                );

                if (mounted) Navigator.pop(ctx);
              },
              child: const Text('Save Changes'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(children: [
      Icon(icon, size: 16, color: Colors.grey),
      const SizedBox(width: 8),
      Text(text, style: const TextStyle(color: Colors.grey))
    ]);
  }
}
