import 'package:hive_ce/hive.dart';
import 'package:uuid/uuid.dart';
import '../models/reminder.dart';
import '../storage/hive_service.dart';

class ReminderRepository {
  final _uuid = const Uuid();
  Box<Reminder> get _box => Hive.box<Reminder>(HiveBoxes.reminders);

  List<Reminder> getAll() {
    final items = _box.values.toList();
    items.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return items;
  }

  Future<void> save(Reminder reminder) async {
    await _box.put(reminder.id, reminder);
  }

  String newId() => _uuid.v4();
}
