import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:provider/provider.dart';
import 'package:social/enums/enums.dart';
import 'package:social/models/last_message_model.dart';
import 'package:social/providers/authentication_provider.dart';
import 'package:social/providers/chat_provider.dart';
import 'package:social/utlities/Constants.dart';
import 'package:social/utlities/assets_manager.dart';
import 'package:social/widgets/chat_local_storage.dart';
import 'package:social/widgets/chat_message_widget.dart';
import 'package:social/widgets/chat_runtime.dart';

class MyChatsScreen extends StatefulWidget {
  const MyChatsScreen({super.key});

  @override
  State<MyChatsScreen> createState() => _MyChatsScreenState();
}

class _MyChatsScreenState extends State<MyChatsScreen> {
  ChatFilter selectedFilter = ChatFilter.all;

  List<String> mutedChats = [];
  List<String> archivedChats = [];
  // late Stream<List<LastMessageModel>> chatsStream;
  late Stream<List<LastMessageModel>> chatsStream;
  // late Stream<List<ChatRoom>> chatsStream;
  bool isLocalLoaded = false;

  @override
  void initState() {
    super.initState();
    final uid = context.read<AuthenticationProvider>().userModel!.uid;
    chatsStream = context.read<ChatProvider>().getCHatsListStream(uid);
    // chatsStream = context.read<ChatProviderLocal>().getChats(uid);
    loadLocalChatSettings();
  }

  void loadLocalChatSettings() async {
    final muted = await ChatLocalStorage.getMutedChats();
    final archived = await ChatLocalStorage.getArchivedChats();

    mutedChats = muted;
    archivedChats = archived;

    setState(() {
      isLocalLoaded = true;
    });
  }

  /// FILTER FUNCTION

List<LastMessageModel> applyFilter(List<LastMessageModel> chats) {
  final validChats =
      chats.where((c) => c.contactUID.isNotEmpty).toList();

  switch (selectedFilter) {
    case ChatFilter.unread:
      return validChats.where((c) => !c.isSeen).toList();

    case ChatFilter.muted:
      return validChats
          .where((c) => mutedChats.contains(c.contactUID))
          .toList();

    case ChatFilter.archived:
      return validChats
          .where((c) => archivedChats.contains(c.contactUID))
          .toList();

    case ChatFilter.all:
    default:
      return validChats
          .where((c) => !archivedChats.contains(c.contactUID))
          .toList();
  }
}

  // List<LastMessageModel> applyFilter(List<LastMessageModel> chats) {
  //   switch (selectedFilter) {
  //     case ChatFilter.unread:
  //       return chats.where((c) => !c.isSeen).toList();

  //     case ChatFilter.muted:
  //       return chats.where((c) => mutedChats.contains(c.contactUID)).toList();

  //     case ChatFilter.archived:
  //       return chats
  //           .where((c) => archivedChats.contains(c.contactUID))
  //           .toList();

  //     case ChatFilter.all:
  //     default:
  //       return chats
  //           .where((c) => !archivedChats.contains(c.contactUID))
  //           .toList();
  //   }
  // }

  // List<ChatRoom> applyFilter(List<ChatRoom> chats) {
  //   switch (selectedFilter) {
  //     case ChatFilter.unread:
  //       return chats.where((c) => c.unreadCount > 0).toList();

  //     case ChatFilter.muted:
  //       return chats.where((c) => mutedChats.contains(c.chatID)).toList();

  //     case ChatFilter.archived:
  //       return chats.where((c) => archivedChats.contains(c.chatID)).toList();

  //     case ChatFilter.all:
  //     default:
  //       return chats.where((c) => !archivedChats.contains(c.chatID)).toList();
  //   }
  // }

