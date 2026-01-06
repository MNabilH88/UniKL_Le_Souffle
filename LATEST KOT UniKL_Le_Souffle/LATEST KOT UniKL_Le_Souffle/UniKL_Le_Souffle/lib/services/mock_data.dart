import '../models/user.dart';
import '../models/menu_package.dart';
import '../models/reservation.dart';

class MockDataService {
  static final MockDataService _instance = MockDataService._internal();
  factory MockDataService() => _instance;
  MockDataService._internal();

  // --- MOCK DATA STORAGE ---

  User? currentUser; // The currently logged-in user

  final List<User> users = [
    User(
      id: '1',
      name: 'Admin User',
      email: 'admin@unikl.edu.my',
      phone: '+60123456789',
      role: 'admin',
      password: 'admin', // In real app, never store plain password
      joinDate: DateTime(2024, 1, 1),
    ),
    User(
      id: '2',
      name: 'John Doe',
      email: 'john@student.unikl.edu.my',
      phone: '+60198765432',
      role: 'user',
      password: 'user',
      joinDate: DateTime(2025, 11, 1),
    ),
  ];

  final List<MenuPackage> packages = [
    MenuPackage(
      id: 'p1',
      name: 'Campus Deal',
      description:
          'Perfect for student gatherings & study sessions. Quick, affordable, and satisfying!',
      price: 25.00,
      category: 'Student',
      imageUrl: 'assets/images/campus_deal.png',
      includes: ['Main Course + 1 Drink', 'Free WiFi', 'Student ID Required'],
    ),
    MenuPackage(
      id: 'p2',
      name: 'Group Study Bundle',
      description:
          'Reserve our study corner with unlimited drinks and light bites. Perfect for project discussions!',
      price: 75.00,
      category: 'Study',
      imageUrl: 'assets/images/study_bundle.png',
      includes: [
        '3-hour seating',
        'Unlimited hot beverages',
        'Light snacks',
        'Power outlets'
      ],
    ),
    MenuPackage(
      id: 'p3',
      name: 'Budget Lunch Set',
      description:
          'Quick lunch between classes. Healthy, affordable, and ready in 15 minutes!',
      price: 18.00,
      category: 'Lunch',
      imageUrl: 'assets/images/lunch_set.png',
      includes: ['Soup of the Day', 'Main course', 'Drink'],
    ),
  ];

  final List<Reservation> reservations = [
    Reservation(
      id: 'r1',
      confirmationNumber: 'RB-2024-001',
      userId: '2', // John Doe
      packageId: 'p3', // Budget Lunch
      date: DateTime(2024, 12, 15, 13, 0),
      timeSlot: '01:00 PM',
      numberOfGuests: 2,
      totalPrice: 36.00,
      status: 'Cancelled',
      specialRequests: 'Window seat please',
      createdAt: DateTime(2024, 12, 10),
    ),
    Reservation(
      id: 'r2',
      confirmationNumber: 'RB-2025-001',
      userId: '2', // John Doe
      packageId: 'p1', // Campus Deal
      date: DateTime(2025, 12, 1, 11, 0),
      timeSlot: '11:00 AM',
      numberOfGuests: 2,
      totalPrice: 50.00,
      status: 'Confirmed',
      createdAt: DateTime(2025, 11, 30),
    ),
  ];

  // --- ACTIONS ---

  User? login(String email, String password) {
    try {
      final user = users.firstWhere(
        (u) => u.email == email && u.password == password,
      );
      currentUser = user;
      return user;
    } catch (e) {
      return null;
    }
  }

  void logout() {
    currentUser = null;
  }

  void registerUser(User user) {
    users.add(user);
    currentUser = user;
  }

  // Reservation Actions
  void addReservation(Reservation reservation) {
    reservations.add(reservation);
  }

  void updateReservation(Reservation updated) {
    final index = reservations.indexWhere((r) => r.id == updated.id);
    if (index != -1) {
      reservations[index] = updated;
    }
  }

  void cancelReservation(String id) {
    final index = reservations.indexWhere((r) => r.id == id);
    if (index != -1) {
      reservations[index] = reservations[index].copyWith(status: 'Cancelled');
    }
  }

  List<Reservation> getReservationsForUser(String userId) {
    return reservations.where((r) => r.userId == userId).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  // Menu Actions
  void addPackage(MenuPackage pack) {
    packages.add(pack);
  }

  void updatePackage(MenuPackage pack) {
    final index = packages.indexWhere((p) => p.id == pack.id);
    if (index != -1) {
      packages[index] = pack;
    }
  }

  void deletePackage(String id) {
    packages.removeWhere((p) => p.id == id);
  }
}
