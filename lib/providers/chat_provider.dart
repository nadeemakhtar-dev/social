import 'dart:async';
import 'dart:io';

import 'package:audio_session/audio_session.dart';
import 'package:audioplayers/audioplayers.dart' hide AVAudioSessionCategory;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:social/enums/enums.dart';
import 'package:social/models/last_message_model.dart';
import 'package:social/models/message_model.dart';
import 'package:social/models/message_reply_model.dart';
import 'package:social/models/user_model.dart';
import 'package:social/utlities/Constants.dart';
import 'package:social/utlities/global_methods.dart';
import 'package:uuid/uuid.dart';

class ChatProvider extends ChangeNotifier {

  bool _isLoading = false;

  MessageReplyModel? _messageReplyModel;

  bool get isLoading => _isLoading;

  MessageReplyModel? get messageReplyModel => _messageReplyModel;

  MessageModel? _editingMessage;

  MessageModel? get editingMessage => _editingMessage;

  List<MessageModel> _messages = [];
List<MessageModel> get messages => _messages;

bool _isChatLoading = false;
bool get isChatLoading => _isChatLoading;

final Map<String, String> _lastMessageMap = {};

 late final AudioPlayer notificationPlayer;


DocumentSnapshot? _lastDocument;
bool _hasMore = true;
bool _isFetchingMore = false;

bool get isFetchingMore => _isFetchingMore;

// int _lastPlayedTimestamp = 0;


 bool _audioInitialized = false;

 bool _isFirstSnapshot = true;
int _lastPlayedTimestamp = 0;



StreamSubscription? _messageSub;


Future<void> initAudioSession() async {
  if (_audioInitialized) return; // 👈 IMPORTANT (prevent re-init)

  final session = await AudioSession.instance;

  await session.configure(
    AudioSessionConfiguration(
      avAudioSessionCategory: AVAudioSessionCategory.ambient,
      avAudioSessionCategoryOptions:
          AVAudioSessionCategoryOptions.mixWithOthers,

      androidAudioAttributes: const AndroidAudioAttributes(
        contentType: AndroidAudioContentType.sonification,
        usage: AndroidAudioUsage.notification,
      ),

      androidAudioFocusGainType:
          AndroidAudioFocusGainType.gainTransientMayDuck,

      androidWillPauseWhenDucked: false,
    ),
  );

   // 👇 ADD THIS (IMPORTANT)
  notificationPlayer = AudioPlayer();
  await notificationPlayer.setPlayerMode(PlayerMode.lowLatency);


  _audioInitialized = true;
}



Future<void> sendLocationMessage({
  required UserModel sender,
  required String contactUID,
  required String contactName,
  required String contactImage,
  required String groupID,
  required Function onSuccess,
  required Function(String) onError,
}) async {
  try {
    final pos = await Geolocator.getCurrentPosition();

    // final location = "${pos.latitude},${pos.longitude}";
    final location = "Location";

    await sendTextMessage(
      sender: sender,
      contactUID: contactUID,
      contactName: contactName,
      contactImage: contactImage,
      message: location,
      messageType: MessageEnum.location, // 👈 KEY
      groupID: groupID,
      onSuccess: onSuccess,
      onError: onError,
    );
  } catch (e) {
    onError(e.toString());
  }
}



void setEditingMessage(MessageModel? message) {
  _editingMessage = message;
  _messageReplyModel = null; // 🔥 VERY IMPORTANT
  notifyListeners();
}
  void setLoading(bool value){

    _isLoading = value;
    notifyListeners();
  }

  void setMessageReplyModel(MessageReplyModel? messageReply){
    _messageReplyModel = messageReply;
    notifyListeners();

  }

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _firebaseStorage = FirebaseStorage.instance;


@override
void dispose() {
  _messageSub?.cancel();
  notificationPlayer.dispose();
  super.dispose();
}


void stopListeningMessages() {
  debugPrint("🛑 stopListeningMessages CALLED");
  _messageSub?.cancel();
  _messageSub = null;
  _messages = [];
  debugPrint("🔄 notifyListeners CALLED");
  _isChatLoading = false;
  // notifyListeners(); ❌ REMOVE THIS
}
  //send Text Message to firestore

void listenMessages({
  required String userID,
  required String contactUID,
  required String groupID,
}) {
  debugPrint("🎧 listenMessages CALLED");
  debugPrint("👤 userID: $userID | contactUID: $contactUID | groupID: $groupID");

  _messageSub?.cancel();

  debugPrint("🧹 Old subscription cancelled");


  final startTime = DateTime.now();

  _messageSub = getMessagesStream(
    userID: userID,
    contactUID: contactUID,
    isGroup: groupID,
  ).listen((newList) {
    final endTime = DateTime.now();

    debugPrint("📩 Messages RECEIVED");
    debugPrint("📊 Count: ${newList.length}");
    debugPrint("⏱ Delay: ${endTime.difference(startTime).inMilliseconds} ms");

    _messages = newList;
    _isChatLoading = false;

    debugPrint("✅ Chat loading END");

    debugPrint("🔄 notifyListeners CALLED");

    notifyListeners();
  });
}


