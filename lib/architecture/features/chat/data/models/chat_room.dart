import 'package:isar/isar.dart';

part 'chat_room.g.dart';

@collection
class ChatRoom {
  Id id = Isar.autoIncrement;

  /// unique chat
  @Index(unique: true)
  late String roomID;

  @Index()
late String chatID;

@Index()
late String ownerUID;

  /// last message sender
  late String senderUID;

  /// contact info
  late String contactUID;
  late String contactName;
  late String contactImage;

  /// last message
  late String message;

  /// enum stored as string
  late String messageType;

  /// for chat sorting
  @Index()
  late DateTime timeSent;

  /// firestore parity
  bool isSeen = false;

  /// local only
  int unreadCount = 0;
}