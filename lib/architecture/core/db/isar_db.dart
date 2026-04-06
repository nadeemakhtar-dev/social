import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:social/architecture/features/chat/data/models/chat_message.dart';
import 'package:social/architecture/features/chat/data/models/chat_room.dart';
class DB {

  static late Isar isar;

  static Future<void> init() async {
    final dir = await getApplicationDocumentsDirectory();

    isar = await Isar.open(
      [ChatMessageSchema, ChatRoomSchema],
      directory: dir.path,
    );
  }
}