  Future<void> sendTextMessage({
    required UserModel sender,
    required String contactUID,
    required String contactName,
    required String contactImage,
    required String message,
    required MessageEnum messageType,
    required String groupID,
    required Function onSuccess,
    required Function(String) onError,
  }) async {
    //set loading to true
    setLoading(true);
    try {
      var messageID = const Uuid().v4();

      

      //1. check if its a message reply and add the replied message to the message

      String repliedMessage = _messageReplyModel?.message ?? '';
      String repliedTo = _messageReplyModel == null ? '' : _messageReplyModel!.isMe ? 'You' : _messageReplyModel!.senderName;
      MessageEnum repliedMessageType = _messageReplyModel?.messageType ?? MessageEnum.text;

      String repliedMessageID = _messageReplyModel?.messageID ?? '';

      //2. update/set the message model

      debugPrint("🚀 ChatProvider.sendTextMessage()");
debugPrint("📝 message: $message");
debugPrint("🏷 messageType: $messageType");



      final messageModel = MessageModel(
        senderUID: sender.uid,
        senderName: sender.name,
        senderImage: sender.image,
        contactUID: contactUID,
        message: message,
        messageType: messageType,
        timeSent: DateTime.now(),
        messageID: messageID,
        isSeen: false,
        repliedMessage: repliedMessage,
        repliedTo: repliedTo,
        repliedMessageType: repliedMessageType,
        repliedMessageID: repliedMessageID,
        reactions: [],
        isSeenBy: [sender.uid],
        deletedBy: [],
        messageStatus: MessageStatus.sending,
        isEdited: false
        
        );

debugPrint("📦 MessageModel CREATED");
debugPrint("🆔 id: $messageID");
debugPrint("🏷 type in model: ${messageModel.messageType}");

      //3. check if its a group message and send to group else send to contact

      if(groupID.isNotEmpty){
        
        //handle group message
final map = messageModel.toMap();

debugPrint("🔥 SAVING TO FIRESTORE");
debugPrint("📦 map: $map");

        await _firestore
        .collection(Constants.groupsCollection)
        .doc(groupID)
        .collection(Constants.messagesCollection)
        .doc(messageID)
        .set(messageModel.toMap());

        await _firestore
    .collection(Constants.groupsCollection)
    .doc(groupID)
    .collection(Constants.messagesCollection)
    .doc(messageID)
    .update({
  Constants.messageStatus: MessageStatus.sent.name
});

        //update the last message for the group

        await _firestore
        .collection(Constants.groupsCollection)
        .doc(groupID)
        .update({
          Constants.lastMessage: message,
          Constants.timeSent : DateTime.now().millisecondsSinceEpoch,
          Constants.senderUID : sender.uid,
          Constants.messageType : messageType.name
        });

        //set loading to false
        setLoading(false);
        onSuccess();

        //set message reply back to null

        setMessageReplyModel(null);

      }else {

        //handle contact message

      await  handleContactMessage(
          messageModel : messageModel,
          contactUID: contactUID,
          contactName : contactName,
          contactImage : contactImage,
          onSuccess : onSuccess,
          onError : onError
        );

        //set message reply model to null

        setMessageReplyModel(null);

      }
      
    
    } catch(e){
       //set loading to false

        setLoading(false);
      print(e);
    }

  }

