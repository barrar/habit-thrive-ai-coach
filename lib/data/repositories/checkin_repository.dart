import 'package:hive_ce/hive.dart';
import 'package:uuid/uuid.dart';
import '../models/checkin.dart';
import '../storage/hive_service.dart';

class CheckInRepository {
  final _uuid = const Uuid();
  Box<CheckInSchedule> get _box => Hive.box<CheckInSchedule>(HiveBoxes.checkIns);

  List<CheckInSchedule> getAll() {
    final items = _box.values.toList();
    items.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return items;
  }

  Future<void> save(CheckInSchedule checkIn) async {
    await _box.put(checkIn.id, checkIn);
  }

  String newId() => _uuid.v4();
}
