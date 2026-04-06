// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:provider/provider.dart';
// import 'package:social/models/user_model.dart';
// import 'package:social/providers/authentication_provider.dart';
// import 'package:social/providers/chat_provider.dart';
// import 'package:social/utlities/Constants.dart';
// import 'package:social/utlities/global_methods.dart';
// import 'package:timeago/timeago.dart' as timeago;

// class ChatAppBar extends StatefulWidget {
//   const ChatAppBar({super.key, required this.contactUID});

//   final String contactUID;

//   @override
//   State<ChatAppBar> createState() => _ChatAppBarState();
// }

// class _ChatAppBarState extends State<ChatAppBar> {

//   @override
//   void initState() {
//     super.initState();

//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       context.read<AuthenticationProvider>().setUserOnline(true);
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       children: [

//         /// USER INFO STREAM
//         Expanded(
//           child: _UserInfo(contactUID: widget.contactUID),
//         ),

//         /// ACTION BUTTONS (STATIC)
//         const _CallActions(),
//       ],
//     );
//   }
// }

// class _UserInfo extends StatelessWidget {
//   const _UserInfo({required this.contactUID});

//   final String contactUID;

//   @override
//   Widget build(BuildContext context) {

//     final authProvider = context.read<AuthenticationProvider>();
//     final currentUser = authProvider.userModel;

//     return StreamBuilder<DocumentSnapshot>(
//       stream: authProvider.userStream(userID: contactUID),
//       builder: (context, snapshot) {

//         if (!snapshot.hasData) {
//           return const SizedBox(height: 40);
//         }

//         final userModel = UserModel.fromMap(
//           snapshot.data!.data() as Map<String, dynamic>,
//         );

//         final lastSeen = DateTime.fromMillisecondsSinceEpoch(
//           int.parse(userModel.lastSeen),
//         );

//         return InkWell(
//           borderRadius: BorderRadius.circular(40),
//           onTap: () {
//             Navigator.pushNamed(
//               context,
//               Constants.profileScreen,
//               arguments: userModel.uid,
//             );
//           },
//           child: Row(
//             children: [

//               userImageWidget(
//                 imageURL: userModel.image,
//                 radius: 22,
//                 onTap: () {},
//               ),

//               const SizedBox(width: 12),

//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   mainAxisSize: MainAxisSize.min,
//                   children: [

//                     Text(
//                       userModel.name,
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                       style: GoogleFonts.openSans(
//                         fontSize: 16,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),

//                     const SizedBox(height: 2),

//                     _TypingStatus(
//                       contactUID: userModel.uid,
//                       currentUID: currentUser!.uid,
//                       isOnline: userModel.isOnline,
//                       lastSeen: lastSeen,
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }
// }

// class _TypingStatus extends StatelessWidget {
//   const _TypingStatus({
//     required this.contactUID,
//     required this.currentUID,
//     required this.isOnline,
//     required this.lastSeen,
//   });

//   final String contactUID;
//   final String currentUID;
//   final bool isOnline;
//   final DateTime lastSeen;

//   @override
//   Widget build(BuildContext context) {

//     return StreamBuilder<bool>(
//       stream: context.read<ChatProvider>().getTypingStream(
//         currentUID: currentUID,
//         contactUID: contactUID,
//       ),
//       builder: (context, snapshot) {

//         final isTyping = snapshot.data ?? false;

//         final statusText = isTyping
//             ? "Typing..."
//             : isOnline
//                 ? "Online"
//                 : "Last seen ${timeago.format(lastSeen)}";

//         return Row(
//           children: [

//             Container(
//               width: 6,
//               height: 6,
//               decoration: BoxDecoration(
//                 color: isOnline ? Colors.blue : Colors.grey,
//                 shape: BoxShape.circle,
//               ),
//             ),

//             const SizedBox(width: 6),

//             Expanded(
//               child: Text(
//                 statusText,
//                 maxLines: 1,
//                 overflow: TextOverflow.ellipsis,
//                 style: GoogleFonts.openSans(
//                   fontSize: 12,
//                   color: isTyping ? Colors.blue : Colors.grey.shade600,
//                   fontWeight:
//                       isTyping ? FontWeight.w600 : FontWeight.normal,
//                 ),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }
// }

// class _CallActions extends StatelessWidget {
//   const _CallActions();

//   @override
//   Widget build(BuildContext context) {

//     return Row(
//       mainAxisSize: MainAxisSize.min,
//       children: [

//         IconButton(
//           splashRadius: 22,
//           icon: const Icon(Icons.call_outlined),
//           onPressed: () {},
//         ),

//         IconButton(
//           splashRadius: 22,
//           icon: const Icon(Icons.videocam_outlined),
//           onPressed: () {},
//         ),

//         PopupMenuButton<String>(
//           icon: const Icon(Icons.more_vert),
//            position: PopupMenuPosition.under, 
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(12),
//           ),
//           itemBuilder: (context) => const [

//             PopupMenuItem(
//               value: "profile",
//               child: Text("View Profile"),
//             ),

//             PopupMenuItem(
//               value: "clear",
//               child: Text("Clear Chat"),
//             ),

//             PopupMenuItem(
//               value: "block",
//               child: Text("Block User"),
//             ),
//           ],
//         ),
//       ],
//     );
//   }
// }

import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:social/models/user_model.dart';
import 'package:social/providers/authentication_provider.dart';
import 'package:social/providers/chat_provider.dart';
import 'package:social/utlities/Constants.dart';
import 'package:social/utlities/global_methods.dart';
import 'package:timeago/timeago.dart' as timeago;

class ChatAppBar extends StatelessWidget {
  final String contactUID;
  const ChatAppBar({super.key, required this.contactUID});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _UserInfo(contactUID: contactUID)),
        const _CallActions(),
      ],
    );
  }
}

