
import 'dart:ui';

import 'package:emoji_picker_flutter/emoji_picker_flutter.dart' as emojiPicker;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:grouped_list/grouped_list.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:provider/provider.dart';
import 'package:social/minor_screens/reactions_context_menu.dart';
import 'package:social/models/message_model.dart';
import 'package:social/models/message_reply_model.dart';
import 'package:social/providers/authentication_provider.dart';
import 'package:social/providers/chat_provider.dart';
import 'package:social/utlities/global_methods.dart';
import 'package:social/utlities/hero_dialog_route.dart';
import 'package:social/widgets/contact_message_widget.dart';
import 'package:social/widgets/message_widget.dart';
import 'package:social/widgets/reactions_dialog.dart';
import 'package:social/widgets/stacked_reactions.dart';

class ChatList extends StatefulWidget {
  const ChatList({super.key, required this.contactUID, required this.groupID});
  final String contactUID;
  final String groupID;

  @override
  State<ChatList> createState() => _ChatListState();
}

class _ChatListState extends State<ChatList> {
  int _previousMessageCount = 0;

bool _ready = false;

final ScrollController _scrollController = ScrollController();
String? _highlightMessageID;

final Map<String, GlobalKey> _messageKeys = {};
int _visibleCount = 0;
List<MessageModel> _allMessages = [];

List<MessageModel> _messages = [];
bool _isLoadingMore = false;

 @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {
          _ready = true;
        });
      }
    });
  }

