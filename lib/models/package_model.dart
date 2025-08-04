class PackageModel {
  final String id;
  final String name;
  final int duration; // in hours or days
  final double price;
  final List<String> benefits;
  final double? discount;
  final bool isActive;

  PackageModel({
    required this.id,
    required this.name,
    required this.duration,
    required this.price,
    required this.benefits,
    this.discount,
    required this.isActive,
  });

  factory PackageModel.fromMap(String id, Map<String, dynamic> data) {
    return PackageModel(
      id: id,
      name: data['name'] ?? '',
      duration: data['duration'] ?? 0,
      price: (data['price'] ?? 0).toDouble(),
      benefits: List<String>.from(data['benefits'] ?? []),
      discount: data['discount'] != null
          ? (data['discount'] as num).toDouble()
          : null,
      isActive: data['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'duration': duration,
      'price': price,
      'benefits': benefits,
      'discount': discount,
      'isActive': isActive,
    };
  }
}
