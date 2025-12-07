import 'package:flutter/material.dart';

// CORRECT IMPORT - matches your folder structure in main.dart
import 'explore_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.teal.shade50,
      appBar: AppBar(
        backgroundColor: Colors.teal.shade700,
        elevation: 4,
        centerTitle: true,
        title: const Text(
          "SkillHub",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 24,
            color: Colors.white,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 40),

            // Logo
            CircleAvatar(
              radius: 60,
              backgroundColor: Colors.teal.shade100,
              child: const Icon(
                Icons.lightbulb_outline,
                size: 60,
                color: Colors.teal,
              ),
            ),

            const SizedBox(height: 30),
            const Text(
              "Welcome to SkillHub!",
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.teal,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              "Discover new skills, connect with experts, and grow your potential.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.black54),
            ),
            const SizedBox(height: 40),

            // Explore Skills Button
            _buildHomeButton(
              context,
              icon: Icons.explore,
              label: "Explore Skills",
              routeBuilder: (_) => const ExploreScreen(),
              color: Colors.teal.shade400,
            ),

            const SizedBox(height: 15),
            _buildHomeButton(
              context,
              icon: Icons.chat_bubble_outline,
              label: "Community Chat",
              routeName: '/chat',
              color: Colors.teal.shade600,
            ),

            const SizedBox(height: 15),
            _buildHomeButton(
              context,
              icon: Icons.person_outline,
              label: "My Profile",
              routeName: '/profile',
              color: Colors.teal.shade800,
            ),

            const SizedBox(height: 15),
            _buildHomeButton(
              context,
              icon: Icons.settings_outlined,
              label: "Settings",
              routeName: '/settings',
              color: Colors.grey.shade700,
            ),
          ],
        ),
      ),
    );
  }

  // Reusable Button
  Widget _buildHomeButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    Widget Function(BuildContext)? routeBuilder,
    String? routeName,
    required Color color,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton.icon(
        onPressed: () {
          if (routeBuilder != null) {
            Navigator.push(context, MaterialPageRoute(builder: routeBuilder));
          } else if (routeName != null) {
            Navigator.pushNamed(context, routeName);
          }
        },
        icon: Icon(icon, color: Colors.white),
        label: Text(
          label,
          style: const TextStyle(
            fontSize: 18,
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 6,
          shadowColor: Colors.black26,
        ),
      ),
    );
  }
}