void scrollToMessage(String messageID) {
  final key = _messageKeys[messageID];

  if (key == null) return;

  final context = key.currentContext;
  if (context == null) return;

  Scrollable.ensureVisible(
    context,
    duration: Duration(milliseconds: 400),
    curve: Curves.easeInOut,
    alignment: 0.5, // center the message
  );

  setState(() {
    _highlightMessageID = messageID;
  });

  Future.delayed(Duration(seconds: 2), () {
    setState(() {
      _highlightMessageID = null;
    });
  });
}
  @override
  void dispose() {
    super.dispose();
  }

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

  showReactionsDialog({required MessageModel message, required bool isMe}) {
    showDialog(
      context: context,
      barrierColor: Colors.transparent, // important
      builder: (context) {
        return Stack(
          children: [
            /// BLUR BACKGROUND
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                child: Container(
                  color: Colors.black.withOpacity(0.2), // dim effect
                ),
              ),
            ),

            ReactionsDialog(
              isMyMessage: isMe,
              message: message,
              onReactionsTap: (reaction) {
                Navigator.pop(context);
                // your logic
                sendReactionToMessage(
                  reaction: reaction,
                  messageID: message.messageID,
                );
              },

              onContextMenuTap: (item) {
                Navigator.pop(context);

                final uid = context
                    .read<AuthenticationProvider>()
                    .userModel!
                    .uid;

                switch (item) {
                  case "Edit":
                    context.read<ChatProvider>().setEditingMessage(message);
                    break;

                  case "Reply":
                    final messageReply = MessageReplyModel(
                      message: message.message,
                      senderUID: message.senderUID,
                      senderName: message.senderName,
                      senderImage: message.senderImage,
                      messageType: message.messageType,
                      isMe: isMe,
                      messageID: message.messageID
                    );
                    context.read<ChatProvider>().setMessageReplyModel(
                      messageReply,
                    );
                    break;

                  case "Copy":
                    Clipboard.setData(ClipboardData(text: message.message));
                    showSnackBar(context, "Message copied to clipboard");
                    break;

                  case "Delete":
                    showDeleteBottomSheet(
                      context: context,
                      message: message,
                      currentUID: uid,
                      contactUID: widget.contactUID,
                      chatProvider: context.read<ChatProvider>(),
                    );
                    break;
                }
              },
              onOpenEmojiPicker: () {
                showEmojiContainer(messageID: message.messageID);
              },
            ),
          ],
        );
      },
    );
  }

  // void showReactionsOverlay({
  //   required BuildContext context,
  //   required MessageModel message,
  //   required bool isMyMessage,
  // }) {

  //   final overlay = Overlay.of(context);

  //   late OverlayEntry entry;

  //   entry = OverlayEntry(
  //     builder: (context) {

  //       return GestureDetector(

  //         onTap: (){
  //           entry.remove();
  //         },

  //         child: Material(
  //           color: Colors.black54,

  //           child: SafeArea(

  //             child: Stack(

  //               children: [

  //                 Center(
  //                   child: TweenAnimationBuilder(

  //                     duration: Duration(milliseconds:200),
  //                     tween: Tween(begin:.85,end:1),

  //                     builder:(context,value,child){

  //                       return Transform.scale(
  //                         scale:value.toDouble(),
  //                         child: child,
  //                       );
  //                     },

  //                     child: ReactionsContextMenu(
  //                       isMyMessage: isMyMessage,
  //                       message: message,
  //                     ),
  //                   ),
  //                 ),

  //               ],
  //             ),
  //           ),
  //         ),
  //       );
  //     },
  //   );

  //   overlay.insert(entry);
  // }

  String formatFullDate(DateTime date) {
    return "${date.day} ${_monthName(date.month)} ${date.year}";
  }

  String _monthName(int month) {
    const months = [
      "",
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec",
    ];
    return months[month];
  }

  void sendReactionToMessage({
    required String reaction,
    required String messageID,
  }) {
    //get the sender UID

    final senderUID = context.read<AuthenticationProvider>().userModel!.uid;

    context.read<ChatProvider>().sendReactionsToMessage(
      senderUID: senderUID,
      contactUID: widget.contactUID,
      messageID: messageID,
      reaction: reaction,
      groupID: widget.groupID.isNotEmpty,
    );
  }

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
void _markNewMessagesSeen(List<MessageModel> messages, String uid) {
  if (messages.isEmpty) return;

  MessageModel? latestIncoming;

  for (final msg in messages) {
    if (msg.senderUID != uid && !msg.isSeen) {
      if (latestIncoming == null ||
          msg.timeSent!.isAfter(latestIncoming.timeSent!)) {
        latestIncoming = msg;
      }
    }
  }

  if (latestIncoming != null) {
    context.read<ChatProvider>().setMessageStatus(
      currentuserID: uid,
      contactUID: widget.contactUID,
      messageID: latestIncoming.messageID,
      isSeenByList: latestIncoming.isSeenBy,
      isGroupChat: widget.groupID.isNotEmpty,
    );
  }
}
void _loadMessagesGradually() async {
  const chunkSize = 8; // 🔥 tweak this (6–10 best)

  while (_visibleCount < _allMessages.length) {
    await Future.delayed(const Duration(milliseconds: 16)); // 1 frame

    if (!mounted) return;

    setState(() {
      _visibleCount = (_visibleCount + chunkSize)
          .clamp(0, _allMessages.length);
    });
  }
}


  @override
  Widget build(BuildContext context) {
    debugPrint("💬 ChatList BUILD at ${DateTime.now()}");
    final uid = context.read<AuthenticationProvider>().userModel!.uid;

if(!_ready){
  return SizedBox();

}
    return Selector<ChatProvider,List<MessageModel>>(
      selector: (_, provider) => provider.messages,

      builder: (_,messagesList, __) {
        // final provider = context.watch<ChatProvider>();
// final messagesList = provider.messages;
        // final messagesList = provider.messages;

       
//        if (provider.isChatLoading) {
//   return Center(
//     child: CircularProgressIndicator(
//       color: Colors.white30,
//     ),
//   );
// }

if (messagesList.isEmpty) {
  return Center(
    child: Text(""),
  );
} 

          if (messagesList.isNotEmpty) {
  Future.microtask(() {
    _markNewMessagesSeen(messagesList, uid);
  });
}
          return GroupedListView<dynamic, DateTime>(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              reverse: true,
              controller: _scrollController,
              physics: const ClampingScrollPhysics(),
              elements: messagesList,
              groupBy: (element) {
                return DateTime(
                  element.timeSent!.year,
                  element.timeSent!.month,
                  element.timeSent!.day,
                );
              },
              groupHeaderBuilder: (dynamic groupedByValue) =>
                  SizedBox(height: 40, child: buildDateTime(groupedByValue)),
              itemBuilder: (context, dynamic element) {
                final padding = element.reactions.isEmpty ? 0.0 : 14.0;
                final message = element as MessageModel;
            
                final isMe = element.senderUID == uid;
                return KeyedSubtree(
                  // key: ValueKey(message.messageID),
                  key: _messageKeys.putIfAbsent(
  message.messageID,
  () => GlobalKey(),
),
                  child: Stack(
                        children: [
                          InkWell(
                            onLongPress: () {
                              showReactionsDialog(message: element, isMe: isMe);
                            },
                            child: Padding(
                              padding:  EdgeInsets.symmetric(vertical: padding),
                              child: MessageWidget(
                                message: element,
                                onRightSwipe: () {
                                  // Set the message reply to true
                                  final messageReply = MessageReplyModel(
                                    message: element.message,
                                    senderUID: element.senderUID,
                                    senderName: element.senderName,
                                    senderImage: element.senderImage,
                                    messageType: element.messageType,
                                    isMe: isMe,
                                    messageID: message.messageID
                                  );
                                  context.read<ChatProvider>().setMessageReplyModel(
                                    messageReply,
                                  );
                                },
                                isViewOnly: false,
                                isMe: isMe,
                                isGroupChat : widget.groupID.isNotEmpty,
                                onReplyTap: (){
                                    // scrollToMessage(message.repliedMessageID, messagesList);
                                    scrollToMessage(message.repliedMessageID);
                                },
                              ),
                            ),
                          ),
                          isMe ?
                          Positioned(
                            bottom:0 ,
                            right:15,
            
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: 8,
            
                                ),
                                child: StackedReactionsWidget(
                                  message: element,
                                  size: 15,
                                  onTap: (){
                                    //show bottom sheet with list of people who reacted
                                  }
                                    )
            
                            )) :  Positioned(
                            bottom: -2,
                            left: -25,
            
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: 8,
            
                                ),
                                child: StackedReactionsWidget(
                                  message: element,
                                  size: 15,
                                  onTap: (){
                                    //show bottom sheet with list of people who reacted
                                  }
                                    )
            
                            ))
                        ],
            
                      ),
                );
            
              },
              groupComparator: (value1, value2) => value2.compareTo(value1),
              itemComparator: (item1, item2) {
                var firstTime = item1.timeSent;
            
                var secondTime = item2.timeSent;
            
                return secondTime!.compareTo(firstTime);
              },
              // optional
              useStickyGroupSeparators: false, // optional
              floatingHeader: false, // optional
              order: GroupedListOrder.ASC, // optional
              // footer: Text("Widget at the bottom of list"), // optional
            );

          // return Column(
          //   children: [
          //     /// CHAT STARTED HEADER
          //     Container(
          //       padding: const EdgeInsets.symmetric(
          //         vertical: 6,
          //         horizontal: 12,
          //       ),
          //       margin: const EdgeInsets.only(top: 10, bottom: 6),
          //       decoration: BoxDecoration(
          //         color: Theme.of(context).colorScheme.surfaceVariant,
          //         borderRadius: BorderRadius.circular(20),
          //       ),
          //       child: Text(
          //         "Chat started on ${formatFullDate(messagesList.first.timeSent!)}",
          //         style: GoogleFonts.geistMono(
          //           fontSize: 12,
          //           fontWeight: FontWeight.w400,
          //         ),
          //       ),
          //     ),

          //     Expanded(
          //       child: ListView.builder(
          //         // controller: _scrollController,
          //         physics: const BouncingScrollPhysics(),
          //         reverse: true,
          //         cacheExtent: 800,
          //         itemExtent: null,
          //         addAutomaticKeepAlives: false,
          //         addRepaintBoundaries: true,
          //         addSemanticIndexes: false,

          //         // cacheExtent: 1000,
          //         keyboardDismissBehavior:
          //             ScrollViewKeyboardDismissBehavior.onDrag,
          //         itemCount: messagesList.length,
          //         itemBuilder: (context, index) {
          //           final message =
          //               messagesList[messagesList.length - 1 - index];
          //           final isMe = message.senderUID == uid;

          //           final padding = message.reactions.isEmpty ? 0.0 : 14.0;

          //           /// FIXED DATE HEADER LOGIC FOR REVERSE LIST
          //           bool showDateHeader = false;

          //           if (index == 0) {
          //             showDateHeader = true;
          //           } else {
          //             final previousMessage =
          //                 messagesList[messagesList.length - index];

          //             final current = message.timeSent!;
          //             final previous = previousMessage.timeSent!;

          //             if (current.day != previous.day ||
          //                 current.month != previous.month ||
          //                 current.year != previous.year) {
          //               showDateHeader = true;
          //             }
          //           }

          //           return Column(
          //             mainAxisSize: MainAxisSize.min,
          //             children: [
          //               /// DATE HEADER
          //               if (showDateHeader)
          //                 Padding(
          //                   padding: const EdgeInsets.symmetric(vertical: 10),
          //                   child: buildDateTime(message),
          //                 ),

          //               /// MESSAGE BUBBLE
          //               KeyedSubtree(
          //                 key: ValueKey(message.messageID),
          //                 child: Stack(
          //                   children: [
          //                     GestureDetector(
          //                       onLongPress: () {
          //                         showReactionsDialog(
          //                           message: message,
          //                           isMe: isMe,
          //                         );
          //                       },

          //                       child: Padding(
          //                         padding: EdgeInsets.symmetric(
          //                           vertical: padding,
          //                         ),

          //                         child: RepaintBoundary(
          //                           child: MessageWidget(
          //                             message: message,
          //                             isViewOnly: false,
          //                             isMe: isMe,
          //                             isGroupChat: widget.groupID.isNotEmpty,

          //                             onRightSwipe: () {
          //                               final messageReply = MessageReplyModel(
          //                                 message: message.message,
          //                                 senderUID: message.senderUID,
          //                                 senderName: message.senderName,
          //                                 senderImage: message.senderImage,
          //                                 messageType: message.messageType,
          //                                 isMe: isMe,
          //                               );

          //                               context
          //                                   .read<ChatProvider>()
          //                                   .setMessageReplyModel(messageReply);
          //                             },
          //                           ),
          //                         ),
          //                       ),
          //                     ),

          //                     /// REACTIONS POSITION
          //                     isMe
          //                         ? Positioned(
          //                             bottom: 0,
          //                             right: 15,
          //                             child: StackedReactionsWidget(
          //                               message: message,
          //                               size: 15,
          //                               onTap: () {},
          //                             ),
          //                           )
          //                         : Positioned(
          //                             bottom: -2,
          //                             left: -25,
          //                             child: StackedReactionsWidget(
          //                               message: message,
          //                               size: 15,
          //                               onTap: () {},
          //                             ),
          //                           ),
          //                   ],
          //                 ),
          //               ),
          //             ],
          //           );
          //         },
          //       ),
          //     ),
          //   ],
          // );
        }
    
       
      ,
    );
  }
}

