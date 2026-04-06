import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:social/providers/authentication_provider.dart';
import 'package:social/providers/chat_provider.dart';
import 'package:social/utlities/Constants.dart';
import 'package:social/utlities/assets_manager.dart';
import 'package:social/widgets/bottom_chat_field.dart';
import 'package:social/widgets/chat_app_bar.dart';
import 'package:social/widgets/chat_list.dart';
import 'package:social/widgets/chat_runtime.dart';
import 'package:social/widgets/group_chat_app_bar.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  // late String contactUID;
  // late String contactName;
  // late String contactImage;
  // late String groupID;

  String contactUID = "";
String contactName = "";
String contactImage = "";
String groupID = "";

   bool isGroupChat = false;
   String chatID = "";

bool _initialized = false;

late ChatProvider chatProvider;


@override
void initState() {
  super.initState();

  // WidgetsBinding.instance.addTimingsCallback((timings) {
  //   for (var t in timings) {
  //     debugPrint(
  //       "🖼 Frame: build=${t.buildDuration.inMilliseconds}ms "
  //       "raster=${t.rasterDuration.inMilliseconds}ms",
  //     );
  //   }
  // });
  
}

@override
void didChangeDependencies() {
  super.didChangeDependencies();


debugPrint("🟡 didChangeDependencies called");

final startTime = DateTime.now();
debugPrint("⏱ ChatScreen init start: $startTime");
 if (_initialized) return;
  _initialized = true;

//     final arguments =
//         ModalRoute.of(context)!.settings.arguments as Map?;

//         if (arguments == null) {
//   debugPrint("❌ No arguments passed to ChatScreen");
//   return;
// }

// if (contactUID.isEmpty && groupID.isEmpty) {
//   debugPrint("❌ Invalid navigation data");
//   return;
// }

//     contactUID = arguments[Constants.contactUID] ?? "";
//     contactName = arguments[Constants.contactName] ?? "";
//     contactImage = arguments[Constants.contactImage] ?? "";
//     groupID = arguments[Constants.groupID];

final arguments =
    ModalRoute.of(context)!.settings.arguments as Map?;

if (arguments == null) {
  debugPrint("❌ No arguments passed to ChatScreen");
  return;
}

// ✅ FIRST assign values
contactUID = arguments[Constants.contactUID] ?? "";
contactName = arguments[Constants.contactName] ?? "";
contactImage = arguments[Constants.contactImage] ?? "";
groupID = arguments[Constants.groupID] ?? "";

// ✅ THEN validate
if (contactUID.isEmpty && groupID.isEmpty) {
  debugPrint("❌ Invalid navigation data");
  return;
}

    isGroupChat = groupID.isNotEmpty;

    chatProvider = context.read<ChatProvider>();

    final myUID =
        context.read<AuthenticationProvider>().userModel!.uid;

    if (isGroupChat) {
      chatID = groupID;
    } else {
      final sorted = [myUID, contactUID]..sort();
      chatID = sorted.join("_");
    }

    // WidgetsBinding.instance.addPostFrameCallback((_) {

    //   /// ⭐ ACTIVE CHAT STATE
    //   activeChatID.value = chatID;

    //   /// ⭐ START LISTENER SAFELY
    //   context.read<ChatProvider>().listenMessages(
    //     userID: myUID,
    //     contactUID: contactUID,
    //     groupID: groupID,
    //   );
    // });

   WidgetsBinding.instance.addPostFrameCallback((_) {
  debugPrint("🟢 First frame rendered");

  if (!mounted) return;

  debugPrint("🎧 Starting listenMessages");

  activeChatID.value = chatID;

  chatProvider.listenMessages(
    userID: myUID,
    contactUID: contactUID,
    groupID: groupID,
  );
});
  
}


// @override
// void didChangeDependencies() {
//   super.didChangeDependencies();

//   if (!_initialized) {
//     final arguments =
//         ModalRoute.of(context)!.settings.arguments as Map;

//     contactUID = arguments[Constants.contactUID];
//     contactName = arguments[Constants.contactName];
//     contactImage = arguments[Constants.contactImage];
//     groupID = arguments[Constants.groupID];

//     isGroupChat = groupID.isNotEmpty;

//     final myUID =
//         context.read<AuthenticationProvider>().userModel!.uid;

//     /// 🔥 FIX CHAT ID
//     if (isGroupChat) {
//       chatID = groupID;
//     } else {
//       final sorted = [myUID, contactUID]..sort();
//       chatID = sorted.join("_");
//     }

//     // currentOpenChatID = chatID;   // ⭐⭐⭐ ADD THIS
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//   activeChatID.value = chatID;
// });

//     /// ⭐⭐⭐ ADD THIS HERE
//     context.read<ChatProvider>().listenMessages(
//       userID: myUID,
//       contactUID: contactUID,
//       groupID: groupID,
//     );

//     _initialized = true;
//   }
// }

@override
void dispose() {
  // currentOpenChatID = null;
  activeChatID.value = null;
  // context.read<ChatProvider>().stopListeningMessages();
  chatProvider.stopListeningMessages();
  super.dispose();
}

  @override
  Widget build(BuildContext context) {
    //  debugPrint("🔥 ChatScreen BUILD");
    debugPrint("🔥 ChatScreen BUILD at ${DateTime.now()}");
    final isDarkMode =
        Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        titleSpacing: 0,
        title: isGroupChat
            ? GroupChatAppBar(groupID: groupID)
            : ChatAppBar(contactUID: contactUID),
      ),
      // appBar: AppBar(

      // ),
     body: Stack(
  children: [
    /// 🟢 WALLPAPER (NO STRETCH / NO RELAYOUT)
     
    Positioned.fill(
      child: DecoratedBox(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(
              isDarkMode
                  ? AssetsManager.chatBackgroundDark
                  : AssetsManager.chatBackgroundLight,
            ),
            fit: BoxFit.cover,
          ),
        ),
      ),
    ),
    Positioned.fill(
      child: ColoredBox(
        color: isDarkMode
            ? Colors.black.withOpacity(0.80)
            : Colors.white10.withOpacity(0.85),
      ),
    ),

    /// 🟢 OVERLAY (LIGHTWEIGHT)
   

  
    

    /// 🟢 CHAT UI
    Column(
      children: [
        /// 💬 MESSAGE LIST
        Expanded(
          child: RepaintBoundary( // prevents unnecessary redraws
            child: ChatList(
              contactUID: contactUID,
              groupID: groupID,
            ),
          ),
        ),

        /// ⌨️ INPUT FIELD
        SafeArea(
          top: false,
          child: RepaintBoundary(
            child: BottomChatField(
              contactUID: contactUID,
              contactName: contactName,
              contactImage: contactImage,
              groupID: groupID,
            ),
          ),
        ),
      ],
    ),
  ],
)
    );
  }
}