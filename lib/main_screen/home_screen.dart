import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:audioplayers/audioplayers.dart' hide AVAudioSessionCategory;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';
import 'package:provider/provider.dart';
import 'package:social/main_screen/create_group_screen.dart';
import 'package:social/main_screen/incoming_call_screen.dart';
import 'package:social/main_screen/my_chats_screen.dart';
import 'package:social/main_screen/groups_screen.dart';
import 'package:social/main_screen/people_screen.dart';
import 'package:social/main_screen/settings_screen.dart';
import 'package:social/models/call_model.dart';
import 'package:social/providers/authentication_provider.dart';
import 'package:social/providers/chat_provider.dart';
import 'package:social/providers/group_provider.dart';
import 'package:social/utlities/Constants.dart';
import 'package:social/utlities/global_methods.dart';
import 'package:social/widgets/chat_local_storage.dart';
import 'package:social/widgets/chat_runtime.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with WidgetsBindingObserver, TickerProviderStateMixin {
  final PageController _pageController = PageController(initialPage: 0);
  int currentIndex = 0;
  final Set<String> initializedChats = {};
  DateTime? lastSoundTime;
  // final player = AudioPlayer();
  // late final AudioPlayer notificationPlayer;
  List<String> mutedChats = [];
  final Set<String> initializedMessageListeners = {};

  final Set<String> processedMessageIds = {};

 
  final List<Widget> _pages = [
    MyChatsScreen(),
    GroupsScreen(),
    PeopleScreen(),
    SettingsScreen(),
  ];
  StreamSubscription? callSubscription;
  StreamSubscription? messageSubscription;


@override
void initState() {
  super.initState();

  WidgetsBinding.instance.addObserver(this);

  loadMutedChats();

//     notificationPlayer = AudioPlayer();

//   notificationPlayer.setPlayerMode(PlayerMode.lowLatency);

// setupAudioSession();

 context.read<ChatProvider>().initAudioSession();
  // listenNewMessages();

  WidgetsBinding.instance.addPostFrameCallback((_) {
    requestContactsPermission();
  });
}

Future<void> setupAudioSession() async {
  final session = await AudioSession.instance;

  await session.configure(
    AudioSessionConfiguration(
      avAudioSessionCategory: AVAudioSessionCategory.ambient, // iOS
      avAudioSessionCategoryOptions:
          AVAudioSessionCategoryOptions.mixWithOthers,

      androidAudioAttributes: const AndroidAudioAttributes(
        contentType: AndroidAudioContentType.sonification,
        usage: AndroidAudioUsage.notification,
      ),

      androidAudioFocusGainType: AndroidAudioFocusGainType.gainTransientMayDuck,
      androidWillPauseWhenDucked: false,
    ),
  );
}