  Future<void> batchSeen({
  required String uid,
  required String contactUID,
  required List<String> messageIDs,
}) async {
  final batch = _firestore.batch();

  for (final id in messageIDs) {
    final ref1 = _firestore
        .collection(Constants.usersCollection)
        .doc(uid)
        .collection(Constants.chatsCollection)
        .doc(contactUID)
        .collection(Constants.messagesCollection)
        .doc(id);

    final ref2 = _firestore
        .collection(Constants.usersCollection)
        .doc(contactUID)
        .collection(Constants.chatsCollection)
        .doc(uid)
        .collection(Constants.messagesCollection)
        .doc(id);

    batch.update(ref1, {Constants.isSeen: true});
    batch.update(ref2, {Constants.isSeen: true});
  }

  await batch.commit();
}


Future<void> editMessage({
  required String currentUID,
  required String contactUID,
  required String newMessage,
  required MessageModel oldMessage,
  required String groupID,
}) async {
  try {
    debugPrint("✏️ EDIT START -> ${oldMessage.messageID}");

    /// allow text + sticker
    if (oldMessage.messageType != MessageEnum.text &&
        oldMessage.messageType != MessageEnum.textSticker) {
      debugPrint("⛔ Not editable type");
      return;
    }

    if (newMessage.trim().isEmpty) {
      debugPrint("⛔ Empty message");
      return;
    }

    // final diff = DateTime.now().difference(oldMessage.timeSent!);
    // if (diff.inMinutes > 15) {
    //   debugPrint("⛔ Edit time expired");
    //   return;
    // }

//     if (diff.inMinutes > 15) {
//   debugPrint("⛔ Edit time expired");

//   throw Exception("You can only edit messages within 15 minutes");
// }

    if (groupID.isNotEmpty) {
      final ref = _firestore
          .collection(Constants.groupsCollection)
          .doc(groupID)
          .collection(Constants.messagesCollection)
          .doc(oldMessage.messageID);

      await ref.update({
        Constants.message: newMessage,
        "isEdited": true,
      });

    } else {
      final senderRef = _firestore
          .collection(Constants.usersCollection)
          .doc(oldMessage.senderUID)
          .collection(Constants.chatsCollection)
          .doc(contactUID)
          .collection(Constants.messagesCollection)
          .doc(oldMessage.messageID);

      final receiverRef = _firestore
          .collection(Constants.usersCollection)
          .doc(contactUID)
          .collection(Constants.chatsCollection)
          .doc(oldMessage.senderUID)
          .collection(Constants.messagesCollection)
          .doc(oldMessage.messageID);

      await senderRef.update({
        Constants.message: newMessage,
        "isEdited": true,
      });

      await receiverRef.update({
        Constants.message: newMessage,
        "isEdited": true,
      });

      /// update last message safely
      final senderChatDoc = _firestore
          .collection(Constants.usersCollection)
          .doc(oldMessage.senderUID)
          .collection(Constants.chatsCollection)
          .doc(contactUID);

      if ((await senderChatDoc.get()).exists) {
        await senderChatDoc.update({
          Constants.message: newMessage,
        });

        await _firestore
            .collection(Constants.usersCollection)
            .doc(contactUID)
            .collection(Constants.chatsCollection)
            .doc(oldMessage.senderUID)
            .update({
          Constants.message: newMessage,
        });
      }
    }

    debugPrint("✅ EDIT SUCCESS");

  } catch (e) {
    debugPrint("❌ EDIT ERROR -> $e");
  }
}


Future<File> saveMediaToExternal(File file, String type) async {
  final baseDir = Directory('/storage/emulated/0/social/Media/$type');

  if (!await baseDir.exists()) {
    await baseDir.create(recursive: true);
  }

  final fileName = DateTime.now().millisecondsSinceEpoch.toString();

  final newPath = "${baseDir.path}/$fileName${file.path.split('.').last}";

  return await file.copy(newPath);
}

Future<void> deleteMediaFile(String path) async {
  try {
    final file = File(path);

    if (await file.exists()) {
      await file.delete();
      debugPrint("🗑️ Media deleted: $path");
    }
  } catch (e) {
    debugPrint("❌ Media delete error: $e");
  }
}

// Future<void> editMessage({
//   required String currentUID,
//   required String contactUID,
//   required String newMessage,
//   required MessageModel oldMessage,
//   required String groupID,
// }) async {
//   try {

//     /// 🚫 prevent editing non text
//     // if (oldMessage.messageType != MessageEnum.text) return;
//     if (oldMessage.messageType != MessageEnum.text &&
//     oldMessage.messageType != MessageEnum.textSticker) return;

//     /// 🚫 prevent empty edit
//     if (newMessage.trim().isEmpty) return;

//     /// 🚫 prevent editing after 15 minutes (optional)
//     final diff = DateTime.now().difference(oldMessage.timeSent!);
//     // if (diff.inMinutes > 15) return;
//     if (diff.inMinutes > 15) {
//   debugPrint("⛔ Edit blocked: time limit exceeded");
//   return;
// }

//     if (groupID.isNotEmpty) {

//       final ref = _firestore
//           .collection(Constants.groupsCollection)
//           .doc(groupID)
//           .collection(Constants.messagesCollection)
//           .doc(oldMessage.messageID);

//       await ref.update({
//         Constants.message: newMessage,
//         "isEdited": true,
//       });

//     } else {

//       final senderRef = _firestore
//           .collection(Constants.usersCollection)
//           .doc(oldMessage.senderUID)
//           .collection(Constants.chatsCollection)
//           .doc(contactUID)
//           .collection(Constants.messagesCollection)
//           .doc(oldMessage.messageID);

//       final receiverRef = _firestore
//           .collection(Constants.usersCollection)
//           .doc(contactUID)
//           .collection(Constants.chatsCollection)
//           .doc(oldMessage.senderUID)
//           .collection(Constants.messagesCollection)
//           .doc(oldMessage.messageID);

//       await senderRef.update({
//         Constants.message: newMessage,
//         "isEdited": true,
//       });

//       await receiverRef.update({
//         Constants.message: newMessage,
//         "isEdited": true,
//       });

//       /// ⭐ UPDATE LAST MESSAGE IF THIS WAS LAST
//       final senderChatDoc = _firestore
//           .collection(Constants.usersCollection)
//           .doc(oldMessage.senderUID)
//           .collection(Constants.chatsCollection)
//           .doc(contactUID);

//       final chatData = await senderChatDoc.get();

//       // if (chatData.exists &&
//       //     chatData.data()![Constants.message] == oldMessage.message) {

//       //   await senderChatDoc.update({
//       //     Constants.message: newMessage,
//       //   });

//       //   await _firestore
//       //       .collection(Constants.usersCollection)
//       //       .doc(contactUID)
//       //       .collection(Constants.chatsCollection)
//       //       .doc(oldMessage.senderUID)
//       //       .update({
//       //     Constants.message: newMessage,
//       //   });
//       // }

//       if (chatData.exists) {
//   await senderChatDoc.update({
//     Constants.message: newMessage,
//   });

//   await _firestore
//       .collection(Constants.usersCollection)
//       .doc(contactUID)
//       .collection(Constants.chatsCollection)
//       .doc(oldMessage.senderUID)
//       .update({
//     Constants.message: newMessage,
//   });
// }
//     }

//     // setEditingMessage(null);

//   } catch (e) {
//     print("EDIT ERROR -> $e");
//   }
// }

Future<void> deleteMessage({
  required String currentUID,
  required String contactUID,
  required MessageModel message,
  required bool deleteForEveryone,
}) async {

  try {

    print("DELETE START");

    setLoading(true);

    /// ⭐ TRUE sender UID
    final senderUID = message.senderUID;

    /// ⭐ receiver UID
    final receiverUID =
        senderUID == currentUID ? contactUID : currentUID;

    final senderPath = _firestore
        .collection(Constants.usersCollection)
        .doc(senderUID)
        .collection(Constants.chatsCollection)
        .doc(receiverUID)
        .collection(Constants.messagesCollection)
        .doc(message.messageID);

    final receiverPath = _firestore
        .collection(Constants.usersCollection)
        .doc(receiverUID)
        .collection(Constants.chatsCollection)
        .doc(senderUID)
        .collection(Constants.messagesCollection)
        .doc(message.messageID);

    if (deleteForEveryone) {

      print("Deleting sender doc");

      await senderPath.delete();

      print("Deleting receiver doc");

      await receiverPath.delete();

    } else {

      print("Delete only for me");

      final myPath = _firestore
          .collection(Constants.usersCollection)
          .doc(currentUID)
          .collection(Constants.chatsCollection)
          .doc(contactUID)
          .collection(Constants.messagesCollection)
          .doc(message.messageID);

      await myPath.delete();
    }

    await _updateLastMessageAfterDelete(
      currentUID: currentUID,
      contactUID: contactUID,
    );

    print("DELETE SUCCESS");

    setLoading(false);

  } catch (e, stack) {

    print("DELETE ERROR $e");
    print(stack);

    setLoading(false);
  }
}

Future<void> _updateLastMessageAfterDelete({
  required String currentUID,
  required String contactUID,
}) async {

  print("Updating last message after delete");

  final senderChatDoc = _firestore
      .collection(Constants.usersCollection)
      .doc(currentUID)
      .collection(Constants.chatsCollection)
      .doc(contactUID);

  final receiverChatDoc = _firestore
      .collection(Constants.usersCollection)
      .doc(contactUID)
      .collection(Constants.chatsCollection)
      .doc(currentUID);

  /// Get latest remaining message
  final snapshot = await _firestore
      .collection(Constants.usersCollection)
      .doc(currentUID)
      .collection(Constants.chatsCollection)
      .doc(contactUID)
      .collection(Constants.messagesCollection)
      .orderBy(Constants.timeSent, descending: true)
      .limit(1)
      .get();

  /// If no messages left -> remove chat completely
  if (snapshot.docs.isEmpty) {

    print("No messages remaining -> deleting chat");

    await senderChatDoc.delete();
    await receiverChatDoc.delete();


    return;
  }

  final message =
      MessageModel.fromMap(snapshot.docs.first.data());

  /// 🔥 GET EXISTING CHAT DATA
  final senderChatSnapshot = await senderChatDoc.get();
  final receiverChatSnapshot = await receiverChatDoc.get();

  final senderOld =
      LastMessageModel.fromMap(senderChatSnapshot.data()!);

  final receiverOld =
      LastMessageModel.fromMap(receiverChatSnapshot.data()!);

  /// UPDATE ONLY MESSAGE DATA
  final senderUpdated = LastMessageModel(
    senderUID: message.senderUID,
    contactUID: senderOld.contactUID,
    contactName: senderOld.contactName,
    contactImage: senderOld.contactImage,
    message: message.message,
    messageType: message.messageType,
    timeSent: message.timeSent!,
    isSeen: message.isSeen,
  );

  final receiverUpdated = LastMessageModel(
    senderUID: message.senderUID,
    contactUID: receiverOld.contactUID,
    contactName: receiverOld.contactName,
    contactImage: receiverOld.contactImage,
    message: message.message,
    messageType: message.messageType,
    timeSent: message.timeSent!,
    isSeen: message.isSeen,
  );

  await senderChatDoc.set(senderUpdated.toMap());

  await receiverChatDoc.set(receiverUpdated.toMap());

  print("Last message updated successfully.");
}

