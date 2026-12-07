class ServiceModel {
  final String id;
  final String name;
  final String? description;
  final double pricePerHour;
  final bool active;

  const ServiceModel({
    required this.id,
    required this.name,
    this.description,
    required this.pricePerHour,
    this.active = true,
  });

  factory ServiceModel.fromMap(Map<String, dynamic> map) {
    return ServiceModel(
      id: map['id'] as String,
      name: map['name'] as String,
      description: map['description'] as String?,
      pricePerHour: (map['price_per_hour'] as num).toDouble(),
      active: map['active'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price_per_hour': pricePerHour,
      'active': active,
    };
  }
}
