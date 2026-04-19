enum MessageType { text, image, system }

class Message {
  final String id;
  final String taskId;
  final String senderId;
  final String receiverId;
  final String content;
  final MessageType type;
  final String? imageUrl;
  final DateTime createdAt;

  const Message({
    required this.id,
    required this.taskId,
    required this.senderId,
    required this.receiverId,
    required this.content,
    required this.type,
    required this.createdAt,
    this.imageUrl,
  });
}
