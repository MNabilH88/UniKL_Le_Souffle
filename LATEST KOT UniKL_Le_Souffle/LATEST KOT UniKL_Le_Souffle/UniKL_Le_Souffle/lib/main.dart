import 'package:flutter/material.dart';
import 'utils/app_theme.dart';

// Screens
import 'screens/guest_home.dart';
import 'screens/login.dart';
import 'screens/register.dart';
import 'screens/user_dashboard.dart';
import 'screens/menu_browsing.dart';
import 'screens/booking_form.dart';
import 'screens/booking_summary.dart';
import 'screens/my_reservations.dart';
import 'screens/reservation_update.dart';

// Admin Screens
import 'screens/admin_dashboard.dart';
import 'screens/admin_menu_management.dart';
import 'screens/admin_add_edit_menu.dart';
import 'screens/admin_user_management.dart';
import 'screens/admin_reservations_management.dart';
import 'services/firestore_service.dart';

import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await FirestoreService().seedDefaultPackages();
    await FirestoreService().seedDefaultAdmin();
  } catch (e) {
    print('Initialization failed: $e');
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UniKL Le Soufflé',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.getClientTheme(), // Default to Client Theme
      initialRoute: '/guest_home',
      routes: {
        // Auth / Public
        '/guest_home': (context) => const GuestHome(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),

        // Client
        '/user_dashboard': (context) => const UserDashboard(),
        '/menu_browsing': (context) => const MenuBrowsingScreen(),
        '/booking_form': (context) => const BookingFormScreen(),
        '/booking_summary': (context) => const BookingSummaryScreen(),
        '/my_reservations': (context) => const MyReservationsScreen(),
        '/reservation_update': (context) => const ReservationUpdateScreen(),

        // Admin
        '/admin_dashboard': (context) => const AdminDashboard(),
        '/admin_menu_management': (context) =>
            const AdminMenuManagementScreen(),
        '/admin_add_edit_menu': (context) => const AdminAddEditMenuScreen(),
        '/admin_user_management': (context) =>
            const AdminUserManagementScreen(),
        '/admin_reservations_management': (context) =>
            const AdminReservationsManagementScreen(),
      },
    );
  }
}
