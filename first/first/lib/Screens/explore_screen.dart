import 'package:flutter/material.dart';
import '../models/tutorial_model.dart';
import '../services/firestore_service.dart';
import '../services/auth_service.dart';
import 'skill_detail_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final AuthService _authService = AuthService();
  final TextEditingController _searchController = TextEditingController();

  String _selectedCategory = 'All';
  String _searchQuery = '';

  final List<String> _categories = [
    'All',
    'Programming',
    'Design',
    'Music',
    'Language',
    'Cooking',
    'Art',
    'Photography',
    'Writing',
    'Mathematics',
    'Science',
    'Other',
  ];

  final Map<String, IconData> _categoryIcons = {
    'Programming': Icons.code,
    'Design': Icons.design_services,
    'Music': Icons.music_note,
    'Language': Icons.language,
    'Cooking': Icons.restaurant_menu,
    'Art': Icons.palette,
    'Photography': Icons.camera_alt,
    'Writing': Icons.edit,
    'Mathematics': Icons.calculate,
    'Science': Icons.science,
    'Other': Icons.category,
    'All': Icons.grid_view,
  };

  final Map<String, Color> _categoryColors = {
    'Programming': Colors.deepPurple,
    'Design': Colors.pinkAccent,
    'Music': Colors.blue,
    'Language': Colors.green,
    'Cooking': Colors.orange,
    'Art': Colors.purple,
    'Photography': Colors.indigo,
    'Writing': Colors.brown,
    'Mathematics': Colors.teal,
    'Science': Colors.cyan,
    'Other': Colors.grey,
    'All': Colors.teal,
  };

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _performSearch() {
    setState(() {
      _searchQuery = _searchController.text.toLowerCase();
    });
  }

  Stream<List<TutorialModel>> _getTutorialsStream() {
    if (_selectedCategory == 'All') {
      return _firestoreService.getTutorials();
    } else {
      return _firestoreService.getTutorialsByCategory(_selectedCategory);
    }
  }

  List<TutorialModel> _filterTutorials(List<TutorialModel> tutorials) {
    if (_searchQuery.isEmpty) return tutorials;

    return tutorials.where((tutorial) {
      return tutorial.title.toLowerCase().contains(_searchQuery) ||
          tutorial.description.toLowerCase().contains(_searchQuery) ||
          tutorial.tags.any((tag) => tag.contains(_searchQuery)) ||
          tutorial.authorName.toLowerCase().contains(_searchQuery);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFB2DFDB),
      appBar: AppBar(
        title: const Text('Explore Skills'),
        centerTitle: true,
        backgroundColor: const Color(0xFF00695C),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle),
            onPressed: () {
              Navigator.pushNamed(context, '/createTutorial');
            },
            tooltip: 'Create Tutorial',
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "Search tutorials, skills, or mentors...",
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _performSearch();
                        },
                      )
                    : null,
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
              onChanged: (value) => _performSearch(),
            ),
          ),

          // Category Filter
          SizedBox(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
                final isSelected = category == _selectedCategory;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(category),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() => _selectedCategory = category);
                    },
                    backgroundColor: Colors.white,
                    selectedColor: Colors.teal.shade200,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : Colors.black87,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),

          // Tutorials List
          Expanded(
            child: StreamBuilder<List<TutorialModel>>(
              stream: _getTutorialsStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text('Error: ${snapshot.error}'),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off, size: 80, color: Colors.grey.shade400),
                        const SizedBox(height: 16),
                        Text(
                          'No tutorials found',
                          style: TextStyle(fontSize: 18, color: Colors.grey.shade600),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Be the first to create one!',
                          style: TextStyle(color: Colors.grey.shade500),
                        ),
                      ],
                    ),
                  );
                }

                final allTutorials = snapshot.data!;
                final filteredTutorials = _filterTutorials(allTutorials);

                if (filteredTutorials.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off, size: 80, color: Colors.grey.shade400),
                        const SizedBox(height: 16),
                        Text(
                          'No results for "$_searchQuery"',
                          style: TextStyle(fontSize: 18, color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredTutorials.length,
                  itemBuilder: (context, index) {
                    final tutorial = filteredTutorials[index];
                    return TutorialCard(
                      tutorial: tutorial,
                      categoryColor: _categoryColors[tutorial.skillCategory] ?? Colors.grey,
                      categoryIcon: _categoryIcons[tutorial.skillCategory] ?? Icons.category,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class TutorialCard extends StatelessWidget {
  final TutorialModel tutorial;
  final Color categoryColor;
  final IconData categoryIcon;

  const TutorialCard({
    super.key,
    required this.tutorial,
    required this.categoryColor,
    required this.categoryIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => SkillDetailScreen(
                tutorial: tutorial,
              ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: categoryColor.withOpacity(0.2),
                    child: Icon(categoryIcon, color: categoryColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tutorial.title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.person, size: 14, color: Colors.grey),
                            const SizedBox(width: 4),
                            Text(
                              tutorial.authorName,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Chip(
                    label: Text(
                      tutorial.skillCategory,
                      style: const TextStyle(fontSize: 12, color: Colors.white),
                    ),
                    backgroundColor: categoryColor,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                tutorial.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.black87),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.star, size: 16, color: Colors.amber.shade600),
                  const SizedBox(width: 4),
                  Text(
                    tutorial.rating.toStringAsFixed(1),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '(${tutorial.reviewCount})',
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  const Spacer(),
                  Icon(Icons.visibility, size: 16, color: Colors.grey.shade600),
                  const SizedBox(width: 4),
                  Text(
                    '${tutorial.views}',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                  const SizedBox(width: 16),
                  Icon(Icons.thumb_up, size: 16, color: Colors.grey.shade600),
                  const SizedBox(width: 4),
                  Text(
                    '${tutorial.likes}',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
