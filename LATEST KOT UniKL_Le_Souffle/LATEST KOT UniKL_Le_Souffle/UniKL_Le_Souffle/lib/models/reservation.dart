class Reservation {
  final String id;
  final String confirmationNumber;
  final String userId;
  final String packageId; // Link to MenuPackage
  final DateTime date;
  final String timeSlot;
  final int numberOfGuests;
  final double totalPrice;
  final String status; // 'Confirmed', 'Pending', 'Cancelled'
  final String specialRequests;
  final DateTime createdAt;
  final String bookerName;
  final String bookerEmail;
  final String bookerPhone;

  Reservation({
    required this.id,
    required this.confirmationNumber,
    required this.userId,
    required this.packageId,
    required this.date,
    required this.timeSlot,
    required this.numberOfGuests,
    required this.totalPrice,
    required this.status,
    this.specialRequests = '',
    required this.createdAt,
    this.bookerName = '',
    this.bookerEmail = '',
    this.bookerPhone = '',
  });

  Reservation copyWith({
    String? id,
    String? confirmationNumber,
    String? userId,
    String? packageId,
    DateTime? date,
    String? timeSlot,
    int? numberOfGuests,
    double? totalPrice,
    String? status,
    String? specialRequests,
    DateTime? createdAt,
    String? bookerName,
    String? bookerEmail,
    String? bookerPhone,
  }) {
    return Reservation(
      id: id ?? this.id,
      confirmationNumber: confirmationNumber ?? this.confirmationNumber,
      userId: userId ?? this.userId,
      packageId: packageId ?? this.packageId,
      date: date ?? this.date,
      timeSlot: timeSlot ?? this.timeSlot,
      numberOfGuests: numberOfGuests ?? this.numberOfGuests,
      totalPrice: totalPrice ?? this.totalPrice,
      status: status ?? this.status,
      specialRequests: specialRequests ?? this.specialRequests,
      createdAt: createdAt ?? this.createdAt,
      bookerName: bookerName ?? this.bookerName,
      bookerEmail: bookerEmail ?? this.bookerEmail,
      bookerPhone: bookerPhone ?? this.bookerPhone,
    );
  }
}
