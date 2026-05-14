import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../providers/database_provider.dart';
import '../home/home_screen.dart';
import 'onboarding_screen.dart';

class OnboardingGate extends ConsumerStatefulWidget {
  const OnboardingGate({super.key});

  @override
  ConsumerState<OnboardingGate> createState() => _OnboardingGateState();
}

class _OnboardingGateState extends ConsumerState<OnboardingGate> {
  late final Future<bool> _startupFuture;

  @override
  void initState() {
    super.initState();
    _startupFuture = Future.wait([
      _warmUpDatabase(),
      _isOnboardingComplete(),
    ]).then((values) => values[1] as bool);
  }

  Future<void> _warmUpDatabase() async {
    await ref.read(databaseProvider).database;
  }

  Future<bool> _isOnboardingComplete() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('onboarding_complete') ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _startupFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.data == true) {
          return const HomeScreen();
        }
        return const OnboardingScreen();
      },
    );
  }
}
