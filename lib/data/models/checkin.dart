import 'package:hive_ce/hive.dart';
import 'hive_type_ids.dart';

enum CheckInStatus { active, paused }

class CheckInSchedule {
  CheckInSchedule({
    required this.id,
    required this.title,
    required this.prompt,
    required this.rrule,
    required this.timeZone,
    this.status = CheckInStatus.active,
    required this.sourceConversationId,
    required this.sourceMessageId,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String prompt;
  final String rrule;
  final String timeZone;
  final CheckInStatus status;
  final String sourceConversationId;
  final String sourceMessageId;
  final DateTime createdAt;
  final DateTime updatedAt;
}

class CheckInScheduleAdapter extends TypeAdapter<CheckInSchedule> {
  @override
  final int typeId = HiveTypeIds.checkIn;

  @override
  CheckInSchedule read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (var i = 0; i < numOfFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return CheckInSchedule(
      id: fields[0] as String,
      title: fields[1] as String,
      prompt: fields[2] as String,
      rrule: fields[3] as String,
      timeZone: fields[4] as String,
      status: CheckInStatus.values[fields[5] as int],
      sourceConversationId: fields[6] as String,
      sourceMessageId: fields[7] as String,
      createdAt: fields[8] as DateTime,
      updatedAt: fields[9] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, CheckInSchedule obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.prompt)
      ..writeByte(3)
      ..write(obj.rrule)
      ..writeByte(4)
      ..write(obj.timeZone)
      ..writeByte(5)
      ..write(obj.status.index)
      ..writeByte(6)
      ..write(obj.sourceConversationId)
      ..writeByte(7)
      ..write(obj.sourceMessageId)
      ..writeByte(8)
      ..write(obj.createdAt)
      ..writeByte(9)
      ..write(obj.updatedAt);
  }
}
