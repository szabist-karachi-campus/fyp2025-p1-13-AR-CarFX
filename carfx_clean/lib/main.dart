import 'package:carfx_clean/Screens/change_password_page.dart';
import 'package:carfx_clean/Screens/login.dart';
import 'package:carfx_clean/Screens/otp_page.dart';
import 'package:carfx_clean/Screens/splash_screen.dart';
import 'package:carfx_clean/theme/theme_data.dart';
import 'package:carfx_clean/theme/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ Initialize Firebase (required for Google Sign-In via Firebase)
  await Firebase.initializeApp();

  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      title: 'CarFX',
      debugShowCheckedModeBanner: false,
      themeMode: themeProvider.themeMode,
      theme: MyThemes.lightTheme.copyWith(
        textTheme: Theme.of(context).textTheme.apply(fontFamily: 'ShareTech'),
      ),
      darkTheme: MyThemes.darkTheme.copyWith(
        textTheme: Theme.of(context).textTheme.apply(fontFamily: 'ShareTech'),
      ),
      initialRoute: '/',
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/':
            return MaterialPageRoute(builder: (_) => SplashScreen());
          case '/login':
            return MaterialPageRoute(builder: (_) => const LoginPage());
          case '/otp':
            final email = settings.arguments as String;
            return MaterialPageRoute(builder: (_) => OtpPage(email: email));
          case '/changepassword':
            final email = settings.arguments as String;
            return MaterialPageRoute(builder: (_) => ChangePasswordPage(email: email));
          default:
            return MaterialPageRoute(
              builder: (_) => Scaffold(
                body: Center(child: Text('No route defined for ${settings.name}')),
              ),
            );
        }
      },
    );
  }
}
