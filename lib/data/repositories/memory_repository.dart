import 'package:hive_ce/hive.dart';
import 'package:uuid/uuid.dart';
import '../models/memory_item.dart';
import '../storage/hive_service.dart';

class MemoryRepository {
  final _uuid = const Uuid();
  Box<MemoryItem> get _box => Hive.box<MemoryItem>(HiveBoxes.memoryItems);

  List<MemoryItem> getAll() {
    final items = _box.values.toList();
    items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return items;
  }

  Future<void> save(MemoryItem item) async {
    await _box.put(item.id, item);
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  String newId() => _uuid.v4();
}
