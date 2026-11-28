class Comment {
  final String id;
  final String username;
  final String commentText;
  final DateTime createdAt;

  const Comment({
    required this.id,
    required this.username,
    required this.commentText,
    required this.createdAt
  });

  factory Comment.fromJson(Map<String,dynamic> json) => Comment(
    id: json['id'] as String,
    username: json['username'] as String,
    commentText: json['commentText'] as String,
    createdAt: json['createdAt'] as DateTime
  );

  Map<String, dynamic> toJson() => {
    'id' : id,
    'username':username,
    'text':commentText,
    'createdAt':createdAt.toIso8601String()
  };
}