import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:social/architecture/features/chat/data/models/chat_message.dart';
import 'package:social/architecture/features/chat/presentation/provider/chat_provider_local.dart';
import 'package:social/models/message_model.dart';
import 'package:social/models/message_reply_model.dart';
import 'package:social/providers/authentication_provider.dart';
import 'package:social/providers/chat_provider.dart';
import 'package:social/utlities/global_methods.dart';
import 'package:social/widgets/contact_message_widget.dart';
import 'package:social/widgets/my_message_widget.dart';
import 'package:social/widgets/reactions_dialog.dart';
import 'package:social/widgets/stacked_reactions.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart' as emojiPicker;

class ChatListIsar extends StatefulWidget {
  final String chatID;
  final String myUID;

  const ChatListIsar({
    super.key,
    required this.chatID,
    required this.myUID,
  });

  @override
  State<ChatListIsar> createState() => _ChatListIsarState();
}

class _ChatListIsarState extends State<ChatListIsar> {
 void showDeleteBottomSheet({
    required BuildContext context,
    required MessageModel message,
    required String currentUID,
    required String contactUID,
    required ChatProvider chatProvider,
  }) {
    showModalBottomSheet(
      context: context,
      builder: (bottomSheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.delete_outline),
                title: const Text("Delete for Me"),
                onTap: () async {
                  Navigator.pop(bottomSheetContext);

                  await chatProvider.deleteMessage(
                    currentUID: currentUID,
                    contactUID: contactUID,
                    message: message,
                    deleteForEveryone: false,
                  );
                },
              ),

              if (message.senderUID == currentUID)
                ListTile(
                  leading: const Icon(Icons.delete_forever),
                  title: const Text("Delete for Everyone"),
                  onTap: () async {
                    Navigator.pop(bottomSheetContext);

                    await chatProvider.deleteMessage(
                      currentUID: currentUID,
                      contactUID: contactUID,
                      message: message,
                      deleteForEveryone: true,
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }
   void sendReactionToMessage({
    required String reaction,
    required String messageID,
  }) {
    //get the sender UID

    final senderUID = context.read<AuthenticationProvider>().userModel!.uid;

   context.read<ChatProviderLocal>()
      .updateLocalReaction(messageID, reactions);
  }

//  showReactionsDialog({required MessageModel message, required bool isMe}) {
//     showDialog(
//       context: context,
//       barrierColor: Colors.transparent, // important
//       builder: (context) {
//         return Stack(
//           children: [
//             /// BLUR BACKGROUND
//             GestureDetector(
//               onTap: () => Navigator.pop(context),
//               child: BackdropFilter(
//                 filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
//                 child: Container(
//                   color: Colors.black.withOpacity(0.2), // dim effect
//                 ),
//               ),
//             ),

//             /// YOUR DIALOG
//             ReactionsDialog(
//               isMyMessage: isMe,
//               message: message,
//               onReactionsTap: (reaction) {
//                 Navigator.pop(context);
//                 // your logic
//                 sendReactionToMessage(
//                   reaction: reaction,
//                   messageID: message.messageID,
//                 );
//               },
//               onContextMenuTap: (item) {
//                 Navigator.pop(context);

//                 final uid = context
//                     .read<AuthenticationProvider>()
//                     .userModel!
//                     .uid;

//                 switch (item) {
//                   case "Edit":
//                     context.read<ChatProvider>().setEditingMessage(message);
//                     break;

//                   case "Reply":
//                     final messageReply = MessageReplyModel(
//                       message: message.message,
//                       senderUID: message.senderUID,
//                       senderName: message.senderName,
//                       senderImage: message.senderImage,
//                       messageType: message.messageType,
//                       isMe: isMe,
//                     );
//                     context.read<ChatProvider>().setMessageReplyModel(
//                       messageReply,
//                     );
//                     break;

//                   case "Copy":
//                     Clipboard.setData(ClipboardData(text: message.message));
//                     showSnackBar(context, "Message copied to clipboard");
//                     break;

//                   case "Delete":
//                     showDeleteBottomSheet(
//                       context: context,
//                       message: message,
//                       currentUID: uid,
//                       contactUID: widget.contactUID,
//                       chatProvider: context.read<ChatProvider>(),
//                     );
//                     break;
//                 }
//               },
//               onOpenEmojiPicker: () {
//                 showEmojiContainer(messageID: message.messageID);
//               },
//             ),
//           ],
//         );
//       },
//     );
//   }

 void showEmojiContainer({required String messageID}) {
    // Unfocus any active field so keyboard doesn't pop when picker opens
    FocusScope.of(context).unfocus();

    showModalBottomSheet(
      context: Navigator.of(context, rootNavigator: true).context,
      isScrollControlled: true,
      builder: (context) => SizedBox(
        height: 300,
        child: emojiPicker.EmojiPicker(
          onEmojiSelected: (category, emoji) {
            Navigator.pop(context);
            sendReactionToMessage(reaction: emoji.emoji, messageID: messageID);
          },
        ),
      ),
    );
  }


String formatDateHeader(DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final msgDate = DateTime(date.year, date.month, date.day);
  final diff = today.difference(msgDate).inDays;

  if (diff == 0) return "Today";
  if (diff == 1) return "Yesterday";

  return "${date.day} ${_monthName(date.month)} ${date.year}";
}

String _monthName(int m) {
  const months = [
    "Jan","Feb","Mar","Apr","May","Jun",
    "Jul","Aug","Sep","Oct","Nov","Dec"
  ];
  return months[m - 1];
}

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return StreamBuilder<List<ChatMessage>>(
      stream: context.read<ChatProviderLocal>().getMessages(widget.chatID),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox();
        }

        final messages = snapshot.data!;
        print("💬 CHAT LIST REBUILD ${messages.length}");

        if (messages.isEmpty) {
          return Center(
            child: Text(
              "Start chatting",
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.hintColor,
              ),
            ),
          );
        }

        return ListView.builder(
          reverse: true,
          itemCount: messages.length,
         itemBuilder: (context, index) {
  final message = messages[index];
  
  final isMe = message.senderUID == widget.myUID;

  bool showDateHeader = false;

  if (index == messages.length - 1) {
    showDateHeader = true;
  } else {
    final current = message.timeSent;
    final next = messages[index + 1].timeSent;

    final currentDate = DateTime(current.year, current.month, current.day);
    final nextDate = DateTime(next.year, next.month, next.day);

    showDateHeader = currentDate != nextDate;
  }
final msg = message.toMessageModel();
final padding = msg.reactions.isEmpty ? 0.0 : 14.0;

return Column(
  children: [
    // if (showDateHeader) dateHeader(message),

    KeyedSubtree(
      key: ValueKey(msg.messageID),
      child: Stack(
        children: [
          InkWell(
            onLongPress: () {
              // showReactionsDialog(
              //   context: context,
              //   message: msg,
              //   isMe: isMe,
              // );
            },
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: padding),
              child: isMe
                  ? MyMessageWidget(
                      message: msg,
                      isGroupChat: false,
                    )
                  : ContactMessageWidget(
                      message: msg,
                      isGroupChat: false,
                    ),
            ),
          ),

          /// REACTIONS STACK
          isMe
              ? Positioned(
                  bottom: 0,
                  right: 15,
                  child: StackedReactionsWidget(
                    message: msg,
                    size: 15,
                    onTap: () {},
                  ),
                )
              : Positioned(
                  bottom: -2,
                  left: -25,
                  child: StackedReactionsWidget(
                    message: msg,
                    size: 15,
                    onTap: () {},
                  ),
                ),
        ],
      ),
    ),
  ],
);
}
        );
      },
    );
  }

  Widget _buildBubble(ChatMessage message, bool isMe, BuildContext context) {
  final theme = Theme.of(context);
  final colorScheme = theme.colorScheme;

  return Container(
    margin: const EdgeInsets.symmetric(
      horizontal: 12,
      vertical: 4,
    ),
    padding: const EdgeInsets.symmetric(
      horizontal: 14,
      vertical: 10,
    ),
    constraints: BoxConstraints(
      maxWidth: MediaQuery.of(context).size.width * 0.75,
    ),
    decoration: BoxDecoration(
      color: isMe
          ? colorScheme.primaryContainer
          : colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.only(
        topLeft: const Radius.circular(16),
        topRight: const Radius.circular(16),
        bottomLeft: Radius.circular(isMe ? 16 : 4),
        bottomRight: Radius.circular(isMe ? 4 : 16),
      ),
    ),
    child: Text(message.message),
  );
}
}