  //send reactions to message
Future<void> sendReactionsToMessage({
  required String senderUID,
  required String contactUID,
  required String messageID,
  required String reaction,
  required bool groupID,
}) async {

  setLoading(true);

  try {

    String reactionToAdd = "$senderUID=$reaction";

    if (groupID) {

      /// GROUP MESSAGE

      final messageData = await _firestore
          .collection(Constants.groupsCollection)
          .doc(contactUID)
          .collection(Constants.messagesCollection)
          .doc(messageID)
          .get();

      final message = MessageModel.fromMap(messageData.data()!);

      final uids = message.reactions.map((e) => e.split("=")[0]).toList();

      if (uids.contains(senderUID)) {

        final index = uids.indexOf(senderUID);

        message.reactions[index] = reactionToAdd;

      } else {

        message.reactions.add(reactionToAdd);

      }

      await _firestore
          .collection(Constants.groupsCollection)
          .doc(contactUID)
          .collection(Constants.messagesCollection)
          .doc(messageID)
          .update({
        Constants.reactions: message.reactions
      });

    } else {

      /// PRIVATE CHAT

      final senderMessageRef = _firestore
          .collection(Constants.usersCollection)
          .doc(senderUID)
          .collection(Constants.chatsCollection)
          .doc(contactUID)
          .collection(Constants.messagesCollection)
          .doc(messageID);

      final receiverMessageRef = _firestore
          .collection(Constants.usersCollection)
          .doc(contactUID)
          .collection(Constants.chatsCollection)
          .doc(senderUID)
          .collection(Constants.messagesCollection)
          .doc(messageID);

      final messageData = await senderMessageRef.get();

      final message = MessageModel.fromMap(messageData.data()!);

      final uids = message.reactions.map((e) => e.split("=")[0]).toList();

      if (uids.contains(senderUID)) {

        final index = uids.indexOf(senderUID);

        message.reactions[index] = reactionToAdd;

      } else {

        message.reactions.add(reactionToAdd);

      }

      /// UPDATE BOTH USERS
      await senderMessageRef.update({
        Constants.reactions: message.reactions
      });

      await receiverMessageRef.update({
        Constants.reactions: message.reactions
      });
    }

    setLoading(false);

  } catch (e) {

    print("REACTION ERROR -> $e");

    setLoading(false);
  }
}

Future<void> handleContactMessage({
  required MessageModel messageModel,
  required String contactUID,
  required String contactName,
  required String contactImage,
  required Function onSuccess,
  required Function(String) onError,
}) async {
  try {
    /// 🔹 receiver copy of message
    final contactMessageModel = messageModel.copyWith(
      userID: messageModel.senderUID,
    );

    /// 🔹 sender last message (already seen)
    final senderLastMessage = LastMessageModel(
      senderUID: messageModel.senderUID,
      contactUID: contactUID,
      contactName: contactName,
      contactImage: contactImage,
      message: messageModel.message,
      messageType: messageModel.messageType,
      timeSent: messageModel.timeSent,
      isSeen: true,
    );

    /// 🔹 receiver last message (not seen)
    final contactLastMessage = senderLastMessage
        .copyWith(
          contactUID: messageModel.senderUID,
          contactName: messageModel.senderName,
          contactImage: messageModel.senderImage,
        )
        .copyWithSeenStatus(false);

    /// 🔥 ALL WRITES IN PARALLEL (NO DELAY)
    await Future.wait([
      /// 1. sender message
      _firestore
          .collection(Constants.usersCollection)
          .doc(messageModel.senderUID)
          .collection(Constants.chatsCollection)
          .doc(contactUID)
          .collection(Constants.messagesCollection)
          .doc(messageModel.messageID)
          .set(messageModel.toMap()),

      /// 2. receiver message
      _firestore
          .collection(Constants.usersCollection)
          .doc(contactUID)
          .collection(Constants.chatsCollection)
          .doc(messageModel.senderUID)
          .collection(Constants.messagesCollection)
          .doc(messageModel.messageID)
          .set(contactMessageModel.toMap()),

      /// 3. sender last message (🔥 instant chat list update)
      _firestore
          .collection(Constants.usersCollection)
          .doc(messageModel.senderUID)
          .collection(Constants.chatsCollection)
          .doc(contactUID)
          .set(senderLastMessage.toMap()),

      /// 4. receiver last message
      _firestore
          .collection(Constants.usersCollection)
          .doc(contactUID)
          .collection(Constants.chatsCollection)
          .doc(messageModel.senderUID)
          .set(contactLastMessage.toMap()),
    ]);

    /// 🔹 OPTIONAL: update message status (non-blocking)
    unawaited(
      Future.wait([
        _firestore
            .collection(Constants.usersCollection)
            .doc(messageModel.senderUID)
            .collection(Constants.chatsCollection)
            .doc(contactUID)
            .collection(Constants.messagesCollection)
            .doc(messageModel.messageID)
            .update({
          Constants.messageStatus: MessageStatus.sent.name,
        }),

        _firestore
            .collection(Constants.usersCollection)
            .doc(contactUID)
            .collection(Constants.chatsCollection)
            .doc(messageModel.senderUID)
            .collection(Constants.messagesCollection)
            .doc(messageModel.messageID)
            .update({
          Constants.messageStatus: MessageStatus.sent.name,
        }),
      ]),
    );

    setLoading(false);
    onSuccess();
  } on FirebaseException catch (e) {
    setLoading(false);
    onError(e.message ?? e.toString());
  } catch (e) {
    setLoading(false);
    onError(e.toString());
  }
}
  
//   Future<void> handleContactMessage({
//     required MessageModel messageModel,
//      required String contactUID,
//       required String contactName,
//        required String contactImage,
//         required Function onSuccess,
//          required Function(String p1) onError}) async{

//           try {

//             //0. contact messageModel
//       final contactMessageModel = messageModel.copyWith(
//         userID: messageModel.senderUID
//         );


//             // 1. initialise last message for the sender (they sent it, so they've seen it)
//             final senderLastMessage = LastMessageModel(
//               senderUID: messageModel.senderUID, 
//               contactUID:  contactUID, 
//               contactName: contactName, 
//               contactImage: contactImage, 
//               message: messageModel.message, 
//               messageType: messageModel.messageType, 
//               timeSent: messageModel.timeSent, 
//               isSeen: true // <-- Sender has seen their own message
//               );

//           // 2. initialise the last message for the contact (they haven't seen it yet)
//           final contactLastMessage = senderLastMessage.copyWith(
//             contactUID: messageModel.senderUID, 
//             contactName: messageModel.senderName, 
//             contactImage: messageModel.senderImage, 
//             ).copyWithSeenStatus(false); // <-- Receiver has NOT seen it
//              //3. send message to sender firestore location
//             await 
//               _firestore
//               .collection(Constants.usersCollection)
//               .doc(messageModel.senderUID)
//               .collection(Constants.chatsCollection)
//               .doc(contactUID)
//               .collection(Constants.messagesCollection)
//               .doc(messageModel.messageID)
//                .set(messageModel.toMap());

//              //4. send message to contact firestore location
             
//                 _firestore
//                 .collection(Constants.usersCollection)
//                 .doc(contactUID)
//                 .collection(Constants.chatsCollection)
//                 .doc(messageModel.senderUID)
//                 .collection(Constants.messagesCollection)
//                 .doc(messageModel.messageID)
//                 .set(contactMessageModel.toMap());

//                 // update message status to sent (sender copy)
// await _firestore
//     .collection(Constants.usersCollection)
//     .doc(messageModel.senderUID)
//     .collection(Constants.chatsCollection)
//     .doc(contactUID)
//     .collection(Constants.messagesCollection)
//     .doc(messageModel.messageID)
//     .update({
//   Constants.messageStatus: MessageStatus.sent.name
// });

// // update message status to sent (receiver copy)
// await _firestore
//     .collection(Constants.usersCollection)
//     .doc(contactUID)
//     .collection(Constants.chatsCollection)
//     .doc(messageModel.senderUID)
//     .collection(Constants.messagesCollection)
//     .doc(messageModel.messageID)
//     .update({
//   Constants.messageStatus: MessageStatus.sent.name
// });

//             //5. send the last message to sender firestore location
//                   _firestore
//                   .collection(Constants.usersCollection)
//                   .doc(messageModel.senderUID)
//                   .collection(Constants.chatsCollection)
//                   .doc(contactUID)
//                   .set(senderLastMessage.toMap());

//             //6. send the last message to contact firestore location
                  
//                     _firestore
//                     .collection(Constants.usersCollection)
//                     .doc(contactUID)
//                     .collection(Constants.chatsCollection)
//                     .doc(messageModel.senderUID)
//                     .set(contactLastMessage.toMap());

//           //7. call onSuccess
//           //set loading to false
//           setLoading(false);
//           onSuccess();

//           } on FirebaseException catch (e) {
//             //set loading to false
//           setLoading(false);

//             onError(e.message ?? e.toString());
//           }
//            catch(e){
//             //set loading to false
//           setLoading(false);
//             onError(e.toString());
//           }

//          }

