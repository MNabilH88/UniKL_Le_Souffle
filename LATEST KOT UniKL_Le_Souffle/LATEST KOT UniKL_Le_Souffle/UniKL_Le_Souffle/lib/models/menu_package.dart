class MenuPackage {
  final String id;
  final String name;
  final String description;
  final double price; // Price per guest
  final String category; // e.g., 'Student', 'Study', 'Lunch'
  final String imageUrl;
  final List<String> includes;

  MenuPackage({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    required this.imageUrl,
    required this.includes,
  });
}
