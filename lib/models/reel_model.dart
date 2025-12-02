// models/reel_model.dart
class Reel {
  final String id;
  final String mediaUrl;
  final String caption;
  final List<String> likes;
  final List<Comment> comments;
  final User user;
  final DateTime createdAt;

  Reel({
    required this.id,
    required this.mediaUrl,
    required this.caption,
    required this.likes,
    required this.comments,
    required this.user,
    required this.createdAt,
  });

  factory Reel.fromJson(Map<String, dynamic> json) {
    return Reel(
      id: json['_id'],
      mediaUrl: json['mediaUrl'],
      caption: json['caption'] ?? '',
      likes: List<String>.from(json['likes'] ?? []),
      comments: (json['comments'] as List? ?? []).map((c) => Comment.fromJson(c)).toList(),
      user: User.fromJson(json['user']),
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  Reel copyWith({
    String? id,
    String? mediaUrl,
    String? caption,
    List<String>? likes,
    List<Comment>? comments,
    User? user,
    DateTime? createdAt,
  }) {
    return Reel(
      id: id ?? this.id,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      caption: caption ?? this.caption,
      likes: likes ?? this.likes,
      comments: comments ?? this.comments,
      user: user ?? this.user,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class Comment {
  final String id;
  final String text;
  final User user;
  final DateTime createdAt;

  Comment({
    required this.id,
    required this.text,
    required this.user,
    required this.createdAt,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: json['_id'] ?? '',
      text: json['text'] ?? '',
      user: User.fromJson(json['user']),
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toString()),
    );
  }
}

class User {
  final String id;
  final String username;
  final String profilePic;

  User({
    required this.id,
    required this.username,
    required this.profilePic,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['_id'],
      username: json['username'],
      profilePic: json['profilePic'] ?? '',
    );
  }
}