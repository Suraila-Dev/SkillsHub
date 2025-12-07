import 'package:flutter/material.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  final List<Map<String, dynamic>> sampleSkills = const [
    {
      "title": "Flutter Development",
      "icon": Icons.phone_android,
      "color": Colors.deepPurple,
    },
    {
      "title": "UI/UX Design",
      "icon": Icons.design_services,
      "color": Colors.pinkAccent,
    },
    {"title": "Cooking", "icon": Icons.restaurant_menu, "color": Colors.orange},
    {"title": "Music", "icon": Icons.music_note, "color": Colors.blue},
    {
      "title": "Language Learning",
      "icon": Icons.language,
      "color": Colors.green,
    },
    {"title": "Data Science", "icon": Icons.analytics, "color": Colors.indigo},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFB2DFDB), // Soft teal background
      appBar: AppBar(
        title: const Text('Explore Skills'),
        centerTitle: true,
        backgroundColor: const Color(0xFF00695C), // Dark teal
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // 🔍 Search bar
            TextField(
              decoration: InputDecoration(
                hintText: "Search skills, mentors, or learners...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 15,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // 📚 Skills Grid
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, // 2 cards per row
                  childAspectRatio: 1.2,
                  crossAxisSpacing: 15,
                  mainAxisSpacing: 15,
                ),
                itemCount: sampleSkills.length,
                itemBuilder: (context, index) {
                  final skill = sampleSkills[index];
                  return GestureDetector(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Opening ${skill['title']}...")),
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 6,
                            offset: const Offset(2, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircleAvatar(
                            backgroundColor: skill['color'].withOpacity(0.2),
                            radius: 30,
                            child: Icon(
                              skill['icon'],
                              size: 32,
                              color: skill['color'],
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            skill['title'],
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
