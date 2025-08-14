import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'login.dart'; // Import the LoginPage

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _setPortraitOrientation();  // Lock orientation to portrait
    _navigateToLogin();
  }

  // Lock orientation to portrait mode
  void _setPortraitOrientation() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }

  // Navigate to the login page after a delay
  void _navigateToLogin() async {
    await Future.delayed(Duration(seconds: 3)); // Wait for 3 seconds
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => LoginPage()), // Navigate to login page
    );
  }

  @override
  void dispose() {
    // Restore orientation when leaving the splash screen
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF01152e), // Background color
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Hero(
              tag: 'splash_logo', // Tag for hero animation if you want
              child: Image.asset(
                'assets/Designer.jpeg', // Your app's logo
                height: 150,
                width: 150,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'CarFX', // App name or slogan
              style: TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
