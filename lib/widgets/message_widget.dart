import 'package:flutter/material.dart';
import 'package:social/models/message_model.dart';
import 'package:social/widgets/contact_message_widget.dart';
import 'package:social/widgets/my_message_widget.dart';
import 'package:social/widgets/swipe_to_widget.dart';


class MessageWidget extends StatelessWidget {
  const MessageWidget({
    super.key,
  required this.message,
  required this.onRightSwipe,
  required this.isViewOnly,
  required this.isMe,
  required this.isGroupChat,
  this.onReplyTap
  });


  final MessageModel message;
  final Function() onRightSwipe;
  final bool isViewOnly;
  final bool isMe;
  final bool isGroupChat;
  final VoidCallback? onReplyTap;

  @override
  Widget build(BuildContext context) {

    // final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return isMe ? 
    isViewOnly ? 
    MyMessageWidget(
      message: message,
      isGroupChat: isGroupChat,
      onReplyTap: onReplyTap,
      
      
      ) :
    
    SwipeToWidget(
      onRightSwipe: onRightSwipe, 
      message: message, 
      isMe: isMe,
      isGroupChat: isGroupChat,
      onReplyTap: onReplyTap,
      
      
      ) : isViewOnly ? Row(
        children: [
          
          ContactMessageWidget(
            message: message,
            isGroupChat: isGroupChat,
            onReplyTap: onReplyTap,
            ),
        ],
      )
       : SwipeToWidget(
        onRightSwipe: onRightSwipe, 
        message: message,
        isMe: isMe,
        isGroupChat: isGroupChat, 
        onReplyTap: onReplyTap,
        );
  }
}


