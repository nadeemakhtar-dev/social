import 'package:flutter/material.dart';
import 'package:social/models/message_model.dart';
import 'package:social/widgets/contact_message_widget.dart';
import 'package:social/widgets/my_message_widget.dart';
import 'package:social/widgets/message_widget.dart';
import 'package:swipe_to/swipe_to.dart';

class SwipeToWidget extends StatelessWidget {
  const SwipeToWidget({
    super.key,
    required this.onRightSwipe,
    required this.message,
    required this.isMe,
    required this.isGroupChat,
    this.onReplyTap,
  });

  final Function() onRightSwipe;
  final MessageModel message;
  final bool isGroupChat;

  final VoidCallback? onReplyTap;

  final bool isMe;

  @override
  Widget build(BuildContext context) {
    return SwipeTo(
      onLeftSwipe: (details){
        onRightSwipe();
      },
    
      child: isMe ?
       MyMessageWidget(
        message: message,
        isGroupChat:isGroupChat,
        onReplyTap: onReplyTap,
        )
      : ContactMessageWidget(
        message: message,
        isGroupChat: isGroupChat,
        onReplyTap: onReplyTap,
        )
    );
  }
}