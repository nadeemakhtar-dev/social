import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:social/architecture/features/chat/data/models/chat_message.dart';

class ChatMessageWidgetIsar extends StatelessWidget {
  final ChatMessage message;
  final String myUID;
  final VoidCallback onTap;
  final bool isMuted;
  final String contactName;
  final String contactImage;

  const ChatMessageWidgetIsar({
    super.key,
    required this.message,
    required this.myUID,
    required this.onTap,
    required this.contactName,
    required this.contactImage,
    this.isMuted = false,
  });

  String _messagePreview() {
    switch (message.messageType) {
      case "image":
        return "📷 Photo";
      case "video":
        return "🎥 Video";
      case "audio":
        return "🎤 Audio";
      case "gif":
        return "GIF";
      case "sticker":
        return "Sticker";
      case "file":
        return "📎 File";
      default:
        return message.message;
    }
  }

  Icon _statusIcon() {
    switch (message.messageStatus) {
      case "sending":
        return const Icon(Icons.schedule, size: 16, color: Colors.grey);

      case "sent":
        return const Icon(Icons.check, size: 16, color: Colors.grey);

      case "delivered":
        return const Icon(Icons.done_all, size: 16, color: Colors.grey);

      case "read":
        return const Icon(Icons.done_all, size: 16, color: Colors.blue);

      case "failed":
        return const Icon(Icons.error, size: 16, color: Colors.red);

      default:
        return const Icon(Icons.check, size: 16, color: Colors.grey);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMe = message.senderUID == myUID;

    final time =
        DateFormat('hh:mm a').format(message.timeSent.toLocal());

    return ListTile(
      onTap: onTap,

      leading: CircleAvatar(
        radius: 26,
        backgroundImage: NetworkImage(contactImage),
      ),

      title: Text(
        contactName,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),

      subtitle: Row(
        children: [
          if (isMe)
            const Text(
              "You: ",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

          Expanded(
            child: Text(
              _messagePreview(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),

      trailing: SizedBox(
        width: 90,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (isMuted)
                  const Padding(
                    padding: EdgeInsets.only(right: 4),
                    child: Icon(Icons.volume_off,
                        size: 15, color: Colors.red),
                  ),
                Text(
                  time,
                  style: const TextStyle(fontSize: 11),
                ),
              ],
            ),
            const SizedBox(height: 4),
            if (isMe) _statusIcon(),
          ],
        ),
      ),
    );
  }
}