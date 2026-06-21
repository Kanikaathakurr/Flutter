library;

const int kCurrentUserId = 1;

class Post {
  final int id;
  final int userId;
  final String title;
  final String body;
  bool isLiked;

  Post({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    this.isLiked = false,
  });

  factory Post.fromJson(Map<String, dynamic> json) => Post(
    id: json['id'],
    userId: json['userId'],
    title: json['title'] ?? '',
    body: json['body'] ?? '',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'title': title,
    'body': body,
  };
}

class Comment {
  final int id;
  final String name;
  final String email;
  final String body;

  Comment({
    required this.id,
    required this.name,
    required this.email,
    required this.body,
  });

  factory Comment.fromJson(Map<String, dynamic> json) => Comment(
    id: json['id'],
    name: json['name'] ?? '',
    email: json['email'] ?? '',
    body: json['body'] ?? '',
  );
}

class User {
  final int id;
  final String name;
  final String username;
  final String email;
  final String bio;

  User({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    required this.bio,
  });

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'],
    name: json['name'] ?? '',
    username: json['username'] ?? '',
    email: json['email'] ?? '',
    bio: json['company']?['catchPhrase'] ?? '',
  );
}
