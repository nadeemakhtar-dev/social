import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:isar/isar.dart';
import 'package:provider/provider.dart';
import 'package:social/architecture/features/chat/data/models/chat_room.dart';
import 'package:social/providers/authentication_provider.dart';
import 'package:social/utlities/global_methods.dart';

class ChatRoomTile extends StatelessWidget {
  final ChatRoom room;
  final String myUID;
  final VoidCallback onTap;
  final bool isMuted;

  const ChatRoomTile({
    super.key,
    required this.room,
    required this.myUID,
    required this.onTap,
    required this.isMuted,
  });

  String preview() {
    switch (room.messageType) {
      case "image":
        return "📷 Photo";
      case "video":
        return "🎥 Video";
      case "audio":
        return "🎤 Voice message";
      case "doc":
        return "📄 Document";
      default:
        return room.message;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMe = room.senderUID == myUID;
    final time = DateFormat('hh:mm a').format(room.timeSent);

    return StreamBuilder<DocumentSnapshot>(
  stream: context.read<AuthenticationProvider>()
      .userStream(userID: room.contactUID),
  builder: (context, snap) {
    String name = room.contactName;
    String image = room.contactImage;

    if (snap.hasData && snap.data!.exists) {
      final data = snap.data!.data() as Map<String, dynamic>;

      name = data["name"] ?? name;
      image = data["image"] ?? image;

      /// update local cache silently
      if (name != room.contactName || image != room.contactImage) {
        Future.microtask(() async {
          final isar = Isar.getInstance();
          await isar!.writeTxn(() async {
            room.contactName = name;
            room.contactImage = image;
            await isar.chatRooms.put(room);
          });
        });
      }
    }

    final isMe = room.senderUID == myUID;
    final time = DateFormat('hh:mm a').format(room.timeSent);
    final hasUnread = room.unreadCount > 0;

return Padding(
  padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
  child: AnimatedContainer(
    duration: const Duration(milliseconds: 250),
    decoration: BoxDecoration(
      color: hasUnread
          ? Theme.of(context).primaryColor.withOpacity(.08)
          : Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(14),
      border: hasUnread
          ? Border.all(
              color: Theme.of(context).primaryColor.withOpacity(.35),
              width: 1,
            )
          : null,
      boxShadow: [
        if (hasUnread)
          BoxShadow(
            color: Theme.of(context).primaryColor.withOpacity(.15),
            blurRadius: 12,
            spreadRadius: 1,
          ),
      ],
    ),
    child: ListTile(
      onTap: onTap,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 6),

      leading: userImageWidget(
        imageURL: image,
        radius: 26,
        onTap: () {},
      ),

      title: Text(
        name.isEmpty ? "Unknown User" : name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontWeight: hasUnread ? FontWeight.bold : FontWeight.w500,
          fontSize: 16,
        ),
      ),

      subtitle: Text(
        preview(),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontWeight: hasUnread ? FontWeight.bold : FontWeight.normal,
          color: hasUnread
              ? Theme.of(context).textTheme.bodyMedium!.color
              : Colors.grey,
        ),
      ),

      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            time,
            style: TextStyle(
              fontSize: 12,
              fontWeight:
                  hasUnread ? FontWeight.bold : FontWeight.normal,
              color: hasUnread
                  ? Theme.of(context).textTheme.bodyMedium!.color
                  : Colors.grey,
            ),
          ),
          const SizedBox(height: 6),
          if (hasUnread)
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.lightBlue,
                shape: BoxShape.circle,
              ),
              child: Text(
                room.unreadCount.toString(),
                style: const TextStyle(
                    fontSize: 11, color: Colors.white),
              ),
            ),
        ],
      ),
    ),
  ),
);
  },
);
  }
}