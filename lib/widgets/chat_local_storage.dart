import 'package:shared_preferences/shared_preferences.dart';

class ChatLocalStorage {

  static const String mutedChatsKey = "muted_chats";
  static const String archivedChatsKey = "archived_chats";

  /// MUTE CHAT
  static Future<void> muteChat(String chatId) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(mutedChatsKey) ?? [];

    if (!list.contains(chatId)) {
      list.add(chatId);
      await prefs.setStringList(mutedChatsKey, list);
    }
  }

  /// UNMUTE CHAT
  static Future<void> unmuteChat(String chatId) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(mutedChatsKey) ?? [];

    list.remove(chatId);
    await prefs.setStringList(mutedChatsKey, list);
  }

  /// ARCHIVE CHAT
  static Future<void> archiveChat(String chatId) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(archivedChatsKey) ?? [];

    if (!list.contains(chatId)) {
      list.add(chatId);
      await prefs.setStringList(archivedChatsKey, list);
    }
  }

  /// UNARCHIVE CHAT
  static Future<void> unArchiveChat(String chatId) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(archivedChatsKey) ?? [];

    list.remove(chatId);
    await prefs.setStringList(archivedChatsKey, list);
  }

  static Future<List<String>> getMutedChats() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(mutedChatsKey) ?? [];
  }

  static Future<List<String>> getArchivedChats() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(archivedChatsKey) ?? [];
  }
}