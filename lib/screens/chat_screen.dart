import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/chat_message.dart';
import '../services/chat_service.dart';
import '../services/study_controller.dart';
import '../widgets/study_widgets.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({
    super.key,
    required this.active,
    required this.onOpenAccount,
  });

  final bool active;
  final VoidCallback onOpenAccount;

  @override
  Widget build(BuildContext context) {
    if (!active) return const SizedBox.shrink();
    final state = context.watch<StudyController>();
    final user = state.user;
    if (!state.store.firebaseReady || user == null) {
      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SectionTitle('Study room chat'),
          Surface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.forum_outlined, size: 36),
                const SizedBox(height: 12),
                Text(
                  state.store.firebaseReady
                      ? 'Sign in to join the campus lounge.'
                      : 'Cloud chat is available when Firebase is configured.',
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: onOpenAccount,
                  child: const Text('Open account'),
                ),
              ],
            ),
          ),
        ],
      );
    }
    final name = user.displayName?.trim();
    return StudyRoomChat(
      key: ValueKey(user.uid),
      senderId: user.uid,
      senderName: name != null && name.isNotEmpty
          ? name
          : (user.email?.split('@').first ?? 'Student'),
      repository: FirestoreChatRepository(),
    );
  }
}

class StudyRoomChat extends StatefulWidget {
  const StudyRoomChat({
    super.key,
    required this.senderId,
    required this.senderName,
    required this.repository,
  });

  final String senderId;
  final String senderName;
  final ChatRepository repository;

  @override
  State<StudyRoomChat> createState() => _StudyRoomChatState();
}

class _StudyRoomChatState extends State<StudyRoomChat> {
  final _input = TextEditingController();
  final _marked = <String>{};
  late Stream<List<ChatMessage>> _messages;
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _messages = widget.repository.watchMessages();
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _retry() {
    setState(() {
      _messages = widget.repository.watchMessages();
      _error = null;
    });
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await widget.repository.send(
        senderId: widget.senderId,
        senderName: widget.senderName,
        text: text,
      );
      if (mounted) _input.clear();
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Message could not be sent. Please retry.');
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _markVisible(List<ChatMessage> messages) {
    final ids = messages
        .where(
          (m) =>
              m.senderId != widget.senderId &&
              !m.pending &&
              !m.readBy.contains(widget.senderId) &&
              !_marked.contains(m.id),
        )
        .map((m) => m.id)
        .toList();
    if (ids.isEmpty) return;
    _marked.addAll(ids);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      try {
        await widget.repository.markRead(ids, widget.senderId);
      } catch (_) {
        _marked.removeAll(ids);
      }
    });
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(
          'Study room chat',
          subtitle: 'Campus lounge · Live group messages',
        ),
        Expanded(
          child: Surface(
            padding: const EdgeInsets.all(12),
            child: StreamBuilder<List<ChatMessage>>(
              stream: _messages,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Chat is unavailable. Please retry.'),
                        TextButton(
                          onPressed: _retry,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final messages = snapshot.data!;
                if (messages.isEmpty) {
                  return const Center(
                    child: Text('No messages yet. Say hello!'),
                  );
                }
                _markVisible(messages);
                return ListView.builder(
                  reverse: true,
                  itemCount: messages.length,
                  itemBuilder: (context, index) => _MessageBubble(
                    message: messages[index],
                    mine: messages[index].senderId == widget.senderId,
                  ),
                );
              },
            ),
          ),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _input,
                maxLength: 1000,
                minLines: 1,
                maxLines: 3,
                enabled: !_sending,
                decoration: const InputDecoration(
                  hintText: 'Write a message',
                  counterText: '',
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              tooltip: 'Send message',
              onPressed: _sending ? null : _send,
              icon: _sending
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send_rounded),
            ),
          ],
        ),
      ],
    ),
  );
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message, required this.mine});
  final ChatMessage message;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final time = MaterialLocalizations.of(
      context,
    ).formatTimeOfDay(TimeOfDay.fromDateTime(message.sentAt));
    final readers = message.readBy.where((id) => id != message.senderId).length;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 440),
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: mine
              ? scheme.primaryContainer
              : scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.senderName,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(message.text),
            const SizedBox(height: 4),
            Text(
              time +
                  (message.pending
                      ? ' · Sending…'
                      : mine && readers > 0
                      ? ' · Read by $readers'
                      : ''),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
