import 'package:hive_ce/hive.dart';
import 'package:uuid/uuid.dart';
import '../models/conversation.dart';
import '../models/message.dart';
import '../storage/hive_service.dart';

class ChatRepository {
  static const _defaultConversationId = 'default_conversation';
  final _uuid = const Uuid();

  Box<Conversation> get _conversations =>
      Hive.box<Conversation>(HiveBoxes.conversations);
  Box<Message> get _messages => Hive.box<Message>(HiveBoxes.messages);

  Conversation getOrCreateDefaultConversation() {
    final existing = _conversations.get(_defaultConversationId);
    if (existing != null) {
      return existing;
    }
    final now = DateTime.now();
    final conversation = Conversation(
      id: _defaultConversationId,
      title: 'Today',
      createdAt: now,
      updatedAt: now,
    );
    _conversations.put(conversation.id, conversation);
    return conversation;
  }

  Future<void> addMessage(Message message) async {
    await _messages.put(message.id, message);
    final conversation = _conversations.get(message.conversationId);
    if (conversation != null) {
      await _conversations.put(
        conversation.id,
        Conversation(
          id: conversation.id,
          title: conversation.title,
          createdAt: conversation.createdAt,
          updatedAt: DateTime.now(),
        ),
      );
    }
  }

  List<Message> messagesForConversation(String conversationId) {
    return _messages.values
        .where((message) => message.conversationId == conversationId)
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  String newMessageId() => _uuid.v4();
}
