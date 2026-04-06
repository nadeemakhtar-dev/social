import 'package:flutter/material.dart';

bool isNavigatingToChat = false;

/// ONLY SOURCE OF TRUTH
ValueNotifier<String?> activeChatID = ValueNotifier(null);

String getChatID(String myUID, String otherUID) {
  final sorted = [myUID, otherUID]..sort();
  return sorted.join("_");
}