import 'package:date_format/date_format.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:social/enums/enums.dart';
import 'package:social/models/message_model.dart';
import 'package:social/providers/authentication_provider.dart';
import 'package:social/utlities/Constants.dart';
import 'package:social/utlities/global_methods.dart';
import 'package:social/widgets/display_message_type.dart';
import 'package:swipe_to/swipe_to.dart';

class ContactMessageWidget extends StatefulWidget {
  const ContactMessageWidget({
    super.key,
    required this.message,
    required this.isGroupChat,
    this.onReplyTap,
  });

  final MessageModel message;
  final bool isGroupChat;
  final VoidCallback? onReplyTap;

  @override
  State<ContactMessageWidget> createState() => _ContactMessageWidgetState();
}

class _ContactMessageWidgetState extends State<ContactMessageWidget> {
  bool expanded = false;
  @override
  Widget build(BuildContext context) {
    final time = formatDate(widget.message.timeSent, [hh, ':', nn, ' ', am]);
    final isReplying = widget.message.repliedTo.isNotEmpty;
    final senderName = widget.message.repliedTo == "You"
        ? "You"
        : widget.message.senderName;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final bool isSticker =
        widget.message.messageType == MessageEnum.textSticker;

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
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          // minWidth: isSticker ? MediaQuery.of(context).size.width * 0.18 : 120,
          minWidth: isSticker ? 0 : widget.message.isEdited ?  MediaQuery.of(context).size.width * 0.34 :  MediaQuery.of(context).size.width * 0.27,
          maxWidth: isSticker
              ? MediaQuery.of(context).size.width * 0.6
              : MediaQuery.of(context).size.width * 0.7,
        ),
        child: Row(
          children: [
            if (widget.isGroupChat)
              Padding(
                padding: EdgeInsets.only(right: 5),
                child: userImageWidget(
                  imageURL: widget.message.senderImage,
                  radius: 20,
                  onTap: () {},
                ),
              ),
            SizedBox(width: 5),
            Flexible(
              child: Container(
                 margin: const EdgeInsets.symmetric(vertical: 4),
    padding: isSticker
        ? EdgeInsets.zero
        : const EdgeInsets.fromLTRB(12, 3, 12, 3),
                decoration: BoxDecoration(
      color: isSticker ? Colors.transparent : isDarkMode ?  Theme.of(context).colorScheme.surfaceContainerHighest : Theme.of(context).colorScheme.surfaceContainer,
          // : (isDarkMode
          //     ? const Color.fromARGB(219, 44, 95, 145)
          //     : const Color.fromARGB(122, 241, 243, 245)),
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(16),
        topRight: Radius.circular(16),
        bottomRight: Radius.circular(16),
      ),
    ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 3),
                  child: isSticker
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            DisplayMessageType(
                              message: widget.message.message,
                              type: widget.message.messageType,
                              color:  isDarkMode ? Colors.white : Colors.black,
                              isReply: false,
                              viewOnly: false,
                              isMe: false,
                            ),
                              
                            const SizedBox(height: 3),
                              
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  widget.message.formattedTime,
                                  style: TextStyle(
                                    color: isDarkMode
                                        ? Colors.white
                                        : Colors.black38,
                                    fontSize: 10,
                                  ),
                                ),
                                // SizedBox(width: 8),
                                // Icon(
                                //   seen ? Icons.done_all : Icons.done,
                                //   size: 12,
                                //   color: seen ? Colors.blue : Colors.black38,
                                // ),
                              ],
                            ),
                          ],
                        )
                      : Stack(
                          children: [
                            Padding(
                              padding:
                                  widget.message.messageType ==
                                      MessageEnum.text
                                  ? EdgeInsets.fromLTRB(5, 5, 45, 18)
                                  : EdgeInsets.fromLTRB(2, 2, 2, 15),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                               if (isReplying) ...[
  GestureDetector(
    onTap: widget.onReplyTap,
    child: Container(
      margin: const EdgeInsets.only(bottom: 6), // SAME spacing as MyMessage
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 32, 40, 48), // SAME color as MyMessage reply
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              senderName,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.white, // ALWAYS white like MyMessage
                fontWeight: FontWeight.w500,
              ),
            ),
    
            const SizedBox(height: 2),
    
            DefaultTextStyle(
              style: const TextStyle(color: Colors.white),
              child: DisplayMessageType(
                message: widget.message.repliedMessage,
                type: widget.message.repliedMessageType,
                color: Colors.white, // IMPORTANT FIX
                isReply: true, // IMPORTANT FIX
                viewOnly: true,
                isMe: true,
                maxLines: 1,
                overFlow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    ),
  ),
],
                              
                                  // DisplayMessageType(
                                  //         message: widget.message.message,
                                  //          type: widget.message.messageType,
                                  //           color: Colors.black,
                                  //           isReply: false,
                                  //           viewOnly: false,
                                  //           isMe: false,
                                  //           ),
                                  if (widget.message.messageType ==
                                      MessageEnum.text)
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          widget.message.message,
                                          maxLines: expanded ? null : 5,
                                          overflow: expanded
                                              ? TextOverflow.visible
                                              : TextOverflow.ellipsis,
                                          style:  GoogleFonts.mavenPro(
                                            fontSize: 14,
                                            color: isDarkMode ? Colors.white : Colors.black,
                                          ),
                                        ),
                              
                                        if (widget.message.message.length >
                                            180)
                                          GestureDetector(
                                            onTap: () {
                                              setState(() {
                                                expanded =
                                                    !expanded; // 🔥 toggle
                                              });
                                            },
                                            child: Padding(
                                              padding: const EdgeInsets.only(
                                                top: 3,
                                              ),
                                              child: Text(
                                                expanded
                                                    ? "Read less"
                                                    : "Read more",
                                                style: const TextStyle(
                                                  color: Colors.green,
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    )
                                  else
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: DisplayMessageType(
                                        message: widget.message.message,
                                        type: widget.message.messageType,
                                        color: isDarkMode ? Colors.white : Colors.black,
                                        isReply: false,
                                        viewOnly: false,
                                        isMe: false,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Row(
                                children: [
                                  if (widget.message.isEdited)
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        left: 4,
                                      ),
                                      child: Text(
                                        "edited - ",
                                        style: TextStyle(
                                          fontSize: 9,
                                          color: Colors.white70,
                                        ),
                                      ),
                                    ),
                                  Text(
                                    time,
                                    style: TextStyle(
                                      color: isDarkMode ? Colors.white70 : Colors.black54,
                                      fontSize: 10,
                                    ),
                                  ),
                                  // SizedBox(width: 5),
                                  // Icon(
                                  //   widget.message.isSeen
                                  //       ? Icons.done_all
                                  //       : Icons.done,
                                  //   size: 12,
                                  //   color: isDarkMode ? Colors.white70 : Colors.black54,
                                  // ),
                                ],
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ],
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
  }
}
