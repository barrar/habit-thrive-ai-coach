import 'package:hive_ce/hive.dart';
import 'hive_type_ids.dart';

enum TonePreference { direct, gentle, motivational }

enum CheckInCadence { daily, weekly, custom }

class UserProfile {
  UserProfile({
    required this.id,
    required this.name,
    required this.timeZone,
    required this.tonePreference,
    required this.checkInCadence,
    required this.quietHoursStart,
    required this.quietHoursEnd,
    required this.useHistory,
    required this.useExplicitMemoryOnly,
    required this.goals,
    required this.values,
  });

  final String id;
  final String name;
  final String timeZone;
  final TonePreference tonePreference;
  final CheckInCadence checkInCadence;
  final int quietHoursStart;
  final int quietHoursEnd;
  final bool useHistory;
  final bool useExplicitMemoryOnly;
  final List<String> goals;
  final List<String> values;

  UserProfile copyWith({
    String? name,
    String? timeZone,
    TonePreference? tonePreference,
    CheckInCadence? checkInCadence,
    int? quietHoursStart,
    int? quietHoursEnd,
    bool? useHistory,
    bool? useExplicitMemoryOnly,
    List<String>? goals,
    List<String>? values,
  }) {
    return UserProfile(
      id: id,
      name: name ?? this.name,
      timeZone: timeZone ?? this.timeZone,
      tonePreference: tonePreference ?? this.tonePreference,
      checkInCadence: checkInCadence ?? this.checkInCadence,
      quietHoursStart: quietHoursStart ?? this.quietHoursStart,
      quietHoursEnd: quietHoursEnd ?? this.quietHoursEnd,
      useHistory: useHistory ?? this.useHistory,
      useExplicitMemoryOnly: useExplicitMemoryOnly ?? this.useExplicitMemoryOnly,
      goals: goals ?? this.goals,
      values: values ?? this.values,
    );
  }

  static UserProfile defaults() {
    return UserProfile(
      id: 'primary',
      name: 'Friend',
      timeZone: DateTime.now().timeZoneName,
      tonePreference: TonePreference.gentle,
      checkInCadence: CheckInCadence.weekly,
      quietHoursStart: 22 * 60,
      quietHoursEnd: 7 * 60,
      useHistory: true,
      useExplicitMemoryOnly: false,
      goals: const [],
      values: const [],
    );
  }
}

class UserProfileAdapter extends TypeAdapter<UserProfile> {
  @override
  final int typeId = HiveTypeIds.userProfile;

  @override
  UserProfile read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (var i = 0; i < numOfFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return UserProfile(
      id: fields[0] as String,
      name: fields[1] as String,
      timeZone: fields[2] as String,
      tonePreference: TonePreference.values[fields[3] as int],
      checkInCadence: CheckInCadence.values[fields[4] as int],
      quietHoursStart: fields[5] as int,
      quietHoursEnd: fields[6] as int,
      useHistory: fields[7] as bool,
      useExplicitMemoryOnly: fields[8] as bool,
      goals: (fields[9] as List).cast<String>(),
      values: (fields[10] as List).cast<String>(),
    );
  }

  @override
  void write(BinaryWriter writer, UserProfile obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.timeZone)
      ..writeByte(3)
      ..write(obj.tonePreference.index)
      ..writeByte(4)
      ..write(obj.checkInCadence.index)
      ..writeByte(5)
      ..write(obj.quietHoursStart)
      ..writeByte(6)
      ..write(obj.quietHoursEnd)
      ..writeByte(7)
      ..write(obj.useHistory)
      ..writeByte(8)
      ..write(obj.useExplicitMemoryOnly)
      ..writeByte(9)
      ..write(obj.goals)
      ..writeByte(10)
      ..write(obj.values);
  }
}
