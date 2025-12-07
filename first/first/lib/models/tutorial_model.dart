import 'package:cloud_firestore/cloud_firestore.dart';

class TutorialModel {
  final String id;
  final String title;
  final String description;
  final String skillCategory;
  final String authorId;
  final String authorName;
  final String? authorImageUrl;
  final String content; // Can be text content or instructions
  final String? videoUrl; // YouTube or other video link
  final List<String> tags;
  final DateTime createdAt;
  final int views;
  final int likes;
  final double rating;
  final int reviewCount;

  TutorialModel({
    required this.id,
    required this.title,
    required this.description,
    required this.skillCategory,
    required this.authorId,
    required this.authorName,
    this.authorImageUrl,
    required this.content,
    this.videoUrl,
    this.tags = const [],
    required this.createdAt,
    this.views = 0,
    this.likes = 0,
    this.rating = 0.0,
    this.reviewCount = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'skillCategory': skillCategory,
      'authorId': authorId,
      'authorName': authorName,
      'authorImageUrl': authorImageUrl,
      'content': content,
      'videoUrl': videoUrl,
      'tags': tags,
      'createdAt': Timestamp.fromDate(createdAt),
      'views': views,
      'likes': likes,
      'rating': rating,
      'reviewCount': reviewCount,
    };
  }

  factory TutorialModel.fromMap(Map<String, dynamic> map) {
    return TutorialModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      skillCategory: map['skillCategory'] ?? '',
      authorId: map['authorId'] ?? '',
      authorName: map['authorName'] ?? '',
      authorImageUrl: map['authorImageUrl'],
      content: map['content'] ?? '',
      videoUrl: map['videoUrl'],
      tags: List<String>.from(map['tags'] ?? []),
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      views: map['views'] ?? 0,
      likes: map['likes'] ?? 0,
      rating: (map['rating'] ?? 0.0).toDouble(),
      reviewCount: map['reviewCount'] ?? 0,
    );
  }

  TutorialModel copyWith({
    String? id,
    String? title,
    String? description,
    String? skillCategory,
    String? authorId,
    String? authorName,
    String? authorImageUrl,
    String? content,
    String? videoUrl,
    List<String>? tags,
    DateTime? createdAt,
    int? views,
    int? likes,
    double? rating,
    int? reviewCount,
  }) {
    return TutorialModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      skillCategory: skillCategory ?? this.skillCategory,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      authorImageUrl: authorImageUrl ?? this.authorImageUrl,
      content: content ?? this.content,
      videoUrl: videoUrl ?? this.videoUrl,
      tags: tags ?? this.tags,
      createdAt: createdAt ?? this.createdAt,
      views: views ?? this.views,
      likes: likes ?? this.likes,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
    );
  }
}
