class BookingModel {
  final String id;
  final String? bookingCode;
  final String familyId;
  final String? companionId;
  final String? serviceId;
  final String service;
  final DateTime startTime;
  final DateTime endTime;
  final String? address;
  final String? notes;
  final String? seniorName;
  final int? seniorAge;
  final String? seniorPhone;
  final String? specialPreferences;
  final String? emergencyContact;
  final double? totalAmount;
  final String status;
  final String? visitStage;
  final String paymentStatus;
  final DateTime createdAt;
  final DateTime? rescheduledAt;
  final Map<String, dynamic>? companionProfile;
  final Map<String, dynamic>? familyProfile;

  const BookingModel({
    required this.id,
    this.bookingCode,
    required this.familyId,
    this.companionId,
    this.serviceId,
    required this.service,
    required this.startTime,
    required this.endTime,
    this.address,
    this.notes,
    this.seniorName,
    this.seniorAge,
    this.seniorPhone,
    this.specialPreferences,
    this.emergencyContact,
    this.totalAmount,
    required this.status,
    this.visitStage,
    required this.paymentStatus,
    required this.createdAt,
    this.rescheduledAt,
    this.companionProfile,
    this.familyProfile,
  });

  String get displayCode =>
      bookingCode ??
      'MC-${id.replaceAll('-', '').substring(0, 8).toUpperCase()}';

  factory BookingModel.fromMap(Map<String, dynamic> map) {
    return BookingModel(
      id: map['id'] as String,
      bookingCode: map['booking_code'] as String?,
      familyId: map['family_id'] as String,
      companionId: map['companion_id'] as String?,
      serviceId: map['service_id'] as String?,
      service: map['service'] as String? ?? 'Companionship Service',
      startTime: DateTime.parse(map['start_time'] as String).toLocal(),
      endTime: DateTime.parse(map['end_time'] as String).toLocal(),
      address: map['address'] as String?,
      notes: map['notes'] as String?,
      seniorName: map['senior_name'] as String?,
      seniorAge: map['senior_age'] as int?,
      seniorPhone: map['senior_phone'] as String?,
      specialPreferences: map['special_preferences'] as String?,
      emergencyContact: map['emergency_contact'] as String?,
      totalAmount: map['total_amount'] != null
          ? (map['total_amount'] as num).toDouble()
          : null,
      status: map['status'] as String? ?? 'requested',
      visitStage: map['visit_stage'] as String?,
      paymentStatus: map['payment_status'] as String? ?? 'unpaid',
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String).toLocal()
          : DateTime.now(),
      rescheduledAt: map['rescheduled_at'] != null
          ? DateTime.parse(map['rescheduled_at'] as String).toLocal()
          : null,
      companionProfile: map['companion_profile'] != null
          ? Map<String, dynamic>.from(map['companion_profile'] as Map)
          : null,
      familyProfile: map['family_profile'] != null
          ? Map<String, dynamic>.from(map['family_profile'] as Map)
          : null,
    );
  }

  double get durationInHours {
    final diff = endTime.difference(startTime);
    return diff.inMinutes / 60.0;
  }
}