Future<void> loadMutedChats() async {
  mutedChats = await ChatLocalStorage.getMutedChats();
}

  void listenIncomingCalls() {
    final currentUser = context.read<AuthenticationProvider>().userModel;

    callSubscription = FirebaseFirestore.instance
        .collection("calls")
        .where("receiverUID", isEqualTo: currentUser!.uid)
        .where("status", isEqualTo: "ringing")
        .snapshots()
        .listen((snapshot) {
          if (snapshot.docs.isEmpty) return;

          final call = CallModel.fromMap(snapshot.docs.first.data());

          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => IncomingCallScreen(call: call)),
          );
        });
  }

  Future<void> requestContactsPermission() async {
    bool granted = await FlutterContacts.requestPermission();

    print("CONTACT PERMISSION RESULT: $granted");

    if (!granted) {
      print("Contacts permission denied");
    }
  }

  void listenNewMessages() {
    final currentUser = context.read<AuthenticationProvider>().userModel!;

    debugPrint("🔊 MESSAGE LISTENER STARTED for user: ${currentUser.uid}");

    messageSubscription = FirebaseFirestore.instance
        .collection("users")
        .doc(currentUser.uid)
        .collection("chats")
        .snapshots()
        .listen((chatSnapshot) {
          debugPrint(
            "📂 CHAT SNAPSHOT RECEIVED: ${chatSnapshot.docs.length} chats",
          );

          for (var chatDoc in chatSnapshot.docs) {
  final chatId = chatDoc.id;
  final chatData = chatDoc.data();

  if (initializedChats.contains(chatId)) continue;

  initializedChats.add(chatId);

  // final bool isMuted = chatData["muted"] ?? false;

 

            debugPrint("👂 Attaching message listener to chat: $chatId");

            chatDoc.reference
                .collection("messages")
                .orderBy("timeSent", descending: true)
                .limit(1)
                .snapshots()
                .listen((snapshot) async {
                  debugPrint("💬 Message snapshot fired for chat: $chatId");

                  if (!initializedMessageListeners.contains(chatId)) {
  initializedMessageListeners.add(chatId);

  debugPrint("⛔ FIRST MESSAGE SNAPSHOT SKIPPED for chat: $chatId");
  return;
}

                  if (snapshot.docs.isEmpty) {
                    debugPrint("⚠️ No messages found for chat: $chatId");
                    return;
                  }

                  final message = snapshot.docs.first.data();

                  debugPrint("📩 New message detected:");
                  debugPrint("   senderUID: ${message["senderUID"]}");
                  debugPrint("   message: ${message["message"]}");

                  if (message["senderUID"] == currentUser.uid) {
                    debugPrint("🙅 Ignoring own message");
                    return;
                  }
                  

if (mutedChats.contains(chatId)) {
  return;
}

// if (currentOpenChatID == chatId) {
//   return;
// }

if (isNavigatingToChat) return;

if (activeChatID.value == chatId) {
  debugPrint("🔕 Chat open → skip sound");
  return;
}

                  debugPrint("🔔 PLAYING NOTIFICATION SOUND");

                
                  /// prevent rapid duplicate sounds
                  if (lastSoundTime != null &&
                      DateTime.now().difference(lastSoundTime!) <
                          const Duration(milliseconds: 800)) {
                    debugPrint("🔇 Sound skipped (too soon)");
                    return;
                  }

                  lastSoundTime = DateTime.now();

                  debugPrint("🔔 PLAYING NOTIFICATION SOUND");

                //  await player.stop();
                });
          }
        });
  }

  @override
  void dispose() {
    _pageController.dispose();
    
    WidgetsBinding.instance.removeObserver(this);
    // callSubscription?.cancel();
    // notificationPlayer.dispose();
    messageSubscription?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        print("App is in foreground");
        context.read<AuthenticationProvider>().updateUserStatus(value: true);
        break;
      case AppLifecycleState.hidden:
      case AppLifecycleState.inactive:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        print("App is detached");
        context.read<AuthenticationProvider>().updateUserStatus(value: false);
        break;
    }
    super.didChangeAppLifecycleState(state);
  }

  @override
  Widget build(BuildContext context) {
    // final authProvider = context.watch<AuthenticationProvider>();
    

    return Scaffold(
      // appBar: AppBar(title:  Text('Social',style: GoogleFonts.mavenPro(
      //   color: Colors.blue[800],
      //   fontWeight: FontWeight.w500
      // ),)),
      appBar: currentIndex == 2
    ? null
    : AppBar(
        title: Text(
          'Social',
          style: GoogleFonts.mavenPro(
            color: Colors.blue[800],
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      body: Stack(
        children: [
          /// Pages
          PageView(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                currentIndex = index;
              });
            },
            children: _pages,
          ),

          /// Floating Navigation
         Positioned(
  left: 20,
  right: 20,
  bottom: 10,
  child: SafeArea(
    child: floatingNavBar(),
  ),
),
        ],
      ),
      floatingActionButton: currentIndex == 1
          ? Padding(
              padding: EdgeInsets.only(
  bottom: MediaQuery.of(context).padding.bottom + 60,
),
              child: FloatingActionButton(
                onPressed: () {
                  context
                      .read<GroupProvider>()
                      .clearGroupMembersList()
                      .whenComplete(() {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => CreateGroupScreen(),
                          ),
                        );
                      });
                },
                child: Icon(Icons.group_add_sharp),
              ),
            )
          : currentIndex == 2
          ? Padding(
            padding: EdgeInsets.only(
  bottom: MediaQuery.of(context).padding.bottom + 60,
),
              child: FloatingActionButton(
                onPressed: () {
                  showMaterialModalBottomSheet(
                    context: context,
                    builder: (context) => Container(),
                  );
                },
                child: Icon(Icons.person_add),
              ),
            )
          : null,
    );
  }

  Widget navItem(IconData outlineIcon, IconData filledIcon, int index) {
    final isSelected = currentIndex == index;

    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () {
        _pageController.jumpToPage(index);

        setState(() {
          currentIndex = index;
        });
      },
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue[900] : Colors.transparent,
          shape: BoxShape.circle,
        ),
        child: Icon(
          isSelected ? filledIcon : outlineIcon,
          color: isSelected
              ? Colors.white
              : isDarkMode
              ? Colors.white
              : Colors.black,
          size: 24,
        ),
      ),
    );
  }

 Widget profileNavItem() {
  // final user = context.watch<AuthenticationProvider>().userModel!;
final userImage = context.select<AuthenticationProvider, String?>(
  (provider) => provider.userModel?.image,
);
  final userID = context.read<AuthenticationProvider>().userModel!.uid;
  return GestureDetector(
    onTap: () {
      Navigator.pushNamed(
        context,
        Constants.profileScreen,
        arguments: userID,
      );
    },
    child: Container(
      padding: EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: CircleAvatar(
  radius: 13,
  backgroundColor: Colors.grey[200],
  backgroundImage: userImage != null
      ? CachedNetworkImageProvider(userImage)
      : null,
  child: userImage == null
      ? Icon(Icons.person, size: 16)
      : null,
)
    ),
  );
}



  Widget floatingNavBar() {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Container(
      height: 55,
      decoration: BoxDecoration(
        color: isDarkMode
            ? Colors.white.withOpacity(0.2)
            : Colors.white54.withOpacity(0.4),
        borderRadius: BorderRadius.circular(35),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          navItem(
            CupertinoIcons.chat_bubble_2,
            CupertinoIcons.chat_bubble_2_fill,
            0,
          ),
          navItem(CupertinoIcons.group, CupertinoIcons.group_solid, 1),
          navItem(CupertinoIcons.globe, CupertinoIcons.globe, 2),
          navItem(CupertinoIcons.settings, CupertinoIcons.settings_solid, 3),
          profileNavItem(),
        ],
      ),
    );
  }
}
