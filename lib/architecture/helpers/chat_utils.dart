class ChatUtils {

  static String chatID(String myUID, String contactUID) {

    final ids = [myUID, contactUID]..sort();

    return ids.join("_");
  }
}