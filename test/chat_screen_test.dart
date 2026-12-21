import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_window/models/chat_message.dart';
import 'package:study_window/screens/chat_screen.dart';
import 'package:study_window/services/chat_service.dart';

class FakeChatRepository implements ChatRepository {
  final updates = StreamController<List<ChatMessage>>();
  String? sentText;
  List<String> readIds = [];

  @override
  Stream<List<ChatMessage>> watchMessages() => updates.stream;

  @override
  Future<void> send({
    required String senderId,
    required String senderName,
    required String text,
  }) async {
    sentText = text;
  }

  @override
  Future<void> markRead(List<String> messageIds, String readerId) async {
    readIds = messageIds;
  }
}

void main() {
  test('chat messages parse timestamps and readers', () {
    final time = DateTime.utc(2026, 12, 21, 10);
    final message = ChatMessage.fromJson('m1', {
      'senderId': 'student-a',
      'senderName': 'Student A',
      'text': 'Hello',
      'sentAt': Timestamp.fromDate(time),
      'readBy': ['student-a', 'student-b'],
    });
    expect(message.text, 'Hello');
    expect(message.sentAt.toUtc(), time);
    expect(message.readBy, {'student-a', 'student-b'});
  });

  testWidgets('room displays messages, marks read and sends text', (
    tester,
  ) async {
    final repository = FakeChatRepository();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StudyRoomChat(
            senderId: 'student-b',
            senderName: 'Student B',
            repository: repository,
          ),
        ),
      ),
    );
    repository.updates.add([
      ChatMessage(
        id: 'm1',
        senderId: 'student-a',
        senderName: 'Student A',
        text: 'Study at noon?',
        sentAt: DateTime.utc(2026, 12, 21, 10),
        readBy: {'student-a'},
      ),
    ]);
    await tester.pumpAndSettle();
    expect(find.text('Study at noon?'), findsOneWidget);
    expect(repository.readIds, ['m1']);
    await tester.enterText(find.byType(TextField), 'Yes!');
    await tester.tap(find.byTooltip('Send message'));
    await tester.pumpAndSettle();
    expect(repository.sentText, 'Yes!');
    await tester.pumpWidget(const SizedBox.shrink());
    unawaited(repository.updates.close());
  });
}