  //set message as seen
//   Future<void> setMessageAsSeen({
//   required String userID,
//   required String contactUID,
//   required String messageID,
//   required String groupID
// }) async {

//   try {

//     if (groupID.isNotEmpty) return;

//     /// 1️⃣ update message document
//     await _firestore
//         .collection(Constants.usersCollection)
//         .doc(userID)
//         .collection(Constants.chatsCollection)
//         .doc(contactUID)
//         .collection(Constants.messagesCollection)
//         .doc(messageID)
//         .update({
//       Constants.isSeen: true
//     });

//     /// 2️⃣ update chat list for current user
//     await _firestore
//         .collection(Constants.usersCollection)
//         .doc(userID)
//         .collection(Constants.chatsCollection)
//         .doc(contactUID)
//         .update({
//       Constants.isSeen: true
//     });

//     /// 3️⃣ update chat list for sender (blue tick)
//     await _firestore
//         .collection(Constants.usersCollection)
//         .doc(contactUID)
//         .collection(Constants.chatsCollection)
//         .doc(userID)
//         .update({
//       Constants.isSeen: true
//     });

//   } catch (e) {
//     print("SEEN ERROR -> $e");
//   }
// }


         //get chatList Stream

        //  Stream<List<LastMessageModel>> getCHatsListStream(String userID){
        //   return _firestore
        //   .collection(Constants.usersCollection)
        //   .doc(userID)
        //   .collection(Constants.chatsCollection)
        //   .orderBy(Constants.timeSent,descending: true)
        //   .snapshots()
        //   .map((snapshot) {
        //     return snapshot.docs.map((doc){
        //       return LastMessageModel.fromMap(doc.data());
        //     }).toList();
        //   });
        //  }

