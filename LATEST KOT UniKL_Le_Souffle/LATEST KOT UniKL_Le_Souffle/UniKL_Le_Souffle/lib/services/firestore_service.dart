import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/menu_package.dart';
import '../models/reservation.dart';
import '../models/user.dart';
import '../utils/security_utils.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // --- Meal Packages ---

  Stream<List<MenuPackage>> getPackages() {
    return _db.collection('packages').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return MenuPackage(
          id: doc.id,
          name: data['name'] ?? '',
          description: data['description'] ?? '',
          price: (data['price'] as num?)?.toDouble() ?? 0.0,
          category: data['category'] ?? '',
          imageUrl: data['imageUrl'] ?? '',
          includes: List<String>.from(data['includes'] ?? []),
        );
      }).toList();
    });
  }

  Future<void> addPackage(MenuPackage pkg) async {
    await _db.collection('packages').doc(pkg.id.isEmpty ? null : pkg.id).set({
      'name': pkg.name,
      'description': pkg.description,
      'price': pkg.price,
      'category': pkg.category,
      'imageUrl': pkg.imageUrl,
      'includes': pkg.includes,
    });
  }

  Future<void> updatePackage(MenuPackage pkg) async {
    await _db.collection('packages').doc(pkg.id).update({
      'name': pkg.name,
      'description': pkg.description,
      'price': pkg.price,
      'category': pkg.category,
      'imageUrl': pkg.imageUrl,
      'includes': pkg.includes,
    });
  }

  Future<void> deletePackage(String id) async {
    await _db.collection('packages').doc(id).delete();
  }

  // --- Seeding ---
  Future<void> seedDefaultPackages() async {
    final snapshot = await _db.collection('packages').limit(1).get();
    if (snapshot.docs.isEmpty) {
      final List<Map<String, dynamic>> defaults = [
        {
          'name': 'Campus Deal',
          'description':
              'Perfect for student gatherings & study sessions. Quick, affordable, and satisfying!',
          'price': 25.00,
          'category': 'Student',
          'imageUrl': 'assets/images/campus_deal.png',
          'includes': [
            'Main Course + 1 Drink',
            'Free WiFi',
            'Student ID Required'
          ]
        },
        {
          'name': 'Group Study Bundle',
          'description':
              'Reserve our study corner with unlimited drinks and light bites. Perfect for project discussions!',
          'price': 75.00,
          'category': 'Study',
          'imageUrl': 'assets/images/study_bundle.png',
          'includes': [
            '3-hour seating',
            'Unlimited hot beverages',
            'Light snacks',
            'Power outlets'
          ]
        },
        {
          'name': 'Budget Lunch Set',
          'description':
              'Quick lunch between classes. Healthy, affordable, and ready in 15 minutes!',
          'price': 18.00,
          'category': 'Lunch',
          'imageUrl': 'assets/images/lunch_set.png',
          'includes': ['Soup of the Day', 'Main course', 'Drink']
        },
      ];

      for (final p in defaults) {
        await _db.collection('packages').add(p);
      }
    }
  }

  Future<void> seedDefaultAdmin() async {
    final snapshot = await _db
        .collection('users')
        .where('email', isEqualTo: 'admin@unikl.edu.my')
        .limit(1)
        .get();

    final admin = User(
      id: 'admin_001',
      name: 'System Admin',
      email: 'admin@unikl.edu.my',
      phone: '+60 12-345 6789',
      password: 'admin', // Will be hashed in addUser/updateUser
      role: 'admin',
      joinDate: DateTime.now(),
    );

    if (snapshot.docs.isEmpty) {
      await addUser(admin);
    } else {
      // Force update to ensure password is hashed
      await updateUser(admin, newPassword: 'admin');
    }
  }

  // --- Reservations ---

  Stream<List<Reservation>> getReservations() {
    return _db.collection('reservations').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return Reservation(
          id: doc.id,
          confirmationNumber: data['confirmationNumber'] ?? '',
          userId: data['userId'] ?? '',
          packageId: data['packageId'] ?? '',
          date: (data['date'] as Timestamp).toDate(),
          timeSlot: data['timeSlot'] ?? '',
          numberOfGuests: (data['numberOfGuests'] as num?)?.toInt() ?? 0,
          totalPrice: (data['totalPrice'] as num?)?.toDouble() ?? 0.0,
          status: data['status'] ?? 'Pending',
          specialRequests: data['specialRequests'] ?? '',
          createdAt:
              (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
          bookerName: data['bookerName'] ?? '',
          bookerEmail: data['bookerEmail'] ?? '',
          bookerPhone: data['bookerPhone'] ?? '',
        );
      }).toList();
    });
  }

  Future<void> addReservation(Reservation r) async {
    await _db.collection('reservations').doc(r.id).set({
      'confirmationNumber': r.confirmationNumber,
      'userId': r.userId,
      'packageId': r.packageId,
      'date': Timestamp.fromDate(r.date),
      'timeSlot': r.timeSlot,
      'numberOfGuests': r.numberOfGuests,
      'totalPrice': r.totalPrice,
      'status': r.status,
      'specialRequests': r.specialRequests,
      'createdAt': Timestamp.fromDate(r.createdAt),
      'bookerName': r.bookerName,
      'bookerEmail': r.bookerEmail,
      'bookerPhone': r.bookerPhone,
    });
  }

  Future<void> updateReservationStatus(String id, String status) async {
    await _db.collection('reservations').doc(id).update({'status': status});
  }

  Future<List<Reservation>> getReservationsForDate(DateTime date) async {
    // Create range for the entire day
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final snapshot = await _db
        .collection('reservations')
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
        .where('date', isLessThan: Timestamp.fromDate(endOfDay))
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return Reservation(
        id: doc.id,
        confirmationNumber: data['confirmationNumber'] ?? '',
        userId: data['userId'] ?? '',
        packageId: data['packageId'] ?? '',
        date: (data['date'] as Timestamp).toDate(),
        timeSlot: data['timeSlot'] ?? '',
        numberOfGuests: (data['numberOfGuests'] as num?)?.toInt() ?? 0,
        totalPrice: (data['totalPrice'] as num?)?.toDouble() ?? 0.0,
        status: data['status'] ?? 'Pending',
        specialRequests: data['specialRequests'] ?? '',
        createdAt:
            (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        bookerName: data['bookerName'] ?? '',
        bookerEmail: data['bookerEmail'] ?? '',
        bookerPhone: data['bookerPhone'] ?? '',
      );
    }).toList();
  }

  // --- Users ---

  Stream<List<User>> getUsers() {
    return _db.collection('users').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return User(
          id: doc.id,
          name: data['name'] ?? '',
          email: data['email'] ?? '',
          phone: data['phone'] ?? '',
          password: data['password'] ??
              '', // Note: In production, never store plaintext passwords
          role: data['role'] ?? 'user',
          joinDate:
              (data['joinDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
        );
      }).toList();
    });
  }

  Future<void> addUser(User user) async {
    await _db.collection('users').doc(user.id).set({
      'name': user.name,
      'email': user.email,
      'phone': user.phone,
      'password': SecurityUtils.hashPassword(user.password),
      'role': user.role,
      'joinDate': Timestamp.fromDate(user.joinDate),
    });
  }

  Future<void> updateUser(User user, {String? newPassword}) async {
    final Map<String, dynamic> data = {
      'name': user.name,
      'email': user.email,
      'phone': user.phone,
      'role': user.role,
    };
    if (newPassword != null && newPassword.isNotEmpty) {
      data['password'] = SecurityUtils.hashPassword(newPassword);
    }
    await _db.collection('users').doc(user.id).update(data);
  }

  Future<User?> login(String email, String password) async {
    final snapshot = await _db
        .collection('users')
        .where('email', isEqualTo: email)

        .get();

    if (snapshot.docs.isEmpty) return null;

    final doc = snapshot.docs.first;
    final data = doc.data();
    final hashedPassword = SecurityUtils.hashPassword(password);
    if (data['password'] == hashedPassword) {
      return User(
        id: doc.id,
        name: data['name'] ?? '',
        email: data['email'] ?? '',
        phone: data['phone'] ?? '',
        password: data['password'] ?? '',
        role: data['role'] ?? 'user',
        joinDate: (data['joinDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      );
    }
    return null;
  }

  Future<void> deleteUser(String id) async {
    await _db.collection('users').doc(id).delete();
  }
}
