class Note {
  final int id;
  final int userId;
  final String content;
  final String timestamp;

  Note({
    required this.id,
    required this.userId,
    required this.content,
    required this.timestamp,
  });

  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      id: json['id'],
      userId: json['user_id'],
      content: json['content'],
      timestamp: json['timestamp'],
    );
  }
}
