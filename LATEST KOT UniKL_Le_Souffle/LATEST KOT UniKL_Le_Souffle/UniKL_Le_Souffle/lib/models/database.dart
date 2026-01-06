import 'package:flutter/material.dart';
import 'package:unikl_le_souffle/models/user.dart';
import 'package:unikl_le_souffle/models/menu_package.dart';
import 'package:unikl_le_souffle/models/reservation.dart';

class Database with ChangeNotifier {
  // Sample initial data
  List<User> users = [
    User(
      id: 1,
      name: 'Admin User',
      email: 'admin@unikl.edu.my',
      phone: '+60123456789',
      password: 'admin123',
      role: 'admin',
      joinedDate: DateTime(2024, 1, 1),
    ),
    User(
      id: 2,
      name: 'John Doe',
      email: 'john@student.unikl.edu.my',
      phone: '+60198765432',
      password: 'john123',
      role: 'user',
      joinedDate: DateTime(2024, 11, 1),
    ),
  ];

  List<MenuPackage> menuPackages = [
    MenuPackage(
      id: 1,
      name: 'Campus Deal',
      description: 'Perfect for student gatherings & study sessions. Quick, affordable, and satisfying!',
      basePrice: 25.0,
      category: 'Student',
      imageUrl: 'https://example.com/campus-deal.jpg',
      includes: ['Main Course + 1 Drink', 'Free WiFi', 'Student ID Required'],
    ),
    MenuPackage(
      id: 2,
      name: 'Group Study Bundle',
      description: 'Reserve our study corner with unlimited drinks and light bites. Perfect for project discussions!',
      basePrice: 75.0,
      category: 'Student',
      imageUrl: 'https://example.com/study-bundle.jpg',
      includes: ['3-hour seating', 'Unlimited hot beverages', 'Light snacks', 'Power outlets'],
    ),
    MenuPackage(
      id: 3,
      name: 'Budget Lunch Set',
      description: 'Quick lunch between classes. Healthy, affordable, and ready in 15 minutes!',
      basePrice: 18.0,
      category: 'Lunch',
      imageUrl: 'https://example.com/lunch-set.jpg',
      includes: ['Soup of the Day', 'Main course', 'Drink'],
    ),
  ];

  List<Reservation> reservations = [
    Reservation(
      id: 'RB-2025-001',
      userId: '2',
      userName: 'John Doe',
      userEmail: 'john@student.unikl.edu.my',
      userPhone: '+60198765432',
      packageId: '1',
      packageName: 'Campus Deal',
      packageDescription: 'Perfect for student gatherings & study sessions. Quick, affordable, and satisfying!',
      totalPrice: 50.0,
      date: DateTime(2025, 12, 1),
      time: '11:00 AM',
      guests: 2,
      status: 'confirmed',
      bookedDate: DateTime(2025, 11, 30),
    ),
  ];

  User? currentUser;

  // User operations
  User? authenticate(String email, String password) {
    final user = users.firstWhere(
      (user) => user.email == email && user.password == password,
      orElse: () => User(
        id: 0,
        name: '',
        email: '',
        phone: '',
        password: '',
        role: '',
        joinedDate: DateTime.now(),
      ),
    );
    
    if (user.id != 0) {
      currentUser = user;
      notifyListeners();
      return user;
    }
    return null;
  }

  void register(User newUser) {
    users.add(newUser);
    currentUser = newUser;
    notifyListeners();
  }

  void logout() {
    currentUser = null;
    notifyListeners();
  }

  // Menu package operations
  void addMenuPackage(MenuPackage package) {
    menuPackages.add(package);
    notifyListeners();
  }

  void updateMenuPackage(int id, MenuPackage updatedPackage) {
    final index = menuPackages.indexWhere((p) => p.id == id);
    if (index != -1) {
      menuPackages[index] = updatedPackage;
      notifyListeners();
    }
  }

  void deleteMenuPackage(int id) {
    menuPackages.removeWhere((p) => p.id == id);
    notifyListeners();
  }

  // Reservation operations
  void addReservation(Reservation reservation) {
    reservations.add(reservation);
    notifyListeners();
  }

  void updateReservation(String id, Reservation updatedReservation) {
    final index = reservations.indexWhere((r) => r.id == id);
    if (index != -1) {
      reservations[index] = updatedReservation;
      notifyListeners();
    }
  }

  void cancelReservation(String id) {
    final index = reservations.indexWhere((r) => r.id == id);
    if (index != -1) {
      reservations[index] = Reservation(
        id: reservations[index].id,
        userId: reservations[index].userId,
        userName: reservations[index].userName,
        userEmail: reservations[index].userEmail,
        userPhone: reservations[index].userPhone,
        packageId: reservations[index].packageId,
        packageName: reservations[index].packageName,
        packageDescription: reservations[index].packageDescription,
        totalPrice: reservations[index].totalPrice,
        date: reservations[index].date,
        time: reservations[index].time,
        guests: reservations[index].guests,
        status: 'cancelled',
        bookedDate: reservations[index].bookedDate,
        specialRequests: reservations[index].specialRequests,
      );
      notifyListeners();
    }
  }

  List<Reservation> getUserReservations(String userId) {
    return reservations.where((r) => r.userId == userId).toList();
  }

  // Statistics
  double get totalRevenue {
    return reservations
        .where((r) => r.status == 'confirmed')
        .fold(0.0, (sum, r) => sum + r.totalPrice);
  }

  int get activeBookings {
    return reservations.where((r) => r.status == 'confirmed').length;
  }

  int get registeredUsersCount => users.length;
  int get menuPackagesCount => menuPackages.length;
}
