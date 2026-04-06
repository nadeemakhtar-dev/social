import 'package:isar/isar.dart';
import 'package:social/architecture/core/db/isar_db.dart';
import 'package:social/architecture/features/chat/data/models/chat_message.dart';
import 'package:social/architecture/features/chat/data/models/chat_room.dart';

class ChatLocalDS {
  final isar = DB.isar;

  /// MESSAGE OPERATIONS

  Future<void> saveMessage(ChatMessage msg) async {
    await isar.writeTxn(() async {
      await isar.chatMessages.put(msg);
    });
  }

  Future<void> updateMessage(ChatMessage msg) async {
    await isar.writeTxn(() async {
      await isar.chatMessages.put(msg);
    });
  }

 Future<void> deleteMessageById(int id) async {
  await isar.writeTxn(() async {
    await isar.chatMessages.delete(id);
  });
}

  /// 🔥 MARK ALL MESSAGES AS READ (WHATSAPP ENGINE)
Future<void> markMessagesAsRead(String chatID, String myUID) async {
  print("🔥 MARK READ CALLED");
  print("CHATID = $chatID");
  print("MYUID = $myUID");

  final messages = await isar.chatMessages
      .filter()
      .chatIDEqualTo(chatID)
      .and()
      .not()
      .senderUIDEqualTo(myUID)
      .and()
      .not()
      .messageStatusEqualTo("read")
      .findAll();

  print("MESSAGES TO MARK READ = ${messages.length}");

  if (messages.isNotEmpty) {
    await isar.writeTxn(() async {
      for (final msg in messages) {
        msg.messageStatus = "read";
      }
      await isar.chatMessages.putAll(messages);
    });
  }

  final room = await isar.chatRooms
      .filter()
      .roomIDEqualTo("${myUID}_$chatID")   // ⚠️ IMPORTANT FIX
      .findFirst();

  print("ROOM FOUND = ${room?.roomID}");
  print("OLD UNREAD = ${room?.unreadCount}");

 if (room != null && room.unreadCount != 0) {
  print("OLD UNREAD = ${room.unreadCount}");

  room.unreadCount = 0;

  /// 🔥 TEMP TEST FORCE STREAM UPDATE
  // room.timeSent = DateTime.now();

  await isar.writeTxn(() async {
    await isar.chatRooms.put(room);
  });

  print("✅ UNREAD RESET DONE");
}
}
  Stream<List<ChatMessage>> watchMessages(String chatID) {
    return isar.chatMessages
        .filter()
        .chatIDEqualTo(chatID)
        .sortByTimeSent()
        .watch(fireImmediately: true);
  }


Future<void> deleteMessageByMessageID(String messageID) async {
  final msg = await isar.chatMessages
      .filter()
      .messageIDEqualTo(messageID)
      .findFirst();

  if (msg != null) {
    await isar.writeTxn(() async {
      await isar.chatMessages.delete(msg.id);
    });
  }
}
Future<void> updateReactions(
    String messageID, List<String> reactions) async {
  final msg = await isar.chatMessages
      .filter()
      .messageIDEqualTo(messageID)
      .findFirst();

  if (msg != null) {
    msg.reactions = reactions;
    await isar.writeTxn(() async {
      await isar.chatMessages.put(msg);
    });
  }
}

Future<void> editMessage(String messageID, String newText) async {
  final msg = await isar.chatMessages
      .filter()
      .messageIDEqualTo(messageID)
      .findFirst();

  if (msg != null) {
    msg.message = newText;
    msg.isEdited = true;
    await isar.writeTxn(() async {
      await isar.chatMessages.put(msg);
    });
  }
}

  /// CHAT ROOM OPERATIONS

  Future<void> saveChatRoom(ChatRoom room) async {
    await isar.writeTxn(() async {
      await isar.chatRooms.put(room);
    });
  }

  /// 🔥 NEW → REQUIRED BY REPO
  Future<ChatRoom?> getChatRoom(String roomID) async {
  return await isar.chatRooms
      .filter()
      .roomIDEqualTo(roomID)
      .findFirst();
}

  /// 🔥 IMPORTANT → CHAT LIST SORTING
 Stream<List<ChatRoom>> watchChatRooms(String myUID) {
  return isar.chatRooms
      .filter()
      .roomIDStartsWith("${myUID}_")
      .sortByTimeSentDesc()
      .watch(fireImmediately: true);
}

  /// 🔥 FUTURE → UNREAD ENGINE
  Future<void> updateChatRoom(ChatRoom room) async {
    await isar.writeTxn(() async {
      await isar.chatRooms.put(room);
    });
  }
}