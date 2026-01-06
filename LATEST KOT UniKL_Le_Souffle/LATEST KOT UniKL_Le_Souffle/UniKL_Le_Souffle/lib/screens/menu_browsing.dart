import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../services/firestore_service.dart';
import '../services/mock_data.dart';
import '../models/menu_package.dart';
import 'package:cached_network_image/cached_network_image.dart';

class MenuBrowsingScreen extends StatefulWidget {
  const MenuBrowsingScreen({super.key});

  @override
  State<MenuBrowsingScreen> createState() => _MenuBrowsingScreenState();
}

class _MenuBrowsingScreenState extends State<MenuBrowsingScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final firestoreService = FirestoreService();

    return Theme(
      data: AppTheme.getClientTheme(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Menu Packages'),
          actions: [
            IconButton(
              icon: const Icon(Icons.calendar_today),
              onPressed: () => Navigator.pushNamed(context, '/my_reservations'),
            )
          ],
        ),
        body: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              width: double.infinity,
              color: AppTheme.clientSecondary,
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Discover our exquisite menu packages',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text('Curated for students and guests',
                      style: TextStyle(color: Colors.white70)),
                ],
              ),
            ),

            // Search Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextField(
                controller: _searchController,
                onChanged: (value) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search packages...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                ),
              ),
            ),

            // Category Filters
            SizedBox(
              height: 50,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: ['All', 'Lunch', 'Dinner', 'Brunch', 'Platter']
                    .map((cat) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(cat),
                            selected: _selectedCategory == cat,
                            onSelected: (selected) {
                              setState(() {
                                _selectedCategory = cat;
                              });
                            },
                            backgroundColor: Colors.white,
                            selectedColor:
                                AppTheme.clientPrimary.withOpacity(0.2),
                            checkmarkColor: AppTheme.clientPrimary,
                            labelStyle: TextStyle(
                              color: _selectedCategory == cat
                                  ? AppTheme.clientPrimary
                                  : Colors.black87,
                              fontWeight: _selectedCategory == cat
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                              side: BorderSide(
                                color: _selectedCategory == cat
                                    ? AppTheme.clientPrimary
                                    : Colors.grey.shade300,
                              ),
                            ),
                          ),
                        ))
                    .toList(),
              ),
            ),

            const SizedBox(height: 8),

            Expanded(
              child: StreamBuilder<List<MenuPackage>>(
                stream: firestoreService.getPackages(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  var packages = snapshot.data ?? [];

                  // Apply Category Filter
                  if (_selectedCategory != 'All') {
                    packages = packages
                        .where((p) => p.category == _selectedCategory)
                        .toList();
                  }

                  // Apply Search Filter
                  if (_searchController.text.isNotEmpty) {
                    final query = _searchController.text.toLowerCase();
                    packages = packages.where((p) {
                      return p.name.toLowerCase().contains(query) ||
                          p.description.toLowerCase().contains(query) ||
                          p.category.toLowerCase().contains(query);
                    }).toList();
                  }

                  if (packages.isEmpty) {
                    return const Center(
                        child:
                            Text('No packages found matching your criteria.'));
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: packages.length,
                    itemBuilder: (context, index) {
                      final pkg = packages[index];
                      return _buildPackageCard(context, pkg);
                    },
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildPackageCard(BuildContext context, MenuPackage pkg) {
    return Card(
      margin: const EdgeInsets.only(bottom: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image / Header
          Container(
            height: 150,
            decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(16)),
                image: DecorationImage(
                  image: (pkg.imageUrl.startsWith('assets/') ||
                          pkg.imageUrl.isEmpty)
                      ? AssetImage(pkg.imageUrl.isNotEmpty
                              ? pkg.imageUrl
                              : 'assets/images/placeholder_food.png')
                          as ImageProvider
                      : CachedNetworkImageProvider(pkg.imageUrl)
                          as ImageProvider,
                  fit: BoxFit.cover,
                )),
            child: Stack(
              children: [
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      pkg.category,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ),
                )
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(pkg.name,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text('From',
                            style: TextStyle(fontSize: 12, color: Colors.grey)),
                        Text('RM ${pkg.price.toStringAsFixed(0)}',
                            style: const TextStyle(
                                fontSize: 18,
                                color: AppTheme.clientSecondary,
                                fontWeight: FontWeight.bold)),
                      ],
                    )
                  ],
                ),
                const SizedBox(height: 8),
                Text(pkg.description,
                    style: const TextStyle(color: Colors.grey)),
                const SizedBox(height: 16),

                // Includes
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: pkg.includes
                      .map((item) => Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.orange.shade50,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(item,
                                style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.brown.shade700)),
                          ))
                      .toList(),
                ),

                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      // Check Login Status
                      if (MockDataService().currentUser == null) {
                        showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                                  title: const Text('Login Required'),
                                  content: const Text(
                                      'You must be logged in to book a package.'),
                                  actions: [
                                    TextButton(
                                        onPressed: () => Navigator.pop(ctx),
                                        child: const Text('Cancel')),
                                    ElevatedButton(
                                        onPressed: () {
                                          Navigator.pop(ctx);
                                          Navigator.pushNamed(
                                              context, '/login');
                                        },
                                        child: const Text('Login Now')),
                                  ],
                                ));
                      } else {
                        Navigator.pushNamed(context, '/booking_form',
                            arguments: pkg);
                      }
                    },
                    child: const Text('Select Package'),
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
