import 'package:hive_ce/hive.dart';
import 'hive_type_ids.dart';

enum ScheduleType { oneTime, recurring }

enum ReminderStatus { pending, confirmed, completed, canceled }

class Reminder {
  Reminder({
    required this.id,
    required this.title,
    required this.description,
    required this.scheduleType,
    required this.timeZone,
    this.scheduledAt,
    this.rrule,
    this.priority = 3,
    this.requiresConfirmation = true,
    this.status = ReminderStatus.pending,
    required this.sourceConversationId,
    required this.sourceMessageId,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String description;
  final ScheduleType scheduleType;
  final DateTime? scheduledAt;
  final String? rrule;
  final String timeZone;
  final int priority;
  final bool requiresConfirmation;
  final ReminderStatus status;
  final String sourceConversationId;
  final String sourceMessageId;
  final DateTime createdAt;
  final DateTime updatedAt;
}

class ReminderAdapter extends TypeAdapter<Reminder> {
  @override
  final int typeId = HiveTypeIds.reminder;

  @override
  Reminder read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (var i = 0; i < numOfFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return Reminder(
      id: fields[0] as String,
      title: fields[1] as String,
      description: fields[2] as String,
      scheduleType: ScheduleType.values[fields[3] as int],
      timeZone: fields[4] as String,
      scheduledAt: fields[5] as DateTime?,
      rrule: fields[6] as String?,
      priority: fields[7] as int,
      requiresConfirmation: fields[8] as bool,
      status: ReminderStatus.values[fields[9] as int],
      sourceConversationId: fields[10] as String,
      sourceMessageId: fields[11] as String,
      createdAt: fields[12] as DateTime,
      updatedAt: fields[13] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, Reminder obj) {
    writer
      ..writeByte(14)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.scheduleType.index)
      ..writeByte(4)
      ..write(obj.timeZone)
      ..writeByte(5)
      ..write(obj.scheduledAt)
      ..writeByte(6)
      ..write(obj.rrule)
      ..writeByte(7)
      ..write(obj.priority)
      ..writeByte(8)
      ..write(obj.requiresConfirmation)
      ..writeByte(9)
      ..write(obj.status.index)
      ..writeByte(10)
      ..write(obj.sourceConversationId)
      ..writeByte(11)
      ..write(obj.sourceMessageId)
      ..writeByte(12)
      ..write(obj.createdAt)
      ..writeByte(13)
      ..write(obj.updatedAt);
  }
}
