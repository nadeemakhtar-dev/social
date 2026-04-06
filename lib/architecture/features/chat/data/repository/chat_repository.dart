import 'dart:io';
import 'package:uuid/uuid.dart';
import '../local/chat_local_ds.dart';
import '../models/chat_message.dart';
import '../models/chat_room.dart';

class ChatRepository {
  final ChatLocalDS local;

  ChatRepository(this.local);

  String _generateChatID(String a, String b) {
    final sorted = [a, b]..sort();
    return sorted.join("_");
  }

  Future<void> sendText({
    required String myUID,
    required String myName,
    required String myImage,
    required String contactUID,
    required String contactName,
    required String contactImage,
    required String text,
  }) async {
    final chatID = _generateChatID(myUID, contactUID);
    final now = DateTime.now();

    await _upsertRoom(
      ownerUID: myUID,
      chatID: chatID,
      senderUID: myUID,
      contactUID: contactUID,
      contactName: contactName,
      contactImage: contactImage,
      lastMessage: text,
      type: "text",
      time: now,
    );

    await _upsertRoom(
      ownerUID: contactUID,
      chatID: chatID,
      senderUID: myUID,
      contactUID: myUID,
      contactName: myName,
      contactImage: myImage,
      lastMessage: text,
      type: "text",
      time: now,
    );
  }

  Future<void> sendFile({
    required String myUID,
    required String myName,
    required String myImage,
    required String contactUID,
    required String contactName,
    required String contactImage,
    required File file,
    required String type,
  }) async {
    final chatID = _generateChatID(myUID, contactUID);
    final now = DateTime.now();

    final preview = _filePreview(type);

    await _upsertRoom(
      ownerUID: myUID,
      chatID: chatID,
      senderUID: myUID,
      contactUID: contactUID,
      contactName: contactName,
      contactImage: contactImage,
      lastMessage: preview,
      type: type,
      time: now,
    );

    await _upsertRoom(
      ownerUID: contactUID,
      chatID: chatID,
      senderUID: myUID,
      contactUID: myUID,
      contactName: myName,
      contactImage: myImage,
      lastMessage: preview,
      type: type,
      time: now,
    );
  }

  String _filePreview(String type) {
    switch (type) {
      case "audio":
        return "🎤 Voice message";
      case "image":
        return "📷 Photo";
      case "video":
        return "🎥 Video";
      case "doc":
        return "📄 Document";
      default:
        return "📎 File";
    }
  }

Future<void> _upsertRoom({
  required String ownerUID,
  required String chatID,
  required String senderUID,
  required String contactUID,
  required String contactName,
  required String contactImage,
  required String lastMessage,
  required String type,
  required DateTime time,
}) async {
  final roomID = "${ownerUID}_$chatID";

  final existing = await local.getChatRoom(roomID);

  print("📩 UPSERT ROOM CALLED");
  print("ROOMID = $roomID");
  print("OWNER = $ownerUID");
  print("SENDER = $senderUID");

  if (existing == null) {
    print("🆕 ROOM CREATED");

    final unread = ownerUID == senderUID ? 0 : 1;

    final room = ChatRoom()
      ..roomID = roomID
      ..chatID = chatID
      ..senderUID = senderUID
      ..contactUID = contactUID
      ..contactName = contactName
      ..contactImage = contactImage
      ..message = lastMessage
      ..messageType = type
      ..timeSent = time
      ..isSeen = ownerUID == senderUID
      ..unreadCount = unread;

    print("UNREAD INIT = $unread");

    await local.saveChatRoom(room);
  } else {
    print("♻️ ROOM UPDATE");
    print("UNREAD BEFORE = ${existing.unreadCount}");

    existing
      ..senderUID = senderUID
      ..message = lastMessage
      ..messageType = type
      ..timeSent = time
      ..isSeen = ownerUID == senderUID;

    if (ownerUID != senderUID) {
      existing.unreadCount++;
      print("UNREAD AFTER = ${existing.unreadCount}");
    }

    await local.saveChatRoom(existing);
  }
}

  Stream<List<ChatMessage>> messages(String chatID) {
    return local.watchMessages(chatID);
  }

  Stream<List<ChatRoom>> chats(String myUID) {
    return local.watchChatRooms(myUID);
  }

  Future<void> markMessagesAsRead(String chatID, String myUID) {
  return local.markMessagesAsRead(chatID, myUID);
}

Future<void> cacheRemoteMessage(ChatMessage msg) async {
  await local.saveMessage(msg);
}

Future<void> deleteLocalMessage(String messageID) async {
  await local.deleteMessageByMessageID(messageID);
}

Future<void> updateLocalReaction(String messageID, List<String> reactions) async {
  await local.updateReactions(messageID, reactions);
}

Future<void> editLocalMessage(String messageID, String newText) async {
  await local.editMessage(messageID, newText);
}

Future<void> markLocalSeen(String chatID, String myUID) async {
  await local.markMessagesAsRead(chatID, myUID);
}


}