  /// FILTER CHIP
  Widget buildFilterChip(String label, ChatFilter filter, IconData icon) {
    final isSelected = selectedFilter == filter;

    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () {
          setState(() {
            selectedFilter = filter;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          decoration: BoxDecoration(
            color: isSelected
                ? Colors.blue.withOpacity(0.15)
                : Colors.grey.withOpacity(0.08),
            borderRadius: BorderRadius.circular(25),
            border: Border.all(
              color: isSelected ? Colors.blue : Colors.grey.shade600,
              width: 1.2,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 18,
                color: isSelected ? Colors.blue : Colors.grey,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: GoogleFonts.openSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.blue : Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = context.read<AuthenticationProvider>().userModel!.uid;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: Column(
          children: [
            /// SEARCH BAR
            CupertinoSearchTextField(
              placeholder: "Search",
              style: GoogleFonts.openSans(color: Colors.white),
              onChanged: (value) {
                print(value);
              },
            ),

            const SizedBox(height: 12),

            /// FILTERS
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  buildFilterChip(
                    "All",
                    ChatFilter.all,
                    Icons.chat_bubble_outline,
                  ),
                  buildFilterChip(
                    "Unread",
                    ChatFilter.unread,
                    Icons.mark_chat_unread_outlined,
                  ),
                  buildFilterChip(
                    "Mute",
                    ChatFilter.muted,
                    Icons.volume_off_outlined,
                  ),
                  buildFilterChip(
                    "Archived",
                    ChatFilter.archived,
                    Icons.archive_outlined,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            /// CHAT LIST
            Expanded(
              child: StreamBuilder<List<LastMessageModel>>(
                // child: StreamBuilder<List<ChatRoom>>(
                // stream: context.read<ChatProvider>().getCHatsListStream(uid),
                stream: chatsStream,

                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(child: Text("Something went wrong"));
                  }

                  if (!snapshot.hasData) {
                    return Center(
                      child: LoadingAnimationWidget.staggeredDotsWave(
                        color: Colors.blue,
                        size: 20,
                      ),
                    );
                  }

                  final filteredChats = applyFilter(snapshot.data!);

                  if (filteredChats.isEmpty) {
                    return const Center(child: Text("No chats found"));
                  }

                  return ListView.builder(
                    key: const PageStorageKey("chatList"),
                    physics: const BouncingScrollPhysics(),
                    addAutomaticKeepAlives: true,
                    addRepaintBoundaries: true,
                    clipBehavior: Clip.none,

                    itemCount: filteredChats.length,

                    itemBuilder: (context, index) {
                      final chat = filteredChats[index];
                      // final room = filteredChats[index];

                      return Dismissible(
                        key: ValueKey(chat.contactUID),

                        // key: ValueKey(chat.chatID),
                        direction: DismissDirection.endToStart, // right → left

                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          decoration: BoxDecoration(
                            color: Colors.blue,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          // color: Colors.blue,
                          child: const Icon(
                            Icons.archive,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),

                        onDismissed: (direction) async {
                          final isArchived = archivedChats.contains(
                            chat.contactUID,
                          );

                          if (isArchived) {
                            await ChatLocalStorage.unArchiveChat(
                              chat.contactUID,
                            );

                            setState(() {
                              archivedChats.remove(chat.contactUID);
                            });

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Chat unarchived")),
                            );
                          } else {
                            await ChatLocalStorage.archiveChat(chat.contactUID);

                            setState(() {
                              if (!archivedChats.contains(chat.contactUID)) {
                                archivedChats.add(chat.contactUID);
                              }
                            });

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  "Chat archived",
                                  style: GoogleFonts.mavenPro(fontSize: 14),
                                ),
                              ),
                            );
                          }
                        },

                        child: Material(
                          color: Theme.of(context).scaffoldBackgroundColor,
                          child: InkWell(
                            splashColor: Colors.transparent,
                            highlightColor: Colors.transparent,
                            overlayColor: MaterialStateProperty.all(
                              Colors.transparent,
                            ),
                            onLongPress: () {
                              showChatMenu(chat, uid, isDarkMode);
                              // showChatMenuRoom(room, uid, isDarkMode);
                            },
                            child: RepaintBoundary(
                              child: ChatMessageWidget(
                                chat: chat,
                                isGroup: false,
                                isMuted: mutedChats.contains(chat.contactUID),

                                // onTap: () {
                                //   isNavigatingToChat = true;

                                //   Navigator.pushNamed(
                                //     context,
                                //     Constants.chatScreen,
                                //     arguments: {
                                //       Constants.contactUID: chat.contactUID,
                                //       Constants.contactName: chat.contactName,
                                //       Constants.contactImage: chat.contactImage,
                                //       Constants.groupID: "",
                                //     },
                                //   ).then((_) {
                                //     isNavigatingToChat = false;
                                //   });
                                // },
                                onTap: () async {
                                  isNavigatingToChat = true;

                                  final isDarkMode =
                                      Theme.of(context).brightness ==
                                      Brightness.dark;

                                  // 🎯 choose correct wallpaper
                                  final image = AssetImage(
                                    isDarkMode
                                        ? AssetsManager.chatBackgroundDark
                                        : AssetsManager.chatBackgroundLight,
                                  );

                                  // 🚀 preload BEFORE navigation
                                  await precacheImage(image, context);

                                  if (!mounted) return;

                                  Navigator.pushNamed(
                                    context,
                                    Constants.chatScreen,
                                    arguments: {
                                      Constants.contactUID: chat.contactUID,
                                      Constants.contactName: chat.contactName,
                                      Constants.contactImage: chat.contactImage,
                                      Constants.groupID: "",
                                    },
                                  ).then((_) {
                                    isNavigatingToChat = false;
                                  });
                                },
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void showChatMenu(LastMessageModel chat, String uid, bool isDarkMode) {
    showModalBottomSheet(
      context: context,
      backgroundColor: isDarkMode ? Colors.black : Colors.white,
      builder: (context) {
        final isMuted = mutedChats.contains(chat.contactUID);

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            /// MUTE
            ListTile(
              leading: Icon(isMuted ? Icons.volume_up : Icons.volume_off),
              title: Text(isMuted ? "Unmute Chat" : "Mute Chat"),

              onTap: () async {
                if (isMuted) {
                  await ChatLocalStorage.unmuteChat(chat.contactUID);
                  mutedChats.remove(chat.contactUID);
                } else {
                  await ChatLocalStorage.muteChat(chat.contactUID);
                  mutedChats.add(chat.contactUID);
                }

                setState(() {});
                Navigator.pop(context);
              },
            ),

            /// DELETE CHAT
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text("Delete chat for me"),

              onTap: () async {
                Navigator.pop(context);

                context.read<ChatProvider>().deleteConversationForMe(
                  currentUID: uid,
                  contactUID: chat.contactUID,
                );
              },
            ),

            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text("Delete chat for both"),

              onTap: () async {
                Navigator.pop(context);

                context.read<ChatProvider>().deleteEntireConversationForBoth(
                  currentUID: uid,
                  contactUID: chat.contactUID,
                );
              },
            ),
          ],
        );
      },
    );
  }
}