 Stream<List<LastMessageModel>> getCHatsListStream(String userID) {
  return _firestore
      .collection(Constants.usersCollection)
      .doc(userID)
      .collection(Constants.chatsCollection)
      .orderBy(Constants.timeSent, descending: true)
      .snapshots()
      .map((snapshot) {
        
        // ✅ 1. Ignore first load (prevents restart spam)
        if (_isFirstSnapshot) {
          _isFirstSnapshot = false;

          return snapshot.docs.map((doc) {
            final data = doc.data();
            final timestamp = data[Constants.timeSent];

            // ✅ update last timestamp silently
            if (timestamp != null && timestamp > _lastPlayedTimestamp) {
              _lastPlayedTimestamp = timestamp;
            }

            return LastMessageModel.fromMap(data);
          }).toList();
        }

        // ✅ 2. Normal updates
        final chats = snapshot.docs.map((doc) {
          final data = doc.data();

          final chatId = doc.id;
          final message = data[Constants.message];
          final senderUID = data[Constants.senderUID];
          final timestamp = data[Constants.timeSent];

          final uniqueKey = "$message-$timestamp";

          final isNewMessage = _lastMessageMap[chatId] != uniqueKey;
          final isIncoming = senderUID != userID;
          final isNewerThanLastPlayed =
              timestamp != null && timestamp > _lastPlayedTimestamp;

          if (isNewMessage) {
            _lastMessageMap[chatId] = uniqueKey;

            if (isIncoming && isNewerThanLastPlayed) {
              playNotification();

              // ✅ update global timestamp
              _lastPlayedTimestamp = timestamp;
            }
          }

          return LastMessageModel.fromMap(data);
        }).toList();

        return chats;
      });
}

Future<void> playNotification() async {
  try {
    await notificationPlayer.play(
      AssetSource("sounds/notification_tone.mp3"),
      volume: 1.0,
    );
  } catch (e) {
    debugPrint("Notification sound error: $e");
  }
}

Stream<List<MessageModel>> getMessagesStream({
  required String userID,
  required String contactUID,
  required String isGroup,
}) {
  if (isGroup.isNotEmpty) {
    return _firestore
        .collection(Constants.groupsCollection)
        .doc(contactUID)
        .collection(Constants.messagesCollection)
        .orderBy(Constants.timeSent, descending: false)
        .snapshots()
        .map((snapshot) {
          
          debugPrint("🔥 Firestore snapshot received (GROUP)");
          debugPrint("📦 Docs count: ${snapshot.docs.length}");

          return snapshot.docs.map((doc) {
            final data = doc.data();

            /// 🔥 STEP 1: RAW FIRESTORE DATA
            debugPrint("📥 RAW FIRESTORE DATA:");
            debugPrint("$data");

            /// 🔥 STEP 2: PARSE MODEL
            final msg = MessageModel.fromMap(data);

            /// 🔥 STEP 3: AFTER PARSING
            debugPrint("📦 AFTER fromMap:");
            debugPrint("🆔 id: ${msg.messageID}");
            debugPrint("📝 message: ${msg.message}");
            debugPrint("🏷 type: ${msg.messageType}");

            return msg;
          }).toList();
        });
  } else {
    return _firestore
        .collection(Constants.usersCollection)
        .doc(userID)
        .collection(Constants.chatsCollection)
        .doc(contactUID)
        .collection(Constants.messagesCollection)
        .orderBy(Constants.timeSent, descending: false)
        .snapshots()
        .map((snapshot) {

          // debugPrint("🔥 Firestore snapshot received (PRIVATE)");
          // debugPrint("📦 Docs count: ${snapshot.docs.length}");

          return snapshot.docs.map((doc) {
            final data = doc.data();

            /// 🔥 STEP 1: RAW FIRESTORE DATA
            // debugPrint("📥 RAW FIRESTORE DATA:");
            // debugPrint("$data");

            /// 🔥 STEP 2: PARSE MODEL
            final msg = MessageModel.fromMap(data);

            /// 🔥 STEP 3: AFTER PARSING
            // debugPrint("📦 AFTER fromMap:");
            // debugPrint("🆔 id: ${msg.messageID}");
            // debugPrint("📝 message: ${msg.message}");
            // debugPrint("🏷 type: ${msg.messageType}");

            return msg;
          }).toList();
        });
  }
}

         //stream messages from chat collection 
//          Stream<List<MessageModel>> getMessagesStream({
//   required String userID,
//   required String contactUID,
//   required String isGroup,
// }) {

//   if (isGroup.isNotEmpty) {
//     return _firestore
//         .collection(Constants.groupsCollection)
//         .doc(contactUID)
//         .collection(Constants.messagesCollection)
//         .orderBy(Constants.timeSent, descending: false)
//         .snapshots()
//         .map((snapshot) {
//            debugPrint("🔥 Firestore snapshot received");
//   debugPrint("📦 Docs count: ${snapshot.docs.length}");

//       return snapshot.docs
//           .map((doc) => MessageModel.fromMap(doc.data()))
//           .toList();
//     });
//   } else {
//     return _firestore
//         .collection(Constants.usersCollection)
//         .doc(userID)
//         .collection(Constants.chatsCollection)
//         .doc(contactUID)
//         .collection(Constants.messagesCollection)
//         .orderBy(Constants.timeSent, descending: false)
//         .snapshots()
//         .map((snapshot) {
//       return snapshot.docs
//           .map((doc) => MessageModel.fromMap(doc.data()))
//           .toList();
//     });
//   }
// }
//send file message

