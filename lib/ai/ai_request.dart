import '../data/models/memory_item.dart';
import '../data/models/reminder.dart';
import '../data/models/checkin.dart';
import '../data/models/user_profile.dart';
import '../data/models/message.dart';

class AiRequest {
  AiRequest({
    required this.userMessage,
    required this.profile,
    required this.memories,
    required this.reminders,
    required this.checkIns,
    required this.recentMessages,
    required this.timestamp,
  });

  final String userMessage;
  final UserProfile profile;
  final List<MemoryItem> memories;
  final List<Reminder> reminders;
  final List<CheckInSchedule> checkIns;
  final List<Message> recentMessages;
  final DateTime timestamp;
}
