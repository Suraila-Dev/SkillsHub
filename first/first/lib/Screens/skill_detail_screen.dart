import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/tutorial_model.dart';
import '../models/review_model.dart';
import '../services/firestore_service.dart';
import '../services/auth_service.dart';
import 'chat_screen.dart';

class SkillDetailScreen extends StatefulWidget {
  final TutorialModel tutorial;

  const SkillDetailScreen({
    super.key,
    required this.tutorial,
  });

  @override
  State<SkillDetailScreen> createState() => _SkillDetailScreenState();
}

class _SkillDetailScreenState extends State<SkillDetailScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final AuthService _authService = AuthService();
  final TextEditingController _reviewController = TextEditingController();
  
  double _userRating = 5.0;
  bool _hasLiked = false;
  bool _isSubmittingReview = false;

  @override
  void initState() {
    super.initState();
    _incrementViews();
  }

  Future<void> _incrementViews() async {
    try {
      final updatedTutorial = widget.tutorial.copyWith(
        views: widget.tutorial.views + 1,
      );
      await _firestoreService.updateTutorial(updatedTutorial);
    } catch (e) {
      // Silently fail - view count is not critical
    }
  }

  Future<void> _toggleLike() async {
    try {
      final newLikeCount = _hasLiked 
          ? widget.tutorial.likes - 1 
          : widget.tutorial.likes + 1;
      
      final updatedTutorial = widget.tutorial.copyWith(likes: newLikeCount);
      await _firestoreService.updateTutorial(updatedTutorial);
      
      setState(() => _hasLiked = !_hasLiked);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _submitReview() async {
    if (_reviewController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please write a review')),
      );
      return;
    }

    setState(() => _isSubmittingReview = true);

    try {
      final user = _authService.currentUser;
      if (user == null) throw Exception('Please login to submit a review');

      final userData = await _authService.getUserData(user.uid);
      if (userData == null) throw Exception('User data not found');

      final review = ReviewModel(
        id: const Uuid().v4(),
        tutorialId: widget.tutorial.id,
        reviewerId: user.uid,
        reviewerName: userData.name,
        reviewerImageUrl: userData.profileImageUrl,
        rating: _userRating,
        comment: _reviewController.text.trim(),
        createdAt: DateTime.now(),
      );

      await _firestoreService.addReview(review);

      if (!mounted) return;
      _reviewController.clear();
      setState(() => _userRating = 5.0);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Review submitted successfully!'),
          backgroundColor: Colors.teal,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmittingReview = false);
      }
    }
  }

  Future<void> _startChat() async {
    try {
      final user = _authService.currentUser;
      if (user == null) {
        throw Exception('Please login to start a chat');
      }

      if (user.uid == widget.tutorial.authorId) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('You cannot chat with yourself')),
        );
        return;
      }

      final userData = await _authService.getUserData(user.uid);
      if (userData == null) throw Exception('User data not found');

      final chatRoomId = await _firestoreService.createChatRoom(
        user.uid,
        widget.tutorial.authorId,
        userData.name,
        widget.tutorial.authorName,
      );

      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ChatScreen(
            chatRoomId: chatRoomId,
            otherUserId: widget.tutorial.authorId,
            otherUserName: widget.tutorial.authorName,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.tutorial.title),
        backgroundColor: Colors.teal,
        actions: [
          IconButton(
            icon: Icon(_hasLiked ? Icons.favorite : Icons.favorite_border),
            onPressed: _toggleLike,
            color: _hasLiked ? Colors.red : Colors.white,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Section
            Container(
              padding: const EdgeInsets.all(20),
              color: Colors.teal.shade50,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.tutorial.title,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundImage: widget.tutorial.authorImageUrl != null
                            ? NetworkImage(widget.tutorial.authorImageUrl!)
                            : null,
                        backgroundColor: Colors.teal.shade200,
                        child: widget.tutorial.authorImageUrl == null
                            ? const Icon(Icons.person, color: Colors.white)
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.tutorial.authorName,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              widget.tutorial.skillCategory,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Icon(Icons.star, color: Colors.amber.shade600, size: 20),
                      const SizedBox(width: 4),
                      Text(
                        widget.tutorial.rating.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        ' (${widget.tutorial.reviewCount} reviews)',
                        style: const TextStyle(color: Colors.grey),
                      ),
                      const Spacer(),
                      Icon(Icons.visibility, size: 16, color: Colors.grey.shade600),
                      const SizedBox(width: 4),
                      Text('${widget.tutorial.views}'),
                      const SizedBox(width: 16),
                      Icon(Icons.favorite, size: 16, color: Colors.red.shade400),
                      const SizedBox(width: 4),
                      Text('${widget.tutorial.likes}'),
                    ],
                  ),
                ],
              ),
            ),

            // Description
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Description',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.tutorial.description,
                    style: const TextStyle(fontSize: 16, height: 1.5),
                  ),
                ],
              ),
            ),

            const Divider(),

            // Content
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tutorial Content',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.tutorial.content,
                    style: const TextStyle(fontSize: 15, height: 1.6),
                  ),
                ],
              ),
            ),

            // Video Link
            if (widget.tutorial.videoUrl != null && widget.tutorial.videoUrl!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Divider(),
                    const SizedBox(height: 12),
                    const Text(
                      'Video Tutorial',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () {
                        // Open video URL
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.red.shade200),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.play_circle_filled, color: Colors.red.shade700, size: 32),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                widget.tutorial.videoUrl!,
                                style: TextStyle(
                                  color: Colors.red.shade700,
                                  decoration: TextDecoration.underline,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 20),
            const Divider(),

            // Tags
            if (widget.tutorial.tags.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tags',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: widget.tutorial.tags.map((tag) {
                        return Chip(
                          label: Text(tag),
                          backgroundColor: Colors.teal.shade100,
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),

            const Divider(),

            // Reviews Section
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Reviews',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Add Review
                  Card(
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Write a Review',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              const Text('Rating: '),
                              ...List.generate(5, (index) {
                                return IconButton(
                                  icon: Icon(
                                    index < _userRating ? Icons.star : Icons.star_border,
                                    color: Colors.amber.shade600,
                                  ),
                                  onPressed: () {
                                    setState(() => _userRating = index + 1.0);
                                  },
                                );
                              }),
                              Text(
                                _userRating.toStringAsFixed(0),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _reviewController,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              hintText: 'Share your experience...',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _isSubmittingReview ? null : _submitReview,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.teal,
                              ),
                              child: _isSubmittingReview
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Text('Submit Review'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Reviews List
                  StreamBuilder<List<ReviewModel>>(
                    stream: _firestoreService.getReviews(widget.tutorial.id),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(20),
                            child: Text(
                              'No reviews yet. Be the first to review!',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                        );
                      }

                      final reviews = snapshot.data!;
                      return Column(
                        children: reviews.map((review) {
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        backgroundImage: review.reviewerImageUrl != null
                                            ? NetworkImage(review.reviewerImageUrl!)
                                            : null,
                                        backgroundColor: Colors.grey.shade300,
                                        child: review.reviewerImageUrl == null
                                            ? const Icon(Icons.person)
                                            : null,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              review.reviewerName,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            Row(
                                              children: [
                                                ...List.generate(5, (index) {
                                                  return Icon(
                                                    index < review.rating
                                                        ? Icons.star
                                                        : Icons.star_border,
                                                    color: Colors.amber.shade600,
                                                    size: 16,
                                                  );
                                                }),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      Text(
                                        _formatDate(review.createdAt),
                                        style: const TextStyle(
                                          color: Colors.grey,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Text(review.comment),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: ElevatedButton.icon(
          onPressed: _startChat,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.teal,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          icon: const Icon(Icons.chat_bubble_outline),
          label: const Text(
            'Contact Author',
            style: TextStyle(fontSize: 16),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 7) {
      return '${date.day}/${date.month}/${date.year}';
    } else if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
}
