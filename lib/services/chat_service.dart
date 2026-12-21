import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/chat_message.dart';

abstract class ChatRepository {
  Stream<List<ChatMessage>> watchMessages();
  Future<void> send({
    required String senderId,
    required String senderName,
    required String text,
  });
  Future<void> markRead(List<String> messageIds, String readerId);
}

class FirestoreChatRepository implements ChatRepository {
  FirestoreChatRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _messages => _firestore
      .collection('study_rooms')
      .doc('campus_lounge')
      .collection('messages');

  @override
  Stream<List<ChatMessage>> watchMessages() => _messages
      .orderBy('sentAt', descending: true)
      .limit(100)
      .snapshots(includeMetadataChanges: true)
      .map(
        (snapshot) => snapshot.docs
            .map(
              (doc) => ChatMessage.fromJson(
                doc.id,
                doc.data(),
                pending: doc.metadata.hasPendingWrites,
              ),
            )
            .toList(),
      );

  @override
  Future<void> send({
    required String senderId,
    required String senderName,
    required String text,
  }) async {
    final body = text.trim();
    if (body.isEmpty || body.length > 1000) {
      throw ArgumentError('Message must contain 1 to 1000 characters.');
    }
    await _messages.add({
      'senderId': senderId,
      'senderName': senderName,
      'text': body,
      'sentAt': FieldValue.serverTimestamp(),
      'clientSentAt': Timestamp.now(),
      'readBy': [senderId],
    });
  }

  @override
  Future<void> markRead(List<String> messageIds, String readerId) async {
    if (messageIds.isEmpty) return;
    final batch = _firestore.batch();
    for (final id in messageIds.take(100)) {
      batch.update(_messages.doc(id), {
        'readBy': FieldValue.arrayUnion([readerId]),
      });
    }
    await batch.commit();
  }
}
