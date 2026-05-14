import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/user_profile_model.dart';

class UserProfileNotifier extends StateNotifier<UserProfile> {
  UserProfileNotifier() : super(const UserProfile());

  void updateName(String name) {
    state = state.copyWith(name: name);
  }

  void updateAge(int? age) {
    state = state.copyWith(age: age);
  }

  void updateGender(String? gender) {
    state = state.copyWith(gender: gender);
  }

  void updateActivityLevel(String? level) {
    state = state.copyWith(activityLevel: level);
  }

  void updateUnitPreference(String unit) {
    state = state.copyWith(unitPreference: unit);
  }

  void setProfile(UserProfile profile) {
    state = profile;
  }
}

final userProfileProvider =
    StateNotifierProvider<UserProfileNotifier, UserProfile>(
  (ref) => UserProfileNotifier(),
);
