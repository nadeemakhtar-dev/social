import 'package:date_format/date_format.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:social/models/group_model.dart';
import 'package:social/models/last_message_model.dart';
import 'package:social/providers/authentication_provider.dart';
import 'package:social/utlities/global_methods.dart';
import 'package:social/widgets/unread_message_counter.dart';

class ChatMessageWidget extends StatefulWidget {
  const ChatMessageWidget({
    super.key,
    this.chat,
    this.group,
    required this.isGroup,
    required this.onTap,
    required this.isMuted,
  });

  final LastMessageModel? chat;
  final GroupModel? group;
  final bool isGroup;
  final VoidCallback onTap;
  final bool isMuted;

  @override
  State<ChatMessageWidget> createState() => _ChatMessageWidgetState();
}

class _ChatMessageWidgetState extends State<ChatMessageWidget>
      {

  // @override
  // bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {


    final uid = context.read<AuthenticationProvider>().userModel!.uid;

    final lastMessage =
        widget.chat != null ? widget.chat!.message : widget.group!.lastMessage;

    final senderUID =
        widget.chat != null ? widget.chat!.senderUID : widget.group!.senderUID;

    final timeSent =
        widget.chat != null ? widget.chat!.timeSent : widget.group!.timeSent;

    final dateTime = formatDate(timeSent, [hh, ":", nn, ' ', am]);

    final imageURL =
        widget.chat != null ? widget.chat!.contactImage : widget.group!.groupImage;

    final name =
        widget.chat != null ? widget.chat!.contactName : widget.group!.groupName;

    final contactUID =
        widget.chat != null ? widget.chat!.contactUID : widget.group!.groupID;

    final messageType =
        widget.chat != null ? widget.chat!.messageType : widget.group!.messagetype;

    // Group specific properties
    final isPublicGroup = widget.isGroup ? !widget.group!.isPrivate : false;
    final groupLineColor = isPublicGroup ? Colors.blue : Colors.grey;
    final groupBadgeText = isPublicGroup ? "Public" : "Private";
    final isUnread = widget.chat != null
    ? widget.chat!.isSeen == false && senderUID != uid
    : false;

    return Stack(
      children: [
        // Left Vertical Line for Groups
        if (widget.isGroup)
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            child: Container(
              width: 4,
              decoration: BoxDecoration(
                color: groupLineColor,
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(4),
                  bottomRight: Radius.circular(4),
                ),
              ),
            ),
          ),
          
      GestureDetector(
  behavior: HitTestBehavior.translucent,
  onTap: widget.onTap,
  child: Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    child: Row(
      children: [
        userImageWidget(
          imageURL: imageURL,
          radius: 25,
          onTap: () {},
        ),
        const SizedBox(width: 18),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:  GoogleFonts.mavenPro(
                        
                        fontSize: 16,
                         fontWeight: isUnread ? FontWeight.bold : FontWeight.normal,
                        ),
                    ),
                  ),
                  if (widget.isGroup) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: groupLineColor.withOpacity(0.1),
                        border: Border.all(
                            color: groupLineColor.withOpacity(0.5)),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        groupBadgeText,
                        style: GoogleFonts.mavenPro(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: groupLineColor,
                        ),
                      ),
                    ),
                  ]
                ],
              ),

              const SizedBox(height: 4),

              Row(
                children: [
                  // if (uid == senderUID)
                  //    Text(
                  //     "You: ",
                  //     style: GoogleFonts.mavenPro(fontWeight: FontWeight.bold),
                  //   ),
                  messageToShow(
                    type: messageType, 
                    message: lastMessage,
                    isUnread: isUnread
                    ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(width: 8),

        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              children: [
                if (widget.isMuted)
                  const Icon(Icons.volume_off, size: 16, color: Colors.red),
                const SizedBox(width: 4),
                Text(dateTime, style: const TextStyle(fontSize: 12)),
              ],
            ),
            const SizedBox(height: 4),
            UnreadMessageCounter(
              uid: uid,
              contactUID: contactUID,
              isGroup: widget.isGroup,
            ),
          ],
        )
      ],
    ),
  ),
)
    ],
    );
  }
}