class UserProfile {
  const UserProfile({
    this.name = '',
    this.age,
    this.gender,
    this.unitPreference = 'metric',
    this.activityLevel,
    this.createdAt,
  });

  final String name;
  final int? age;
  final String? gender;
  final String unitPreference;
  final String? activityLevel;
  final DateTime? createdAt;

  bool get isComplete => age != null && gender != null && activityLevel != null;

  double get activityMultiplier {
    switch (activityLevel?.toLowerCase()) {
      case 'light':
      case 'lightly active':
        return 1.375;
      case 'moderate':
      case 'moderately active':
        return 1.55;
      case 'active':
      case 'very active':
        return 1.725;
      case 'sedentary':
      default:
        return 1.2;
    }
  }

  UserProfile copyWith({
    String? name,
    int? age,
    String? gender,
    String? unitPreference,
    String? activityLevel,
    DateTime? createdAt,
  }) {
    return UserProfile(
      name: name ?? this.name,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      unitPreference: unitPreference ?? this.unitPreference,
      activityLevel: activityLevel ?? this.activityLevel,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toMap({int? id}) {
    return {
      'id': id,
      'name': name,
      'age': age,
      'gender': gender,
      'unit_preference': unitPreference,
      'activity_level': activityLevel,
      'created_at': (createdAt ?? DateTime.now()).toIso8601String(),
    };
  }

  factory UserProfile.fromMap(Map<String, Object?> map) {
    return UserProfile(
      name: (map['name'] as String?) ?? '',
      age: map['age'] as int?,
      gender: map['gender'] as String?,
      unitPreference: (map['unit_preference'] as String?) ?? 'metric',
      activityLevel: map['activity_level'] as String?,
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : null,
    );
  }
}
