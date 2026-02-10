class Message {
  final int id;
  final int userId;
  final String text;
  final String room;
  final String timestamp;
  final String userName;

  Message({
    required this.id,
    required this.userId,
    required this.text,
    required this.room,
    required this.timestamp,
    required this.userName,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'],
      userId: json['sender']['id'],
      text: json['text'],
      room: json['room'],
      timestamp: json['created_at'],
      userName: '${json['sender']['name']} ${json['sender']['surname']}',
    );
  }
}
