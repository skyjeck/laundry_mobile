import 'package:flutter/material.dart';
import 'package:freshclean/api/session_manager.dart';
import 'package:freshclean/screens/dashboard_screen.dart';
import 'package:freshclean/screens/onboarding/onboarding_screen.dart';

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool isLoading = true;
  Map<String, dynamic>? user;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    final userData = await SessionManager.getUser();
    if (mounted) {
      setState(() {
        user = userData;
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (user != null) {
      return HomeScreen(user: user);
    } else {
      return const OnboardingScreen();
    }
  }
}
