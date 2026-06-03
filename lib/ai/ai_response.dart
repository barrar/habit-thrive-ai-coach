import '../data/models/reminder.dart';

class AiResponse {
  AiResponse({
    required this.assistantMessage,
    required this.actions,
    required this.memorySuggestions,
    required this.safety,
    required this.quickReplies,
    required this.errors,
  });

  final String assistantMessage;
  final List<AiAction> actions;
  final List<String> memorySuggestions;
  final AiSafety safety;
  final List<String> quickReplies;
  final List<String> errors;

  bool get hasErrors => errors.isNotEmpty;

  static AiResponse fallback(String message) {
    return AiResponse(
      assistantMessage: message,
      actions: const [],
      memorySuggestions: const [],
      safety: const AiSafety(),
      quickReplies: const [],
      errors: const [],
    );
  }
}

enum AiActionType {
  createReminder,
  updateReminder,
  deleteReminder,
  createCheckIn,
  updateCheckIn,
  noAction,
}

class AiAction {
  AiAction({
    required this.type,
    required this.title,
    required this.description,
    required this.schedule,
    required this.priority,
    required this.requiresUserConfirmation,
    required this.reason,
    this.targetId,
  });

  final AiActionType type;
  final String title;
  final String description;
  final AiSchedule? schedule;
  final int priority;
  final bool requiresUserConfirmation;
  final String reason;
  final String? targetId;

  bool get isReminder =>
      type == AiActionType.createReminder ||
      type == AiActionType.updateReminder ||
      type == AiActionType.deleteReminder;

  bool get isCheckIn =>
      type == AiActionType.createCheckIn ||
      type == AiActionType.updateCheckIn;
}

class AiSchedule {
  AiSchedule.oneTime({required this.at})
      : scheduleType = ScheduleType.oneTime,
        rrule = null,
        timeZone = null;

  AiSchedule.recurring({required this.rrule, required this.timeZone})
      : scheduleType = ScheduleType.recurring,
        at = null;

  final ScheduleType scheduleType;
  final DateTime? at;
  final String? rrule;
  final String? timeZone;
}

class AiSafety {
  const AiSafety({
    this.crisis = false,
    this.selfHarm = false,
    this.medical = false,
    this.violence = false,
  });

  final bool crisis;
  final bool selfHarm;
  final bool medical;
  final bool violence;

  bool get isBlocked => crisis || selfHarm || violence;
}
