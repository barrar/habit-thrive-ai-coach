import 'package:hive_ce/hive.dart';
import '../models/user_profile.dart';
import '../storage/hive_service.dart';

class ProfileRepository {
  Box<UserProfile> get _box => Hive.box<UserProfile>(HiveBoxes.userProfile);

  UserProfile getProfile() {
    if (_box.isEmpty) {
      final defaults = UserProfile.defaults();
      _box.put(defaults.id, defaults);
      return defaults;
    }
    return _box.values.first;
  }

  Future<void> save(UserProfile profile) async {
    await _box.put(profile.id, profile);
  }
}
