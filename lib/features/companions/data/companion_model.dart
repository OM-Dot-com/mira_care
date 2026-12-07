class CompanionModel {
  final String userId;
  final String fullName;
  final String? avatarUrl;
  final String? bio;
  final List<String> skills;
  final String? city;
  final List<String> languages;
  final List<String> serviceCategories;
  final int experienceYears;
  final int completedVisitsCount;
  final String verificationStatus;
  final double ratingAvg;
  final int ratingCount;
  final bool available;

  const CompanionModel({
    required this.userId,
    required this.fullName,
    this.avatarUrl,
    this.bio,
    this.skills = const [],
    this.city,
    this.languages = const [],
    this.serviceCategories = const [],
    this.experienceYears = 0,
    this.completedVisitsCount = 0,
    required this.verificationStatus,
    required this.ratingAvg,
    required this.ratingCount,
    required this.available,
  });

  factory CompanionModel.fromMap(Map<String, dynamic> map) {
    final profile = map['profile'] as Map<String, dynamic>? ?? {};

    return CompanionModel(
      userId: map['user_id'] as String? ?? map['id'] as String,
      fullName:
          profile['full_name'] as String? ??
          map['full_name'] as String? ??
          'Verified Companion',
      avatarUrl:
          map['photo_url'] as String? ?? profile['avatar_url'] as String?,
      bio: map['bio'] as String?,
      skills: (map['skills'] as List?)?.map((e) => e.toString()).toList() ?? [],
      city: map['city'] as String?,
      languages:
          (map['languages'] as List?)?.map((e) => e.toString()).toList() ?? [],
      serviceCategories:
          (map['service_categories'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      experienceYears: map['experience_years'] as int? ?? 0,
      completedVisitsCount: map['completed_visits_count'] as int? ?? 0,
      verificationStatus: map['verification_status'] as String? ?? 'pending',
      ratingAvg: map['rating_avg'] != null
          ? (map['rating_avg'] as num).toDouble()
          : 0.0,
      ratingCount: map['rating_count'] as int? ?? 0,
      available: map['available'] as bool? ?? true,
    );
  }
}

class AvailabilitySlotModel {
  final String id;
  final String companionId;
  final int dayOfWeek; // 0=Sun .. 6=Sat
  final String startTime; // HH:mm:ss
  final String endTime;
  final bool isAvailable;

  const AvailabilitySlotModel({
    required this.id,
    required this.companionId,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    this.isAvailable = true,
  });

  factory AvailabilitySlotModel.fromMap(Map<String, dynamic> map) {
    return AvailabilitySlotModel(
      id: map['id'] as String,
      companionId: map['companion_id'] as String,
      dayOfWeek: map['day_of_week'] as int,
      startTime: map['start_time'] as String,
      endTime: map['end_time'] as String,
      isAvailable: map['is_available'] as bool? ?? true,
    );
  }

  String get dayLabel {
    const days = [
      'Sunday',
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
    ];
    if (dayOfWeek >= 0 && dayOfWeek < days.length) return days[dayOfWeek];
    return 'Day $dayOfWeek';
  }

  String get shortRange {
    final s = startTime.length >= 5 ? startTime.substring(0, 5) : startTime;
    final e = endTime.length >= 5 ? endTime.substring(0, 5) : endTime;
    return '$s – $e';
  }
}

class ReviewModel {
  final String id;
  final String bookingId;
  final String familyId;
  final String companionId;
  final int rating;
  final String? comment;
  final bool isHidden;
  final DateTime createdAt;
  final String? reviewerName;

  const ReviewModel({
    required this.id,
    required this.bookingId,
    required this.familyId,
    required this.companionId,
    required this.rating,
    this.comment,
    this.isHidden = false,
    required this.createdAt,
    this.reviewerName,
  });

  factory ReviewModel.fromMap(Map<String, dynamic> map) {
    final familyProfile = map['family_profile'] as Map<String, dynamic>? ?? {};

    return ReviewModel(
      id: map['id'] as String,
      bookingId: map['booking_id'] as String,
      familyId: map['family_id'] as String,
      companionId: map['companion_id'] as String,
      rating: map['rating'] as int,
      comment: map['comment'] as String?,
      isHidden: map['is_hidden'] as bool? ?? false,
      createdAt: DateTime.parse(map['created_at'] as String).toLocal(),
      reviewerName: familyProfile['full_name'] as String? ?? 'Family Member',
    );
  }
}
