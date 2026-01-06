import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class GuestHome extends StatelessWidget {
  const GuestHome({super.key});

  Future<String> _fetchDailyQuote() async {
    try {
      final response = await http
          .get(Uri.parse('https://api.quotable.io/random?tags=food,happiness'))
          .timeout(const Duration(seconds: 3));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['content'] ??
            'Good food is the foundation of genuine happiness.';
      }
    } catch (_) {}
    return 'Good food is the foundation of genuine happiness.';
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.getClientTheme(),
      child: Scaffold(
        body: SingleChildScrollView(
          child: Column(
            children: [
              // 1. Hero Section
              Stack(
                children: [
                  Container(
                    height:
                        MediaQuery.of(context).size.height * 0.7, // 70% height
                    decoration: const BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage('assets/images/bg_home.png'),
                        fit: BoxFit.cover,
                        colorFilter:
                            ColorFilter.mode(Colors.black54, BlendMode.darken),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 40),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.restaurant,
                              size: 60, color: Colors.white),
                          const SizedBox(height: 16),
                          const Text(
                            'UniKL Le Soufflé',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Student Dining Excellence',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          // Dynamic Quote Section (using http package)
                          FutureBuilder<String>(
                            future: _fetchDailyQuote(),
                            builder: (context, snapshot) {
                              return Text(
                                snapshot.data ??
                                    'Affordable gourmet dining experience crafted\nfor students. Reserve your table today!',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                  height: 1.5,
                                  fontStyle: FontStyle.italic,
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 40),

                          // Hero Buttons
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 16.0),
                            child: Column(
                              children: [
                                SizedBox(
                                  width: double.infinity,
                                  height: 45,
                                  child: ElevatedButton(
                                    onPressed: () =>
                                        Navigator.pushNamed(context, '/login'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      foregroundColor: Colors.black,
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(30)),
                                    ),
                                    child: const Text('Sign In',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold)),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                SizedBox(
                                  width: double.infinity,
                                  height: 45,
                                  child: ElevatedButton(
                                    onPressed: () => Navigator.pushNamed(
                                        context, '/register'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      foregroundColor: Colors.black,
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(30)),
                                    ),
                                    child: const Text('Register',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              // 2. Why Choose Us Section
              Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
                color: Colors.white,
                child: Column(
                  children: [
                    const Text('Why Choose Us?',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87)),
                    const SizedBox(height: 30),
                    _buildFeatureCard(
                      icon: Icons.calendar_today,
                      title: 'Easy Booking',
                      desc:
                          'Reserve your table in seconds with\nour simple booking system',
                    ),
                    const SizedBox(height: 20),
                    _buildFeatureCard(
                      icon: Icons.people_outline,
                      title: 'Student Friendly',
                      desc: 'Affordable prices designed for student\nbudgets',
                      iconColor: Colors.blue,
                      iconBg: Colors.blue.shade50,
                    ),
                    const SizedBox(height: 20),
                    _buildFeatureCard(
                      icon: Icons.shield_outlined,
                      title: 'Quality Assured',
                      desc:
                          'Fresh ingredients and professional\nservice guaranteed',
                      iconColor: Colors.green,
                      iconBg: Colors.green.shade50,
                    ),
                  ],
                ),
              ),

              // 3. Browse Our Menu Section
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(vertical: 60, horizontal: 24),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFFE65100),
                      Color(0xFFEF6C00)
                    ], // Orange gradient
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Column(
                  children: [
                    const Text(
                      'Browse Our Menu',
                      style: TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                          fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Discover our specially curated packages for\nstudents. From quick lunches to group\nstudy sessions!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 30),
                    ElevatedButton(
                      onPressed: () =>
                          Navigator.pushNamed(context, '/menu_browsing'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black87,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30)),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('View Menu Packages'),
                          SizedBox(width: 8),
                          Icon(Icons.arrow_forward, size: 16),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // 4. Footer
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(vertical: 24, horizontal: 24),
                color: const Color(0xFF1E1E1E), // Dark footer
                child: const Column(
                  children: [
                    Text(
                      '© 2024 UniKL Le Soufflé. All rights reserved.',
                      style: TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Located at UniKL Campus • Open Daily 11AM - 9PM',
                      style: TextStyle(color: Colors.white30, fontSize: 10),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureCard({
    required IconData icon,
    required String title,
    required String desc,
    Color iconColor = Colors.orange,
    Color iconBg = const Color(0xFFFFF3E0), // Orange 50 equivalent
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 30),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            desc,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.grey,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
