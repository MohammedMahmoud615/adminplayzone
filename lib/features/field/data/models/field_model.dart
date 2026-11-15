import 'package:adminplayzone/features/field/domain/entities/field_entity.dart';

class FieldModel extends FieldEntity {
  const FieldModel({
    super.id,
    required super.name,
    required super.imageUrl,
    super.description,
    required super.pricePerHour,
    required super.openingTime,
    required super.closingTime,
    required super.workingDays,
    super.address,
    super.phone,
    super.isActive = true,
  });

  factory FieldModel.fromJson(Map<String, dynamic> json) {
    return FieldModel(
      id: json['id']?.toString(),
      name: json['name'] as String,
      imageUrl: json['image_url'] as String,
      description: json['description'] as String?,
      pricePerHour: (json['price_per_hour'] as num).toDouble(),
      openingTime: json['opening_time'] as String,
      closingTime: json['closing_time'] as String,
      workingDays: List<int>.from(json['working_days'] ?? []),
      address: json['address'] as String?,
      phone: json['phone'] as String?,
      isActive: json['is_active'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'image_url': imageUrl,
      'description': description,
      'price_per_hour': pricePerHour,
      'opening_time': openingTime,
      'closing_time': closingTime,
      'working_days': workingDays,
      'address': address,
      'phone': phone,
      'is_active': isActive,
    };
  }
}
