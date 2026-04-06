import 'package:hive_flutter/hive_flutter.dart';

class HiveService {
  // 🔥 Singleton instance
  static final HiveService _instance = HiveService._internal();

  factory HiveService() => _instance;

  HiveService._internal();

  // 🔥 Boxes
  late Box _friendsBox;

  /// INIT (call once in main)
  Future<void> init() async {
    await Hive.initFlutter();

    _friendsBox = await Hive.openBox('friendsBox');
  }
  

  void debugPrintAllFriends() {
  final box = Hive.box('friendsBox');

  print("📦 Hive Friends Count: ${box.length}");

  for (var key in box.keys) {
    final value = box.get(key);
    print("🧑 $key => $value");
  }
}

  // ==============================
  // FRIENDS METHODS
  // ==============================

  void cacheFriend(Map<String, dynamic> userMap) {
    final uid = userMap['uid'];
    _friendsBox.put(uid, userMap);
  }

  void cacheFriends(List<Map<String, dynamic>> users) {
    for (var user in users) {
      cacheFriend(user);
    }
  }

  Map<String, dynamic>? getFriend(String uid) {
    final data = _friendsBox.get(uid);
    if (data == null) return null;

    return Map<String, dynamic>.from(data);
  }

  List<Map<String, dynamic>> getFriends(List<String> ids) {
    List<Map<String, dynamic>> friends = [];

    for (var id in ids) {
      final data = _friendsBox.get(id);
      if (data != null) {
        friends.add(Map<String, dynamic>.from(data));
      }
    }

    return friends;
  }

  Future<void> clearFriends() async {
    await _friendsBox.clear();
  }
}