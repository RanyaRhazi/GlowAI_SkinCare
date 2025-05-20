import 'package:flutter/material.dart';
import '../screens/home_screen.dart';
import '../screens/account/login_screen.dart';
import '../services/auth_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    try {
      // Get the token and print it for debugging
      final token = await _authService.getToken();
      print("Current token: $token");

      // Check if logged in
      final isLoggedIn = await _authService.isLoggedIn();
      print("Is logged in: $isLoggedIn");

      if (!mounted) return;

      // Navigate to the appropriate screen
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) =>
              isLoggedIn ? const HomeScreen() : const LoginScreen(),
        ),
      );
    } catch (e) {
      print("Error checking login status: $e");
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFE6F2FF),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // App logo or icon
            Icon(
              Icons.spa,
              size: 100,
              color: Color(0xFF4A90E2),
            ),
            SizedBox(height: 24),
            Text(
              'GlowAI',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: 48),
            CircularProgressIndicator(
              color: Color(0xFF4A90E2),
            ),
          ],
        ),
      ),
    );
  }
}
