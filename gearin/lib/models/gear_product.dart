class GearProduct {
  const GearProduct({
    this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.pricePerDay,
    required this.totalStock,
  });

  final int? id;
  final String name;
  final String category;
  final String description;
  final int pricePerDay;
  final int totalStock;

  factory GearProduct.fromMap(Map<String, Object?> map) {
    return GearProduct(
      id: map['id'] as int?,
      name: map['name'] as String,
      category: map['category'] as String,
      description: map['description'] as String,
      pricePerDay: map['price_per_day'] as int,
      totalStock: map['total_stock'] as int,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'name': name,
      'category': category,
      'description': description,
      'price_per_day': pricePerDay,
      'total_stock': totalStock,
    };
  }

  GearProduct copyWith({
    int? id,
    String? name,
    String? category,
    String? description,
    int? pricePerDay,
    int? totalStock,
  }) {
    return GearProduct(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      description: description ?? this.description,
      pricePerDay: pricePerDay ?? this.pricePerDay,
      totalStock: totalStock ?? this.totalStock,
    );
  }
}