         Future<void> sendFileMessage({
  required UserModel sender,
  required String contactUID,
  required String contactName,
  required String contactImage,
  required File file,
  required MessageEnum messageType,
  required String groupID,
  required Function onSuccess,
  required Function(String) onError,
}) async {

  setLoading(true);

  try {

    var messageID = const Uuid().v4();

    String repliedMessage = _messageReplyModel?.message ?? '';
    String repliedTo = _messageReplyModel == null
        ? ''
        : _messageReplyModel!.isMe
            ? 'You'
            : _messageReplyModel!.senderName;

    MessageEnum repliedMessageType =
        _messageReplyModel?.messageType ?? MessageEnum.text;

        String repliedMessageID = _messageReplyModel?.messageID ?? '';




    /// 1️⃣ CREATE MESSAGE WITH LOCAL PATH
    MessageModel messageModel = MessageModel(
      senderUID: sender.uid,
      senderName: sender.name,
      senderImage: sender.image,
      contactUID: contactUID,
      message: file.path, // 👈 local preview
      messageType: messageType,
      timeSent: DateTime.now(),
      messageID: messageID,
      isSeen: false,
      repliedMessage: repliedMessage,
      repliedTo: repliedTo,
      repliedMessageType: repliedMessageType,
      repliedMessageID: repliedMessageID,
      reactions: [],
      isSeenBy: [sender.uid],
      deletedBy: [],
      messageStatus: MessageStatus.sending,
      isEdited: false
    );



    /// 2️⃣ SAVE MESSAGE FIRST (SHOW CLOCK)
    await handleContactMessage(
      messageModel: messageModel,
      contactUID: contactUID,
      contactName: contactName,
      contactImage: contactImage,
      onSuccess: () {},
      onError: onError,
    );



    /// 3️⃣ UPLOAD FILE
    final ref =
        '${Constants.chatFiles}/${messageType.name}/${sender.uid}/$contactUID/$messageID';

    String fileURL =
        await storeFileToStorage(file: file, reference: ref);



    /// 4️⃣ UPDATE MESSAGE WITH URL + STATUS
    await _firestore
        .collection(Constants.usersCollection)
        .doc(sender.uid)
        .collection(Constants.chatsCollection)
        .doc(contactUID)
        .collection(Constants.messagesCollection)
        .doc(messageID)
        .update({
      Constants.message: fileURL,
      "messageStatus": MessageStatus.sent.name
    });

    await _firestore
        .collection(Constants.usersCollection)
        .doc(contactUID)
        .collection(Constants.chatsCollection)
        .doc(sender.uid)
        .collection(Constants.messagesCollection)
        .doc(messageID)
        .update({
      Constants.message: fileURL,
      "messageStatus": MessageStatus.sent.name
    });



    setLoading(false);

    onSuccess();

    setMessageReplyModel(null);

  } catch (e) {

    setLoading(false);

    onError(e.toString());

  }
}

         //send file message to firestore
  //   Future<void> sendFileMessage(
  //     {
  //   required UserModel sender,
  //   required String contactUID,
  //   required String contactName,
  //   required String contactImage,
  //   required File file,
  //   required MessageEnum messageType,
  //   required String groupID,
  //   required Function onSuccess,
  //   required Function(String) onError,
  // }
  // ) async {
  //   //set loading to true
  //   setLoading(true);
  //   try {
  //     var messageID = const Uuid().v4();

  //     //1. check if its a message reply and add the replied message to the message
  //     String repliedMessage = _messageReplyModel?.message ?? '';
  //     String repliedTo = _messageReplyModel == null ? '' : _messageReplyModel!.isMe ? 'You' : _messageReplyModel!.senderName;
  //     MessageEnum repliedMessageType = _messageReplyModel?.messageType ?? MessageEnum.text;

  //     //2. Store the file to Firebase Storage
  //     final ref = '${Constants.chatFiles}/${messageType.name}/${sender.uid}/$contactUID/$messageID';
  //     // await storeFileToStorage(file: file, reference: ref);

  //     String fileURL = await storeFileToStorage(file: file, reference: ref);
  //     // Create the message model
  //     MessageModel messageModel = MessageModel(
  //       senderUID: sender.uid,
  //       senderName: sender.name,
  //       senderImage: sender.image,
  //       contactUID: contactUID,
  //       message: fileURL,
  //       messageType: messageType,
  //       timeSent: DateTime.now(),
  //       messageID: messageID,
  //       isSeen: false,
  //       repliedMessage: repliedMessage,
  //       repliedTo: repliedTo,
  //       repliedMessageType: repliedMessageType,
  //       reactions: [],
  //       isSeenBy: [sender.uid],
  //       deletedBy: [],
  //       messageStatus: MessageStatus.sending
  //     );

  //  //4. check if its a group message and send to group else send to contact
  //  if(groupID.isNotEmpty){

  //    //handle group message

  //       await _firestore
  //       .collection(Constants.groupsCollection)
  //       .doc(groupID)
  //       .collection(Constants.messagesCollection)
  //       .doc(messageID)
  //       .set(messageModel.toMap());

  //       //update the last message for the group

  //       await _firestore
  //       .collection(Constants.groupsCollection)
  //       .doc(groupID)
  //       .update({
  //         Constants.lastMessage: fileURL,
  //         Constants.timeSent : DateTime.now().millisecondsSinceEpoch,
  //         Constants.senderUID : sender.uid,
  //         Constants.messageType : messageType.name
  //       });

  //       //set loading to false
  //       setLoading(false);
  //       onSuccess();

  //       setMessageReplyModel(null);

  //  }else{
  //   await handleContactMessage(
  //     messageModel: messageModel,
  //     contactUID: contactUID,
  //     contactName: contactName,
  //     contactImage: contactImage,
  //     onSuccess: onSuccess,
  //     onError: onError
  //   );

