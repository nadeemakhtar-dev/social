import 'package:date_format/date_format.dart';
import 'package:social/enums/enums.dart';
import 'package:social/utlities/Constants.dart';

class MessageModel {
  final String senderUID;
  final String senderName;
  final String senderImage;
  final String contactUID;
  final String message;
  final MessageEnum messageType;
  final DateTime timeSent;
  final String messageID;
  final bool isSeen;
  final String repliedMessage;
  final String repliedTo;
  final MessageEnum repliedMessageType;
  final String repliedMessageID;
  final List<String> reactions;
  final List<String> isSeenBy;
  final List<String> deletedBy;
  final MessageStatus messageStatus;
  final bool isEdited;


  MessageModel({
    required this.senderUID,
    required this.senderName,
    required this.senderImage,
    required this.contactUID,
    required this.message,
    required this.messageType,
    required this.timeSent,
    required this.messageID,
    required this.isSeen,
    required this.repliedMessage,
    required this.repliedTo,
    required this.repliedMessageType,
    required this.repliedMessageID,
    required this.reactions,
    required this.isSeenBy,
    required this.deletedBy,
    required this.messageStatus,
    required this.isEdited
  });

  late final String formattedTime =
      formatDate(timeSent, [hh, ':', nn, ' ', am]);

bool isSeenComputed(String currentUID, {bool isGroup = false}) {
  if (isGroup) {
    if (isSeenBy.isEmpty) return false;

    // if someone other than me has seen
    return isSeenBy.any((uid) => uid != currentUID);
  } else {
    return isSeen;
  }
}

  //to Map

  Map<String,dynamic> toMap(){
    return {
      Constants.senderUID : senderUID,
      Constants.senderName : senderName,
      Constants.senderImage : senderImage,
      Constants.contactUID : contactUID,
      Constants.message : message,
      Constants.messageType : messageType.name,
      Constants.timeSent : timeSent.millisecondsSinceEpoch,
      Constants.messageID : messageID,
      Constants.isSeen : isSeen,
      Constants.repliedMessage : repliedMessage,
      Constants.repliedTo : repliedTo,
      Constants.repliedMessageType : repliedMessageType.name,
      Constants.repliedMessageID : repliedMessageID,
      Constants.reactions : reactions,
      Constants.isSeenBy : isSeenBy,
      Constants.deletedBy : deletedBy,
      Constants.messageStatus : messageStatus.name,
      Constants.isEdited : isEdited

    };
  }

  //from Map

  factory MessageModel.fromMap(Map<String,dynamic> map){

    return MessageModel(
      senderUID: map[Constants.senderUID] ?? '',
      senderName: map[Constants.senderName] ?? '',
      senderImage: map[Constants.senderImage] ?? '',
      contactUID: map[Constants.contactUID] ?? '',
      message: map[Constants.message] ?? '',
      // messageType: map[Constants.messageType].toString().toMessageEnum(),
      messageType: MessageEnum.values.firstWhere(
  (e) => e.name == map[Constants.messageType],
),
      timeSent: DateTime.fromMillisecondsSinceEpoch(map[Constants.timeSent]),
      messageID: map[Constants.messageID] ?? '',
      isSeen: map[Constants.isSeen] ?? false,
      repliedMessage: map[Constants.repliedMessage] ?? '',
      repliedTo: map[Constants.repliedTo] ?? '',
      // repliedMessageType: map[Constants.repliedMessageType].toString().toMessageEnum(),
      repliedMessageType: MessageEnum.values.firstWhere(
  (e) => e.name == map[Constants.repliedMessageType],
),

      repliedMessageID: map[Constants.repliedMessageID] ?? '',
      reactions: List<String>.from(map[Constants.reactions] ?? []),
      isSeenBy : List<String>.from(map[Constants.isSeenBy] ?? []),
      deletedBy : List<String>.from(map[Constants.deletedBy] ?? []),
       messageStatus: map[Constants.messageStatus] == null
        ? MessageStatus.sent
        : MessageStatus.values.firstWhere(
            (e) => e.name == map[Constants.messageStatus],
          ),
          isEdited: map[Constants.isEdited] ?? false
      

      );
  }

  //copy With

  copyWith({
    required String userID
  }) {

    return MessageModel(
      senderUID: senderUID, 
      senderName: senderName, 
      senderImage: senderImage, 
      contactUID: userID, 
      message: message, 
      messageType: messageType, 
      timeSent: timeSent, 
      messageID: messageID, 
      isSeen: isSeen, 
      repliedMessage: repliedMessage, 
      repliedTo: repliedTo, 
      repliedMessageType: repliedMessageType,
      repliedMessageID: repliedMessageID,
      reactions: reactions,
      isSeenBy: isSeenBy,
      deletedBy: deletedBy,
      messageStatus: messageStatus,
      isEdited: isEdited
      );
  }




}