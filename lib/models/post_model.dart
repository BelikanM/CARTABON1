class Post {
  final int id;
  final int userId;
  final String title;
  final String content;
  final List<String> media;
  final String timestamp;
  final String userName;

  Post({
    required this.id,
    required this.userId,
    required this.title,
    required this.content,
    required this.media,
    required this.timestamp,
    required this.userName,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'],
      userId: json['author']['id'],
      title: json['title'],
      content: json['content'],
      media: List<String>.from(json['media'] ?? []),
      timestamp: json['created_at'],
      userName: '${json['author']['name']} ${json['author']['surname']}',
    );
  }
}
