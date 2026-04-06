import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:social/providers/chat_provider.dart';

class UnreadMessageCounter extends StatelessWidget {
  const UnreadMessageCounter({
    super.key,
    required this.uid,
    required this.contactUID,
    required this.isGroup
  });

  final String uid;
  final String contactUID;
  final bool isGroup;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<int>(
      stream: context.read<ChatProvider>().getUnreadMessagesStream(
        userID: uid,
        contactUID: contactUID,
        isGroup: isGroup,
      ),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return SizedBox();
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return SizedBox();
        }
    
        final unreadMessages = snapshot.data!;
        log("Unread Messages ${unreadMessages}");
        return unreadMessages > 0
            ? CircleAvatar(
                radius: 10,
                backgroundColor: Colors.blue[800],
                child: Text(
                  unreadMessages.toString(),
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
              )
            : SizedBox();
      },
    );
  }
}
