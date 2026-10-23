import 'package:flutter/material.dart';
import 'screens/account/login_screen.dart';
import 'screens/home_screen.dart';
import 'constants/colors.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(const GlowAI());
}

class GlowAI extends StatelessWidget {
  const GlowAI({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GlowAI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.blueGray),
        useMaterial3: true,
      ),
      home:
          const SplashScreen(), // Start with SplashScreen to check login status
    );
  }
}
