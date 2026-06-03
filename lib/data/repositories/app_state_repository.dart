import 'package:hive_ce/hive.dart';
import '../models/app_state.dart';
import '../storage/hive_service.dart';

class AppStateRepository {
  Box<AppState> get _box => Hive.box<AppState>(HiveBoxes.appState);

  AppState getState() {
    if (_box.isEmpty) {
      final defaults = AppState.defaults();
      _box.put('state', defaults);
      return defaults;
    }
    return _box.get('state') ?? AppState.defaults();
  }

  Future<void> save(AppState state) async {
    await _box.put('state', state);
  }
}
