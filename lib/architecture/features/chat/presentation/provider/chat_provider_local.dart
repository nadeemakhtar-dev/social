import 'dart:io';
import 'package:flutter/material.dart';
import '../../data/repository/chat_repository.dart';
import '../../data/models/chat_message.dart';
import '../../data/models/chat_room.dart';

class ChatProviderLocal extends ChangeNotifier {
  final ChatRepository repo;

  ChatProviderLocal(this.repo);

  /// messages are shared → chatID based
  Stream<List<ChatMessage>> getMessages(String chatID) {
    return repo.messages(chatID);
  }

  /// chats are user perspective → must pass myUID
  Stream<List<ChatRoom>> getChats(String myUID) {
    return repo.chats(myUID);
  }


Future<void> saveRemoteMessage(ChatMessage message) async {
  await repo.cacheRemoteMessage(message);
}

Future<void> deleteLocalMessage(String messageID) async {
  await repo.deleteLocalMessage(messageID);
}

Future<void> updateLocalReaction(String messageID, List<String> reactions) async {
  await repo.updateLocalReaction(messageID, reactions);
}

Future<void> editLocalMessage(String messageID, String newText) async {
  await repo.editLocalMessage(messageID, newText);
}

Future<void> markLocalSeen(String chatID, String myUID) async {
  await repo.markLocalSeen(chatID, myUID);
}

  
}
