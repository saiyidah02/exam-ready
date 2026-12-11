import 'package:flutter/material.dart';

import 'home_screen.dart';
import '../models/profile_model.dart';
import '../services/profile_services.dart';
import 'profile_setup_screen.dart';
import '../services/localization_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    checkProfile();
  }

  Future<void> checkProfile() async {
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    StudentProfile? profile = await ProfileService.instance.getProfile();

    if (!mounted) return;

    while (profile == null && mounted) {
      profile = await Navigator.push<StudentProfile>(
        context,
        MaterialPageRoute(builder: (context) => const ProfileSetupScreen()),
      );
    }

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF244E68),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/examready_logo.png',
              width: 120,
              height: 120,
            ),
            SizedBox(height: 20),
            Text(
              'ExamReady',
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 10),
            Text(
              context.tr(
                'Prepare today, succeed tomorrow.',
                'Bersedia hari ini, berjaya esok.',
              ),
              style: TextStyle(fontSize: 14, color: Colors.white70),
            ),
            SizedBox(height: 40),
            CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}
