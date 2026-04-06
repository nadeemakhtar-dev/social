import 'package:date_format/date_format.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:social/enums/enums.dart';
import 'package:social/models/message_model.dart';
import 'package:social/providers/authentication_provider.dart';
import 'package:social/providers/chat_provider.dart';
import 'package:social/utlities/Constants.dart';
import 'package:social/widgets/display_message_type.dart';

class MyMessageWidget extends StatefulWidget {
  const MyMessageWidget({
    super.key,
    required this.message,
    required this.isGroupChat,
    this.onReplyTap
  });

  final MessageModel message;
  final bool isGroupChat;
  final VoidCallback? onReplyTap;

  @override
  State<MyMessageWidget> createState() => _MyMessageWidgetState();
}

class _MyMessageWidgetState extends State<MyMessageWidget> {
  bool expanded = false;
  @override
  Widget build(BuildContext context) {
    // final time = formatDate(widget.message.timeSent, [hh, ':', nn, ' ', am]);
    final isReplying = widget.message.repliedTo.isNotEmpty;
    

    final senderName = widget.message.repliedTo == "You"
        ? widget.message.senderName
        : "You";

        final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final bool isSticker = widget.message.messageType == MessageEnum.textSticker;
    final uid = context.read<AuthenticationProvider>().userModel!.uid;

    final seen = widget.message.isSeenComputed(uid, isGroup: widget.isGroupChat);

    // bool messageSeen() {
    //   final uid = context.read<AuthenticationProvider>().userModel!.uid;
    //   bool isSeen = false;

    //   if (widget.isGroupChat) {
    //     List<String> isSeenByList = List.from(widget.message.isSeenBy);

    //     if (isSeenByList.contains(uid)) {
    //       isSeenByList.remove(uid);
    //     }

    //     isSeen = isSeenByList.isNotEmpty;
    //   } else {
    //     isSeen = widget.message.isSeen;
    //   }

    //   return isSeen;
    // }

    return Align(
      alignment: Alignment.centerRight,
      child: ConstrainedBox(
        constraints: BoxConstraints(
  minWidth: isSticker ? 0 : widget.message.isEdited ?  MediaQuery.of(context).size.width * 0.34 :  MediaQuery.of(context).size.width * 0.27,
  maxWidth: isSticker
      ? MediaQuery.of(context).size.width * 0.6
      : MediaQuery.of(context).size.width * 0.7,
),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 8),
          child: Material(
            color: Colors.transparent,
            child: Container(
              decoration:  BoxDecoration(
                  color: isSticker ? Colors.transparent : isDarkMode ? Theme.of(context).colorScheme.primaryContainer: Theme.of(context).colorScheme.primary,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(15),
                  topRight: Radius.circular(15),
                  bottomLeft: Radius.circular(15),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(.15),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Padding(
                padding: widget.message.messageType == MessageEnum.text
                ? const EdgeInsets.symmetric(horizontal: 8, vertical: 5)
                : const EdgeInsets.all(6),
                child: isSticker ?  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      DisplayMessageType(
              message: widget.message.message,
              type: widget.message.messageType,
              color: Colors.black,
              isReply: false,
              viewOnly: false,
              isMe: true,
                      ),
                      
                      const SizedBox(height: 3),
                      Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.message.formattedTime,
                  style:  TextStyle(
                    color:  isDarkMode ? Colors.white :  Colors.black54,
                    fontSize: 10,
                  ),
                ),
                 SizedBox(width: 8),
                Icon(
                  seen ? Icons.done_all : Icons.done,
                  size: 12,
                  color: seen ? Colors.blue : isDarkMode ? Colors.white : Colors.black38,
                ),
              ],
                      )
                    ],
                  ): Stack(
                  children: [
                    Padding(
                      padding: widget.message.messageType == MessageEnum.text
                          ? EdgeInsets.fromLTRB(10, 5, 20, 20)
                          : EdgeInsets.fromLTRB(2, 2, 2, 15),
                      
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          if (isReplying) ...[
                            GestureDetector(
                              onTap: widget.onReplyTap,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: const Color.fromARGB(255, 26, 59, 84),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Column(
                                    children: [
                                      Text(
                                        widget.message.repliedTo,
                                        style: TextStyle(
                                          fontWeight: FontWeight.w500,
                                          color: Colors.white,
                                        ),
                                      ),
                                                    
                                      DisplayMessageType(
                                        message: widget.message.repliedMessage,
                                        type: widget.message.repliedMessageType,
                                        color: Colors.white,
                                        isReply: true,
                                        viewOnly: false,
                                        isMe: true,
                                        maxLines: 1,
                                        overFlow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                      
                          if (widget.message.messageType == MessageEnum.text)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.message.message,
                                  maxLines: expanded ? null : 5,
                                  overflow: expanded
                                      ? TextOverflow.visible
                                      : TextOverflow.ellipsis,
                                  style:  GoogleFonts.mavenPro(
                                    fontSize: 14,
                                    color: Colors.white,
                                  ),
                                ),
                      
                                if (widget.message.message.length > 180)
                                  GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        expanded = !expanded; // 🔥 toggle
                                      });
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.only(top: 3),
                                      child: Text(
                                        expanded ? "Read less" : "Read more",
                                        style: TextStyle(
                                          color: Colors.amber[600],
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            )
                          else
                            DisplayMessageType(
                              message: widget.message.message,
                              type: widget.message.messageType,
                              color: Colors.black,
                              isReply: false,
                              viewOnly: false,
                              isMe: true,
                              /// 🔥 ADD THIS
  onStopSharing: widget.message.message.startsWith("live:")
      ? () {
          final chatProvider = context.read<ChatProvider>();
          final currentUser =
              context.read<AuthenticationProvider>().userModel!;

          final stoppedMsg =
              widget.message.message.replaceFirst("live:", "loc:");

debugPrint("🎯 UI RECEIVED:");
debugPrint("📝 message: ${widget.message.message}");
debugPrint("🏷 type: ${widget.message.messageType}");

          chatProvider.editMessage(
            currentUID: currentUser.uid,
            contactUID: widget.message.contactUID,
            newMessage: stoppedMsg,
            oldMessage: widget.message,
            groupID: widget.isGroupChat
                ? widget.message.contactUID
                : "",
          );
        }
      : null,
                            ),
                      
                          //  DisplayMessageType(
                          //             message: message.message,
                          //              type: message.messageType,
                          //               color: Colors.white,
                          //               isReply: false,
                          //               viewOnly: false,
                          //               isMe: true,
                          //               maxLines: 2,
                          //               overFlow: TextOverflow.ellipsis,
                          //               ),
                        ],
                      ),
                    ),
                  Positioned(
              bottom: 2,
              right: 0,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                      
                  /// EDITED LABEL
                  if (widget.message.isEdited)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
              //         child: Text(
              // "edited",
              // style: TextStyle(
              //   fontSize: 9,
              //   color: Colors.white.withOpacity(.7),
              //   fontStyle: FontStyle.italic,
              // ),
              //         ),

              child: Text(
  widget.message.isEdited
      ? "edited"
      : widget.message.formattedTime,
  style: TextStyle(
    color: Colors.white.withOpacity(.8),
    fontSize: 10,
    fontStyle:
        widget.message.isEdited ? FontStyle.italic : FontStyle.normal,
  ),
),
                    ),
                      
                  /// TIME
                  Text(
                    widget.message.formattedTime,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                    ),
                  ),
                      
                  const SizedBox(width: 5),
                      
                  /// TICKS
                  Icon(
                    seen ? Icons.done_all : Icons.done,
                    size: 12,
                    color: seen
              ? Colors.amber
              : Colors.white.withOpacity(.6),
                  ),
                ],
              ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget messageIcon() {
    switch (widget.message.messageStatus) {
      case MessageStatus.sending:
        return const Icon(Icons.access_time, size: 12, color: Colors.white70);

      case MessageStatus.sent:
        return const Icon(Icons.done, size: 14, color: Colors.white70);

      case MessageStatus.seen:
        return const Icon(Icons.done_all, size: 14, color: Colors.amber);
    }

    // fallback (Dart requires this)
    return const SizedBox();
  }
}
