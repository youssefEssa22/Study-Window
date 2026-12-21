import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.text,
    required this.sentAt,
    required this.readBy,
    this.pending = false,
  });

  final String id;
  final String senderId;
  final String senderName;
  final String text;
  final DateTime sentAt;
  final Set<String> readBy;
  final bool pending;

  factory ChatMessage.fromJson(
    String id,
    Map<String, dynamic> json, {
    bool pending = false,
  }) {
    final time = json['sentAt'] ?? json['clientSentAt'];
    return ChatMessage(
      id: id,
      senderId: json['senderId'] as String? ?? '',
      senderName: json['senderName'] as String? ?? 'Student',
      text: json['text'] as String? ?? '',
      sentAt: time is Timestamp
          ? time.toDate()
          : DateTime.fromMillisecondsSinceEpoch(0),
      readBy: (json['readBy'] as List? ?? const []).whereType<String>().toSet(),
      pending: pending,
    );
  }
}