  //   //set message reply model to null
  //   setMessageReplyModel(null);
  //  }
  //     // onSuccess();
  //   } catch (e) {
  //     setLoading(false);
  //     onError(e.toString());
  //   }
  // }
  
  Future<void> deleteConversationForMe({
  required String currentUID,
  required String contactUID,
}) async {

  try {

    setLoading(true);

    final messages = await _firestore
        .collection(Constants.usersCollection)
        .doc(currentUID)
        .collection(Constants.chatsCollection)
        .doc(contactUID)
        .collection(Constants.messagesCollection)
        .get();

    for (var doc in messages.docs) {
      await doc.reference.delete();
    }

    await _firestore
        .collection(Constants.usersCollection)
        .doc(currentUID)
        .collection(Constants.chatsCollection)
        .doc(contactUID)
        .delete();

    setLoading(false);

  } catch (e) {

    print("DELETE FOR ME ERROR $e");

    setLoading(false);
  }
}

Future<void> setTypingStatus({
  required String currentUID,
  required String contactUID,
  required bool isTyping,
}) async {

  final chatId = "${currentUID}_$contactUID";

  await FirebaseFirestore.instance
      .collection("typing")
      .doc(chatId)
      .set({
    "isTyping": isTyping,
    "sender": currentUID,
  }, SetOptions(merge: true));
}
Stream<bool> getTypingStream({
  required String currentUID,
  required String contactUID,
}) {

  final chatId = "${contactUID}_$currentUID";

  return FirebaseFirestore.instance
      .collection("typing")
      .doc(chatId)
      .snapshots()
      .map((doc) {
        if (!doc.exists) return false;
        return doc.data()?["isTyping"] ?? false;
      });
}

  Future<void> deleteEntireConversationForBoth({
  required String currentUID,
  required String contactUID,
}) async {

  try {

    setLoading(true);

    /// current user messages
    final myMessages = await _firestore
        .collection(Constants.usersCollection)
        .doc(currentUID)
        .collection(Constants.chatsCollection)
        .doc(contactUID)
        .collection(Constants.messagesCollection)
        .get();

    for (var doc in myMessages.docs) {
      await doc.reference.delete();
    }

    /// contact user messages
    final contactMessages = await _firestore
        .collection(Constants.usersCollection)
        .doc(contactUID)
        .collection(Constants.chatsCollection)
        .doc(currentUID)
        .collection(Constants.messagesCollection)
        .get();

    for (var doc in contactMessages.docs) {
      await doc.reference.delete();
    }

    /// delete chat list document for current user
    await _firestore
        .collection(Constants.usersCollection)
        .doc(currentUID)
        .collection(Constants.chatsCollection)
        .doc(contactUID)
        .delete();

    /// delete chat list document for contact
    await _firestore
        .collection(Constants.usersCollection)
        .doc(contactUID)
        .collection(Constants.chatsCollection)
        .doc(currentUID)
        .delete();

    setLoading(false);

    print("FULL CHAT DELETED");

  } catch (e) {

    print("DELETE CHAT ERROR $e");

    setLoading(false);
  }
}

  //stream the unread Messages for this user

 Stream<int> getUnreadMessagesStream({
  required String userID,
  required String contactUID,
  required bool isGroup
}) {

  if (isGroup) {
    return _firestore
        .collection(Constants.groupsCollection)
        .doc(contactUID)
        .collection(Constants.messagesCollection)
        .snapshots()
        .map((event) {

          int count = 0;

          for (var doc in event.docs) {
            final message = MessageModel.fromMap(doc.data());

            if (!message.isSeenBy.contains(userID)) {
              count++;
            }
          }

          return count;
        });

  } else {

    return _firestore
        .collection(Constants.usersCollection)
        .doc(userID)
        .collection(Constants.chatsCollection)
        .doc(contactUID)
        .collection(Constants.messagesCollection)
        .snapshots()
        .map((event) {

          int count = 0;

          for (var doc in event.docs) {

            final data = doc.data();

            // print("MESSAGE -> $data");

            if (data[Constants.isSeen] == false &&
                data[Constants.senderUID] != userID) {
              count++;
            }
          }

          // print("UNREAD COUNT -> $count");

          return count;
        });
  }
}

//set Message Status

Future<void> setMessageStatus({
  required String currentuserID,
  required String contactUID,
  required String messageID,
  required List<String> isSeenByList,
  required bool isGroupChat
}) async{
  //check if its a group chat
  if(isGroupChat){
    if(isSeenByList.contains(currentuserID)){
      return;
    } else {
      //add the current user to the seenByList in all messages
      await _firestore
      .collection(Constants.groupsCollection)
      .doc(contactUID)
      .collection(Constants.messagesCollection)
      .doc(messageID)
      .update({
        Constants.isSeenBy : FieldValue.arrayUnion([currentuserID])
      });
    }
  } else {

  final myMessageRef = _firestore
      .collection(Constants.usersCollection)
      .doc(currentuserID)
      .collection(Constants.chatsCollection)
      .doc(contactUID)
      .collection(Constants.messagesCollection)
      .doc(messageID);

  final senderMessageRef = _firestore
      .collection(Constants.usersCollection)
      .doc(contactUID)
      .collection(Constants.chatsCollection)
      .doc(currentuserID)
      .collection(Constants.messagesCollection)
      .doc(messageID);

  await myMessageRef.update({
    Constants.isSeen: true,
    Constants.messageStatus: MessageStatus.seen.name,
  });

  await senderMessageRef.update({
    Constants.isSeen: true,
    Constants.messageStatus: MessageStatus.seen.name,
  });

  /// IMPORTANT → update chat list ONLY for receiver
  await _firestore
      .collection(Constants.usersCollection)
      .doc(currentuserID)
      .collection(Constants.chatsCollection)
      .doc(contactUID)
      .update({
    Constants.isSeen: true
  });
}
}

 

  
}