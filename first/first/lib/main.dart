import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';

// Importing all screens
import 'Screens/welcome_screen.dart';
import 'Screens/login_screen.dart';
import 'Screens/signup_screen.dart';
import 'Screens/home_screen.dart';
import 'Screens/explore_screen.dart';
import 'Screens/profile_screen.dart';
import 'Screens/settings_screen.dart';
import 'Screens/create_tutorial_screen.dart';
import 'Screens/edit_profile_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase with platform-specific options
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print('Firebase initialized successfully');
  } catch (e) {
    print('Firebase initialization failed: $e');
    print('App will continue without Firebase functionality');
  }
  
  runApp(const SkillHubApp());
}

class SkillHubApp extends StatelessWidget {
  const SkillHubApp({super.key});
// Changes Done by Ayaad
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SkillHub',
      theme: ThemeData(
        primarySwatch: Colors.teal,
        scaffoldBackgroundColor: const Color(0xFFB2DFDB),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.teal,
          foregroundColor: Colors.white,
          elevation: 2,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            foregroundColor: Colors.white,
          ),
        ),
      ),
      home: const AuthWrapper(),
      routes: {
        '/welcome': (context) => const WelcomeScreen(),
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignupScreen(),
        '/home': (context) => const HomeScreen(),
        '/explore': (context) => const ExploreScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/settings': (context) => const SettingsScreen(),
        '/createTutorial': (context) => const CreateTutorialScreen(),
        '/editProfile': (context) => const EditProfileScreen(),
      },
    );
  }
}

// Auth Wrapper to handle authentication state
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    try {
      return StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          // Show loading spinner while checking auth state
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            );
          }

          // Handle errors
          if (snapshot.hasError) {
            print('Auth error: ${snapshot.error}');
            return const WelcomeScreen();
          }

          // If user is logged in, show home screen
          if (snapshot.hasData) {
            return const HomeScreen();
          }

          // If user is not logged in, show welcome screen
          return const WelcomeScreen();
        },
      );
    } catch (e) {
      print('AuthWrapper error: $e');
      // If Firebase is not initialized, show welcome screen
      return const WelcomeScreen();
    }
  }
}
