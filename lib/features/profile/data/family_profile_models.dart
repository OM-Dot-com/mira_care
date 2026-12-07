class SeniorProfileModel {
  final String id;
  final String familyId;
  final String fullName;
  final int age;
  final String? phone;
  final String? address;
  final String? specialPreferences;
  final String? emergencyContactName;
  final String? emergencyContactPhone;

  const SeniorProfileModel({
    required this.id,
    required this.familyId,
    required this.fullName,
    required this.age,
    this.phone,
    this.address,
    this.specialPreferences,
    this.emergencyContactName,
    this.emergencyContactPhone,
  });

  factory SeniorProfileModel.fromMap(Map<String, dynamic> map) {
    return SeniorProfileModel(
      id: map['id'] as String,
      familyId: map['family_id'] as String,
      fullName: map['full_name'] as String,
      age: map['age'] as int,
      phone: map['phone'] as String?,
      address: map['address'] as String?,
      specialPreferences: map['special_preferences'] as String?,
      emergencyContactName: map['emergency_contact_name'] as String?,
      emergencyContactPhone: map['emergency_contact_phone'] as String?,
    );
  }
}

class AddressModel {
  final String id;
  final String userId;
  final String label;
  final String addressLine;
  final String? city;
  final String? pincode;
  final bool isDefault;

  const AddressModel({
    required this.id,
    required this.userId,
    required this.label,
    required this.addressLine,
    this.city,
    this.pincode,
    this.isDefault = false,
  });

  factory AddressModel.fromMap(Map<String, dynamic> map) {
    return AddressModel(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      label: map['label'] as String,
      addressLine: map['address_line'] as String,
      city: map['city'] as String?,
      pincode: map['pincode'] as String?,
      isDefault: map['is_default'] as bool? ?? false,
    );
  }

  String get fullAddress {
    final parts = [
      addressLine,
      if (city != null && city!.trim().isNotEmpty) city!.trim(),
      if (pincode != null && pincode!.trim().isNotEmpty) pincode!.trim(),
    ];
    return parts.join(', ');
  }
}

class ComplaintModel {
  final String id;
  final String userId;
  final String? bookingId;
  final String subject;
  final String description;
  final String status;
  final String? adminNotes;
  final DateTime createdAt;

  const ComplaintModel({
    required this.id,
    required this.userId,
    this.bookingId,
    required this.subject,
    required this.description,
    required this.status,
    this.adminNotes,
    required this.createdAt,
  });

  factory ComplaintModel.fromMap(Map<String, dynamic> map) {
    return ComplaintModel(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      bookingId: map['booking_id'] as String?,
      subject: map['subject'] as String,
      description: map['description'] as String,
      status: map['status'] as String? ?? 'open',
      adminNotes: map['admin_notes'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String).toLocal(),
    );
  }
}
