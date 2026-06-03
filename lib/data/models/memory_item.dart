import 'package:hive_ce/hive.dart';
import 'hive_type_ids.dart';

class MemoryItem {
  MemoryItem({
    required this.id,
    required this.content,
    required this.approved,
    required this.sourceConversationId,
    required this.sourceMessageId,
    required this.createdAt,
  });

  final String id;
  final String content;
  final bool approved;
  final String sourceConversationId;
  final String sourceMessageId;
  final DateTime createdAt;
}

class MemoryItemAdapter extends TypeAdapter<MemoryItem> {
  @override
  final int typeId = HiveTypeIds.memoryItem;

  @override
  MemoryItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (var i = 0; i < numOfFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return MemoryItem(
      id: fields[0] as String,
      content: fields[1] as String,
      approved: fields[2] as bool,
      sourceConversationId: fields[3] as String,
      sourceMessageId: fields[4] as String,
      createdAt: fields[5] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, MemoryItem obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.content)
      ..writeByte(2)
      ..write(obj.approved)
      ..writeByte(3)
      ..write(obj.sourceConversationId)
      ..writeByte(4)
      ..write(obj.sourceMessageId)
      ..writeByte(5)
      ..write(obj.createdAt);
  }
}
