import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/tutorial_model.dart';
import '../models/review_model.dart';
import '../models/user_model.dart';
import '../models/chat_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ==================== TUTORIALS ====================

  // Create a new tutorial
  Future<void> createTutorial(TutorialModel tutorial) async {
    try {
      await _firestore
          .collection('tutorials')
          .doc(tutorial.id)
          .set(tutorial.toMap());
    } catch (e) {
      print('Error creating tutorial: $e');
      rethrow;
    }
  }

  // Get all tutorials
  Stream<List<TutorialModel>> getTutorials() {
    return _firestore
        .collection('tutorials')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => TutorialModel.fromMap(doc.data()))
            .toList());
  }

  // Get tutorials by category
  Stream<List<TutorialModel>> getTutorialsByCategory(String category) {
    return _firestore
        .collection('tutorials')
        .where('skillCategory', isEqualTo: category)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => TutorialModel.fromMap(doc.data()))
            .toList());
  }

  // Search tutorials
  Future<List<TutorialModel>> searchTutorials(String query) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('tutorials')
          .where('tags', arrayContains: query.toLowerCase())
          .get();

      return snapshot.docs
          .map((doc) => TutorialModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error searching tutorials: $e');
      return [];
    }
  }

  // Get tutorials by author
  Stream<List<TutorialModel>> getTutorialsByAuthor(String authorId) {
    return _firestore
        .collection('tutorials')
        .where('authorId', isEqualTo: authorId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => TutorialModel.fromMap(doc.data()))
            .toList());
  }

  // Update tutorial
  Future<void> updateTutorial(TutorialModel tutorial) async {
    try {
      await _firestore
          .collection('tutorials')
          .doc(tutorial.id)
          .update(tutorial.toMap());
    } catch (e) {
      print('Error updating tutorial: $e');
      rethrow;
    }
  }

  // Delete tutorial
  Future<void> deleteTutorial(String tutorialId) async {
    try {
      await _firestore.collection('tutorials').doc(tutorialId).delete();
    } catch (e) {
      print('Error deleting tutorial: $e');
      rethrow;
    }
  }

  // ==================== REVIEWS ====================

  // Add review
  Future<void> addReview(ReviewModel review) async {
    try {
      await _firestore.collection('reviews').doc(review.id).set(review.toMap());

      // Update tutorial rating
      await _updateTutorialRating(review.tutorialId);
    } catch (e) {
      print('Error adding review: $e');
      rethrow;
    }
  }

  // Get reviews for a tutorial
  Stream<List<ReviewModel>> getReviews(String tutorialId) {
    return _firestore
        .collection('reviews')
        .where('tutorialId', isEqualTo: tutorialId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ReviewModel.fromMap(doc.data()))
            .toList());
  }

  // Update tutorial rating based on reviews
  Future<void> _updateTutorialRating(String tutorialId) async {
    try {
      QuerySnapshot reviews = await _firestore
          .collection('reviews')
          .where('tutorialId', isEqualTo: tutorialId)
          .get();

      if (reviews.docs.isEmpty) return;

      double totalRating = 0;
      for (var doc in reviews.docs) {
        totalRating += (doc.data() as Map<String, dynamic>)['rating'] ?? 0.0;
      }

      double avgRating = totalRating / reviews.docs.length;

      await _firestore.collection('tutorials').doc(tutorialId).update({
        'rating': avgRating,
        'reviewCount': reviews.docs.length,
      });
    } catch (e) {
      print('Error updating tutorial rating: $e');
    }
  }

  // ==================== CHAT ====================

  // Create or get chat room
  Future<String> createChatRoom(String userId1, String userId2, String name1, String name2) async {
    try {
      // Create a unique ID by sorting user IDs
      List<String> participants = [userId1, userId2]..sort();
      String chatRoomId = participants.join('_');

      DocumentSnapshot doc = await _firestore.collection('chatRooms').doc(chatRoomId).get();

      if (!doc.exists) {
        ChatRoom chatRoom = ChatRoom(
          id: chatRoomId,
          participants: participants,
          participantNames: {userId1: name1, userId2: name2},
          lastMessage: '',
          lastMessageTime: DateTime.now(),
          unreadCount: {userId1: 0, userId2: 0},
        );

        await _firestore.collection('chatRooms').doc(chatRoomId).set(chatRoom.toMap());
      }

      return chatRoomId;
    } catch (e) {
      print('Error creating chat room: $e');
      rethrow;
    }
  }

  // Send message
  Future<void> sendMessage(ChatMessage message, String chatRoomId) async {
    try {
      await _firestore
          .collection('chatRooms')
          .doc(chatRoomId)
          .collection('messages')
          .doc(message.id)
          .set(message.toMap());

      // Update chat room
      await _firestore.collection('chatRooms').doc(chatRoomId).update({
        'lastMessage': message.message,
        'lastMessageTime': Timestamp.fromDate(message.timestamp),
        'unreadCount.${message.receiverId}': FieldValue.increment(1),
      });
    } catch (e) {
      print('Error sending message: $e');
      rethrow;
    }
  }

  // Get messages stream
  Stream<List<ChatMessage>> getMessages(String chatRoomId) {
    return _firestore
        .collection('chatRooms')
        .doc(chatRoomId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ChatMessage.fromMap(doc.data()))
            .toList());
  }

  // Get user's chat rooms
  Stream<List<ChatRoom>> getUserChatRooms(String userId) {
    return _firestore
        .collection('chatRooms')
        .where('participants', arrayContains: userId)
        .orderBy('lastMessageTime', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ChatRoom.fromMap(doc.data()))
            .toList());
  }

  // Mark messages as read
  Future<void> markMessagesAsRead(String chatRoomId, String userId) async {
    try {
      await _firestore.collection('chatRooms').doc(chatRoomId).update({
        'unreadCount.$userId': 0,
      });
    } catch (e) {
      print('Error marking messages as read: $e');
    }
  }

  // ==================== USERS ====================

  // Search users by skills
  Future<List<UserModel>> searchUsersBySkill(String skill) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('users')
          .where('skillsToTeach', arrayContains: skill)
          .get();

      return snapshot.docs
          .map((doc) => UserModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error searching users: $e');
      return [];
    }
  }

  // Get all users (for explore)
  Stream<List<UserModel>> getAllUsers() {
    return _firestore
        .collection('users')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => UserModel.fromMap(doc.data()))
            .toList());
  }
}