/// ================= USER INFO =================

class _UserInfo extends StatelessWidget {
  final String contactUID;
  const _UserInfo({required this.contactUID});

  static final nameStyle = GoogleFonts.mavenPro(
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthenticationProvider>();

    return StreamBuilder<DocumentSnapshot>(
      stream: auth.userStream(userID: contactUID),
      builder: (context, snap) {
        // if (!snap.hasData) return const SizedBox(height: 40);
        final typing = snap.data ?? false;
        if (!snap.hasData) {
  return Row(
    children: [
      CircleAvatar(radius: 22, backgroundColor: Colors.grey),
      SizedBox(width: 12),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(width: 100, height: 12, color: Colors.grey),
          SizedBox(height: 4),
          Container(width: 60, height: 10, color: Colors.grey),
        ],
      ),
    ],
  );
}

        final user = UserModel.fromMap(
          snap.data!.data() as Map<String, dynamic>,
        );

        return InkWell(
          borderRadius: BorderRadius.circular(40),
          onTap: () {
            Navigator.pushNamed(
              context,
              Constants.profileScreen,
              arguments: user.uid,
            );
          },
          child: Row(
            children: [
              userImageWidget(
                imageURL: user.image,
                radius: 22,
                onTap: () {},
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _NameAndStatus(user: user),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// ================= NAME + STATUS =================

class _NameAndStatus extends StatefulWidget {
  final UserModel user;
  const _NameAndStatus({required this.user});

  @override
  State<_NameAndStatus> createState() => _NameAndStatusState();
}

class _NameAndStatusState extends State<_NameAndStatus> {
  String lastSeenText = "";
  Timer? timer;

  static final statusStyle = GoogleFonts.openSans(
    fontSize: 12,
    color: Colors.grey,
  );

  @override
  void initState() {
    super.initState();
    _updateLastSeen();

    timer = Timer.periodic(
      const Duration(minutes: 1),
      (_) => _updateLastSeen(),
    );
  }

  void _updateLastSeen() {
    final lastSeen = DateTime.fromMillisecondsSinceEpoch(
      int.parse(widget.user.lastSeen),
    );
    setState(() {
      lastSeenText = timeago.format(lastSeen);
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthenticationProvider>();
    final currentUID = auth.userModel!.uid;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.user.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: _UserInfo.nameStyle,
        ),
        const SizedBox(height: 2),
        _TypingStatus(
          contactUID: widget.user.uid,
          currentUID: currentUID,
          isOnline: widget.user.isOnline,
          lastSeenText: lastSeenText,
        ),
      ],
    );
  }
}

/// ================= TYPING STATUS =================

class _TypingStatus extends StatelessWidget {
  final String contactUID;
  final String currentUID;
  final bool isOnline;
  final String lastSeenText;

  const _TypingStatus({
    required this.contactUID,
    required this.currentUID,
    required this.isOnline,
    required this.lastSeenText,
  });

  static final typingStyle = GoogleFonts.openSans(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: Colors.blue,
  );

  static final normalStyle = GoogleFonts.openSans(
    fontSize: 12,
    color: Colors.grey,
  );

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: context.read<ChatProvider>().getTypingStream(
        currentUID: currentUID,
        contactUID: contactUID,
      ),
      builder: (context, snap) {
        final typing = snap.data ?? false;

        return Row(
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: isOnline ? Colors.blue : Colors.grey,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                typing
                    ? "Typing..."
                    : isOnline
                        ? "Online"
                        : "Last seen $lastSeenText",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: typing ? typingStyle : normalStyle,
              ),
            ),
          ],
        );
      },
    );
  }
}


/// ================= STATIC ACTIONS =================

class _CallActions extends StatelessWidget {
  const _CallActions();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const IconButton(
          splashRadius: 22,
          icon: Icon(Icons.call_outlined),
          onPressed: null,
        ),
        const IconButton(
          splashRadius: 22,
          icon: Icon(Icons.videocam_outlined),
          onPressed: null,
        ),
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert),
          position: PopupMenuPosition.under,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          itemBuilder: (context) => const [
            PopupMenuItem(value: "profile", child: Text("View Profile")),
            PopupMenuItem(value: "clear", child: Text("Clear Chat")),
            PopupMenuItem(value: "block", child: Text("Block User")),
          ],
        ),
      ],
    );
  }
}