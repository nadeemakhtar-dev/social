import 'package:isar/isar.dart';
import 'package:social/enums/enums.dart';
import 'package:social/models/message_model.dart';

part 'chat_message.g.dart';

@collection
class ChatMessage {
  
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late String messageID;

  @Index()
  late String chatID;

  late String senderUID;
  late String senderName;
  late String senderImage;
  late String contactUID;

  late String message;

  /// store enum as string
  late String messageType;

  late DateTime timeSent;

  bool isSeen = false;

  late String repliedMessage;
  late String repliedTo;
  late String repliedMessageType;
  late String repliedMessageID;

  List<String> reactions = [];
  List<String> isSeenBy = [];
  List<String> deletedBy = [];

  /// enum stored as string
  String messageStatus = "sent";

  bool isEdited = false;

  /// LOCAL ONLY (not firestore)
  String? localFilePath;
  String? remoteUrl;

 MessageModel toMessageModel() {
  return MessageModel(
    senderUID: senderUID,
    senderName: senderName,
    senderImage: senderImage,
    contactUID: contactUID,
    message: message,
    messageType: messageType.toMessageEnum(),
    timeSent: timeSent,
    messageID: messageID,
    isSeen: isSeen,
    repliedMessage: repliedMessage,

    repliedTo: repliedTo,
    repliedMessageType: repliedMessageType.toMessageEnum(),
    repliedMessageID: repliedMessageID,
    reactions: reactions,
    isSeenBy: isSeenBy,
    deletedBy: deletedBy,
    messageStatus: MessageStatus.values.firstWhere(
      (e) => e.name == messageStatus,
      orElse: () => MessageStatus.sent,   // ⭐ CRASH FIX
    ),
    isEdited: isEdited,
  );
}


}

