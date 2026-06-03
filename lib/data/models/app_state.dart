import 'package:hive_ce/hive.dart';
import 'hive_type_ids.dart';

class AppState {
  AppState({
    required this.onboardingComplete,
    required this.autoCreateLowRisk,
    required this.chatScrollOffset,
    required this.geminiModel,
  });

  final bool onboardingComplete;
  final bool autoCreateLowRisk;
  final double chatScrollOffset;
  final String geminiModel;

  AppState copyWith({
    bool? onboardingComplete,
    bool? autoCreateLowRisk,
    double? chatScrollOffset,
    String? geminiModel,
  }) {
    return AppState(
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
      autoCreateLowRisk: autoCreateLowRisk ?? this.autoCreateLowRisk,
      chatScrollOffset: chatScrollOffset ?? this.chatScrollOffset,
      geminiModel: geminiModel ?? this.geminiModel,
    );
  }

  static AppState defaults() {
    return AppState(
      onboardingComplete: false,
      autoCreateLowRisk: false,
      chatScrollOffset: 0,
      geminiModel: 'gemini-3-flash-preview',
    );
  }
}

class AppStateAdapter extends TypeAdapter<AppState> {
  @override
  final int typeId = HiveTypeIds.appState;

  @override
  AppState read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (var i = 0; i < numOfFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return AppState(
      onboardingComplete: (fields[0] as bool?) ?? false,
      autoCreateLowRisk: (fields[1] as bool?) ?? false,
      chatScrollOffset: (fields[2] as num?)?.toDouble() ?? 0,
      geminiModel: fields[3] as String? ?? 'gemini-3-flash-preview',
    );
  }

  @override
  void write(BinaryWriter writer, AppState obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.onboardingComplete)
      ..writeByte(1)
      ..write(obj.autoCreateLowRisk)
      ..writeByte(2)
      ..write(obj.chatScrollOffset)
      ..writeByte(3)
      ..write(obj.geminiModel);
  }
}
