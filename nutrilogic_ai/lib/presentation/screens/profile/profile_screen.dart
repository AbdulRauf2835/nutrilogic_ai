import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/user_profile_model.dart';
import '../../../providers/bmi_provider.dart';
import '../../../providers/database_provider.dart';
import '../../../providers/user_provider.dart';
import '../../widgets/metric_imperial_toggle.dart';
import '../../widgets/section_header.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();

  String? _gender;
  String? _activityLevel;
  String _unitPreference = 'metric';
  String? _ageError;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final repository = ref.read(databaseProvider);
    final profile = await repository.getUserProfile();
    final unit = prefs.getString('unit_preference') ??
        profile?.unitPreference ??
        'metric';

    if (profile != null) {
      _nameController.text = profile.name;
      _ageController.text = profile.age?.toString() ?? '';
      _gender = profile.gender;
      _activityLevel = profile.activityLevel;
      _unitPreference = unit;
      ref
          .read(userProfileProvider.notifier)
          .setProfile(profile.copyWith(unitPreference: unit));
    } else {
      _unitPreference = unit;
      ref.read(userProfileProvider.notifier).updateUnitPreference(unit);
    }
    ref.read(unitPreferenceProvider.notifier).state = unit;
    if (!mounted) {
      return;
    }
    setState(() => _loading = false);
  }

  void _onAgeChanged(String value) {
    setState(() => _ageError = validateAge(value));
    final age = int.tryParse(value);
    ref.read(userProfileProvider.notifier).updateAge(age);
  }

  Future<void> _saveProfile() async {
    final ageText = _ageController.text.trim();
    final age = ageText.isEmpty ? null : int.tryParse(ageText);
    setState(() => _ageError = validateAge(ageText));
    if (_ageError != null) {
      return;
    }

    if (_gender == null || _activityLevel == null) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please complete gender and activity.')),
      );
      return;
    }

    final profile = UserProfile(
      name: _nameController.text.trim(),
      age: age,
      gender: _gender,
      unitPreference: _unitPreference,
      activityLevel: _activityLevel,
      createdAt: DateTime.now(),
    );

    ref.read(userProfileProvider.notifier).setProfile(profile);
    ref.read(unitPreferenceProvider.notifier).state = _unitPreference;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('unit_preference', _unitPreference);

    final repository = ref.read(databaseProvider);
    await repository.upsertUserProfile(profile);
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile saved.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(
                    title: 'Personal Details',
                    subtitle: 'Used to improve your metabolic accuracy.',
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Name'),
                    onChanged: (value) =>
                        ref.read(userProfileProvider.notifier).updateName(value),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _ageController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Age',
                      errorText: _ageError,
                    ),
                    onChanged: _onAgeChanged,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Gender',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _buildChoice('Male', _gender == 'male', () {
                        setState(() => _gender = 'male');
                        ref.read(userProfileProvider.notifier).updateGender('male');
                      }),
                      const SizedBox(width: 12),
                      _buildChoice('Female', _gender == 'female', () {
                        setState(() => _gender = 'female');
                        ref.read(userProfileProvider.notifier).updateGender('female');
                      }),
                    ],
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: _activityLevel,
                    decoration: const InputDecoration(
                      labelText: 'Activity Level',
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'Sedentary',
                        child: Text('Sedentary'),
                      ),
                      DropdownMenuItem(
                        value: 'Lightly Active',
                        child: Text('Lightly Active'),
                      ),
                      DropdownMenuItem(
                        value: 'Moderately Active',
                        child: Text('Moderately Active'),
                      ),
                      DropdownMenuItem(
                        value: 'Very Active',
                        child: Text('Very Active'),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() => _activityLevel = value);
                      ref
                          .read(userProfileProvider.notifier)
                          .updateActivityLevel(value);
                    },
                  ),
                  const SizedBox(height: 24),
                  const SectionHeader(
                    title: 'Unit Preference',
                    subtitle: 'Controls calculator defaults.',
                  ),
                  const SizedBox(height: 12),
                  MetricImperialToggle(
                    value: _unitPreference,
                    onChanged: (value) {
                      setState(() => _unitPreference = value);
                      ref
                          .read(userProfileProvider.notifier)
                          .updateUnitPreference(value);
                    },
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _saveProfile,
                      child: const Text('Save Profile'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Complete this section before generating AI plans.',
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildChoice(String label, bool selected, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary.withOpacity(0.15)
                : AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.surface,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: selected
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}
