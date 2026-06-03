import 'package:hive_ce_flutter/hive_flutter.dart';
import '../models/app_state.dart';
import '../models/checkin.dart';
import '../models/conversation.dart';
import '../models/memory_item.dart';
import '../models/message.dart';
import '../models/reminder.dart';
import '../models/user_profile.dart';

class HiveBoxes {
  static const appState = 'app_state';
  static const userProfile = 'user_profile';
  static const conversations = 'conversations';
  static const messages = 'messages';
  static const reminders = 'reminders';
  static const checkIns = 'checkins';
  static const memoryItems = 'memory_items';
}

class HiveService {
  Future<void> init() async {
    await Hive.initFlutter();
    _registerAdapters();
    await Future.wait([
      Hive.openBox<AppState>(HiveBoxes.appState),
      Hive.openBox<UserProfile>(HiveBoxes.userProfile),
      Hive.openBox<Conversation>(HiveBoxes.conversations),
      Hive.openBox<Message>(HiveBoxes.messages),
      Hive.openBox<Reminder>(HiveBoxes.reminders),
      Hive.openBox<CheckInSchedule>(HiveBoxes.checkIns),
      Hive.openBox<MemoryItem>(HiveBoxes.memoryItems),
    ]);
  }

  void _registerAdapters() {
    if (!Hive.isAdapterRegistered(ConversationAdapter().typeId)) {
      Hive.registerAdapter(ConversationAdapter());
    }
    if (!Hive.isAdapterRegistered(MessageAdapter().typeId)) {
      Hive.registerAdapter(MessageAdapter());
    }
    if (!Hive.isAdapterRegistered(ReminderAdapter().typeId)) {
      Hive.registerAdapter(ReminderAdapter());
    }
    if (!Hive.isAdapterRegistered(CheckInScheduleAdapter().typeId)) {
      Hive.registerAdapter(CheckInScheduleAdapter());
    }
    if (!Hive.isAdapterRegistered(MemoryItemAdapter().typeId)) {
      Hive.registerAdapter(MemoryItemAdapter());
    }
    if (!Hive.isAdapterRegistered(UserProfileAdapter().typeId)) {
      Hive.registerAdapter(UserProfileAdapter());
    }
    if (!Hive.isAdapterRegistered(AppStateAdapter().typeId)) {
      Hive.registerAdapter(AppStateAdapter());
    }
  }
}
