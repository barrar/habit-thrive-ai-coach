import 'package:hive_ce/hive.dart';
import 'hive_type_ids.dart';

enum MessageRole { user, assistant, system }

enum MessageReaction { none, helpful, notHelpful }

class Message {
  Message({
    required this.id,
    required this.conversationId,
    required this.role,
    required this.content,
    required this.createdAt,
    this.reaction = MessageReaction.none,
  });

  final String id;
  final String conversationId;
  final MessageRole role;
  final String content;
  final DateTime createdAt;
  final MessageReaction reaction;
}

class MessageAdapter extends TypeAdapter<Message> {
  @override
  final int typeId = HiveTypeIds.message;

  @override
  Message read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (var i = 0; i < numOfFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return Message(
      id: fields[0] as String,
      conversationId: fields[1] as String,
      role: MessageRole.values[fields[2] as int],
      content: fields[3] as String,
      createdAt: fields[4] as DateTime,
      reaction: MessageReaction.values[fields[5] as int],
    );
  }

  @override
  void write(BinaryWriter writer, Message obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.conversationId)
      ..writeByte(2)
      ..write(obj.role.index)
      ..writeByte(3)
      ..write(obj.content)
      ..writeByte(4)
      ..write(obj.createdAt)
      ..writeByte(5)
      ..write(obj.reaction.index);
  }
}
