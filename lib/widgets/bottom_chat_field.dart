import 'dart:async';
import 'dart:io';
import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart' as emojiPicker;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sound_record/flutter_sound_record.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:social/enums/enums.dart';
import 'package:social/providers/authentication_provider.dart';
import 'package:social/providers/chat_provider.dart';
import 'package:social/providers/group_provider.dart';
import 'package:social/utlities/Constants.dart';
import 'package:social/utlities/global_methods.dart';
import 'package:social/widgets/message_reply_preview.dart';

class BottomChatField extends StatefulWidget {
  const BottomChatField({
    super.key,
    required this.contactUID,
    required this.contactName,
    required this.contactImage,
    required this.groupID,
  });

  final String contactUID;
  final String contactName;
  final String contactImage;
  final String groupID;

  @override
  State<BottomChatField> createState() => _BottomChatFieldState();
}

class _BottomChatFieldState extends State<BottomChatField> {
  late TextEditingController _textEditingController;
  late FocusNode _focusNode;
  File? finalFileImage;
  String filePath = '';
  FlutterSoundRecord? _soundRecord;

  bool isStickerMode = false;

  bool isRecording = false;

  bool isSendingAudio = false;
  DateTime? _recordStartTime;

  bool isShowEmojiPicker = false;

  double keyboardHeight = 300;

  Timer? _recordTimer;
int _recordSeconds = 0;

  Timer? typingTimer;
  bool isCurrentlyTyping = false;

  StreamSubscription<Position>? _liveLocationSub;
Timer? _liveTimer;

  ValueNotifier<bool> hasTextNotifier = ValueNotifier(false);
  late RecorderController recorderController;

  //hide emoji container

  void hideEmojiContainer() {
    setState(() {
      isShowEmojiPicker = false;
    });
  }

  //show emoji container

  void showEmojiContainer() {
    setState(() {
      isShowEmojiPicker = true;
    });
  }

  //show Keyboard

  void showKeyboard() {
    _focusNode.requestFocus();
  }

  //hide keyboard

  void hideKeyboard() {
    _focusNode.unfocus();
  }

 void _sendSmartText() {
  final text = _textEditingController.text.trim();

  if (text.isEmpty) return;

  int lineCount = '\n'.allMatches(text).length + 1;

  bool isShortText = text.length <= 25 && lineCount <= 2;

  MessageEnum type;

  if (isStickerMode && isShortText) {
    
    type = MessageEnum.textSticker;
  } else {
    type = MessageEnum.text;
  }

  _sendText(type: type);
}



@override
void initState() {
  super.initState();

  _textEditingController = TextEditingController();
  recorderController = RecorderController();
  _focusNode = FocusNode();
  _soundRecord = FlutterSoundRecord();

 
}
void handleTyping(String value) {

  final chatProvider = context.read<ChatProvider>();
  
  final currentUser =
      context.read<AuthenticationProvider>().userModel!;

  final trimmed = value.trim();

  debugPrint("⌨️ TEXT CHANGED -> '$trimmed'");

  /// USER STARTED TYPING
  if (trimmed.isNotEmpty && !isCurrentlyTyping) {

    debugPrint("🟢 USER STARTED TYPING (FIRST EVENT)");

    isCurrentlyTyping = true;

    chatProvider.setTypingStatus(
      currentUID: currentUser.uid,
      contactUID: widget.contactUID,
      isTyping: true,
    );
  }

  /// CANCEL OLD TIMER
  if (typingTimer != null) {
    debugPrint("⛔ CANCEL PREVIOUS TIMER");
    typingTimer!.cancel();
  }

  /// START NEW TIMER
  debugPrint("⏳ STARTING TYPING TIMER (200ms)");

  typingTimer = Timer(const Duration(milliseconds: 900), () {

    debugPrint("🛑 USER STOPPED TYPING");

    isCurrentlyTyping = false;

    chatProvider.setTypingStatus(
      currentUID: currentUser.uid,
      contactUID: widget.contactUID,
      isTyping: false,
    );

  });
}

  //Check Microphone Permission
  Future<bool> checkMicrophonePermission() async {
    bool hasPermission = await Permission.microphone.isGranted;
    final status = await Permission.microphone.request();
    if (status == PermissionStatus.granted) {
      hasPermission = true;
    } else {
      hasPermission = false;
    }
    return hasPermission;
  }

  //Start recording audio
  Future<void> startRecording() async {
  if (isRecording) return;

  final hasPermission = await checkMicrophonePermission();
  if (!hasPermission) return;

  /// 🔥 WhatsApp style vibration
  HapticFeedback.heavyImpact();
  

  var tempDir = await getTemporaryDirectory();
  filePath =
      '${tempDir.path}/flutter_sound_${DateTime.now().millisecondsSinceEpoch}.m4a';

  try {
     await recorderController.record(); 
    await _soundRecord!.start(
      path: filePath,
      encoder: AudioEncoder.AAC,
    );

    _recordStartTime = DateTime.now();

    /// 🔥 START TIMER
    _recordSeconds = 0;
    _recordTimer?.cancel();
    _recordTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _recordSeconds++;
      });
    });

    setState(() {
      isRecording = true;
    });
  } catch (e) {
    debugPrint("Start recording error: $e");
  }
}

  //Stop Recording audio
 Future<void> stopRecording() async {
  if (!isRecording) return;

  _recordTimer?.cancel();

  final duration = DateTime.now().difference(_recordStartTime!);

  /// 🔥 TOO SHORT → cancel silently (WhatsApp behavior)
  if (duration.inMilliseconds < 800) {
    try {
      await recorderController.stop();
      await _soundRecord!.stop();
    } catch (_) {}

    HapticFeedback.lightImpact(); // subtle cancel vibration

    setState(() {
      isRecording = false;
      _recordSeconds = 0;
    });

    return;
  }

  try {
    await _soundRecord!.stop();
  } catch (e) {
    debugPrint("Stop recording error: $e");

    setState(() {
      isRecording = false;
      _recordSeconds = 0;
    });

    return;
  }

  /// 🔥 Success vibration
  HapticFeedback.mediumImpact();

  setState(() {
    isRecording = false;
    isSendingAudio = true;
    _recordSeconds = 0;
  });

  sendFileMessage(messageType: MessageEnum.audio);
}


  @override
  void dispose() {
    typingTimer?.cancel();
    _textEditingController.dispose();
    _focusNode.dispose();
    _soundRecord?.dispose();
    super.dispose();
  }

  //send Text Message to firestore
  void sendTextMessageToFireStore() {
    final text = _textEditingController.text.trim();

    if (text.isEmpty) return;

    final currentUser = context.read<AuthenticationProvider>().userModel!;
    final chatProvider = context.read<ChatProvider>();

    chatProvider.sendTextMessage(
      sender: currentUser,
      contactUID: widget.contactUID,
      contactName: widget.contactName,
      contactImage: widget.contactImage,
      message: text,
      messageType: MessageEnum.text,
      groupID: widget.groupID,
      onSuccess: () {
        _textEditingController.clear();

        // _focusNode.unfocus();

        setState(() {
          isStickerMode = false;
        });
      },
      onError: (error) {
        showSnackBar(context, error);
      },
    );
  }

  void selectImage(bool fromCamera) async {
    File? fileImage = await pickImage(
      fromCamera: fromCamera,
      onFail: (message) {
        showSnackBar(context, message);
      },
    );

    if (fileImage == null) return;

    // 👇 pass picked image directly to cropper
    await cropImage(fileImage.path);

    popContext();
  }

  //select a video file from device
  Future<void> selectVideo() async {
    File? fileVideo = await pickVideo(
      onFail: (message) {
        showSnackBar(context, message);
      },
    );

    popContext();

    if (fileVideo != null) {
      filePath = fileVideo.path;
      //send video message to firestore
      sendFileMessage(messageType: MessageEnum.video);
    }
  }

  popContext() {
    Navigator.pop(context);
  }

  Future<void> cropImage(String croppedFilePath) async {
    CroppedFile? croppedFile = await ImageCropper().cropImage(
      sourcePath: croppedFilePath,
      maxHeight: 800,
      maxWidth: 800,
      compressQuality: 90,
    );

    if (croppedFile != null) {
      filePath = croppedFile.path;
      //send image message to firestore
      sendFileMessage(messageType: MessageEnum.image);
    }
  }

  //send file message to firestore
  void sendFileMessage({required MessageEnum messageType}) {
    final currentUser = context.read<AuthenticationProvider>().userModel!;
    final chatProvider = context.read<ChatProvider>();

    chatProvider.sendFileMessage(
      sender: currentUser,
      contactUID: widget.contactUID,
      contactName: widget.contactName,
      contactImage: widget.contactImage,
      file: File(filePath),
      messageType: messageType,
      groupID: widget.groupID,

      onSuccess: () {
        _textEditingController.clear();
        // _focusNode.unfocus();
        hasTextNotifier.value = false;  
  setState(() {
    isSendingAudio = false;
  });
      },
      onError: (error) {
        setState(() {
          isSendingAudio = false;
        });
        showSnackBar(context, error);
      },
    );
  }

 void _sendText({
  required MessageEnum type,
  String? customMessage,
  }) {

  final text = customMessage ??  _textEditingController.text.trim();
  if (text.isEmpty) return;

  final chatProvider = context.read<ChatProvider>();
  final currentUser = context.read<AuthenticationProvider>().userModel!;

  /// 🔥 EDIT MODE
  if (chatProvider.editingMessage != null) {
  final oldMsg = chatProvider.editingMessage!;
  final newMsg = text;

  debugPrint("✏️ EDIT TRIGGERED");
  debugPrint("🆔 MessageID: ${oldMsg.messageID}");
  debugPrint("👤 Sender: ${oldMsg.senderUID}");
  debugPrint("📩 OLD: ${oldMsg.message}");
  debugPrint("🆕 NEW: $newMsg");

  chatProvider.editMessage(
    currentUID: currentUser.uid,
    contactUID: widget.contactUID,
    newMessage: newMsg,
    oldMessage: oldMsg,
    groupID: widget.groupID,
  );

  debugPrint("✅ editMessage() called");

  chatProvider.setEditingMessage(null);

  _textEditingController.clear();
  hasTextNotifier.value = false;

  return;
}
  /// NORMAL SEND
  _textEditingController.clear();
  hasTextNotifier.value = false; 

  // chatProvider.setMessageReplyModel(null);

  chatProvider.sendTextMessage(
    sender: currentUser,
    contactUID: widget.contactUID,
    contactName: widget.contactName,
    contactImage: widget.contactImage,
    message: text,
    messageType: type,
    groupID: widget.groupID,
    onSuccess: () {

      debugPrint("📤 SENDING MESSAGE");
debugPrint("📝 msg: $text");
debugPrint("🏷 type: $type");


      chatProvider.setTypingStatus(
        currentUID: currentUser.uid,
        contactUID: widget.contactUID,
        isTyping: false,
      );
      chatProvider.setMessageReplyModel(null);
      setState(() {});
    },
    onError: (error) {
      showSnackBar(context, error);
    },
  );
  
}

  void sendStickerMessage() => _sendText(type: MessageEnum.textSticker);

  void _listenEditingMessage(ChatProvider chatProvider) {
  final editing = chatProvider.editingMessage;

  /// ✅ When editing is cleared → do nothing
  if (editing == null) return;

  /// ✅ Only inject ONCE (not every rebuild)
  if (_textEditingController.text.isEmpty) {
    isStickerMode = false;

    _textEditingController.text = editing.message;

    _textEditingController.selection = TextSelection.fromPosition(
      TextPosition(offset: editing.message.length),
    );

    hasTextNotifier.value = true;

    Future.microtask(() {
      _focusNode.requestFocus();
    });
  }
}

// void _listenEditingMessage(ChatProvider chatProvider) {
//   final editing = chatProvider.editingMessage;

//   if (editing != null &&
//       _textEditingController.text != editing.message) {
//         isStickerMode = false;
//     _textEditingController.text = editing.message;

//     _textEditingController.selection = TextSelection.fromPosition(
//       TextPosition(offset: _textEditingController.text.length),
//     );

//     hasTextNotifier.value = true;

//     Future.delayed(const Duration(milliseconds: 100), () {
//       _focusNode.requestFocus();
//     });
//   }
// }

Future<bool> requestLocationPermission() async {
  bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

  if (!serviceEnabled) {
    throw Exception("Location services are disabled");
  }

  LocationPermission permission = await Geolocator.checkPermission();

  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }

  if (permission == LocationPermission.denied) {
    throw Exception("Location permission denied");
  }

  if (permission == LocationPermission.deniedForever) {
    throw Exception("Location permanently denied. Open settings.");
  }

  return true;
}

Future<void> _sendCurrentLocation() async {
  try {
    await requestLocationPermission(); // 👈 IMPORTANT

    final pos = await Geolocator.getCurrentPosition();

    final msg = "loc:${pos.latitude},${pos.longitude}";
    debugPrint("📍 LOCATION MSG: $msg");

    _sendText(type: MessageEnum.location, customMessage: msg);

    
  } catch (e) {
    debugPrint("Location error: $e");
    showSnackBar(context, e.toString()); // optional
  }
}

// Future<void> _startLiveLocation() async {
//   const duration = Duration(minutes: 15); // like WhatsApp

//   _liveLocationSub = Geolocator.getPositionStream(
//     locationSettings: const LocationSettings(
//       accuracy: LocationAccuracy.high,
//       distanceFilter: 10, // update every 10m
//     ),
//   ).listen((pos) {

//     final msg = "live:${pos.latitude},${pos.longitude}";

//     _sendText(type: MessageEnum.location, customMessage: msg);
//   });

//   /// 🛑 AUTO STOP after duration
//   _liveTimer = Timer(duration, () {
//     _stopLiveLocation();
//   });
// }

Future<void> _startLiveLocation() async {
  try {
    await requestLocationPermission(); // 👈 IMPORTANT

    const duration = Duration(minutes: 15);

    _liveLocationSub = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
      ),
    ).listen((pos) {

      final msg = "live:${pos.latitude},${pos.longitude}";

      _sendText(type: MessageEnum.location, customMessage: msg);
    });

    _liveTimer = Timer(duration, () {
      _stopLiveLocation();
    });

  } catch (e) {
    debugPrint("Live location error: $e");
    showSnackBar(context, e.toString());
  }
}

void _stopLiveLocation() {
  _liveLocationSub?.cancel();
  _liveTimer?.cancel();

  _liveLocationSub = null;
  _liveTimer = null;

  print("🛑 Live location stopped");
}

@override
Widget build(BuildContext context) {
  return widget.groupID.isNotEmpty
      ? buildLockedMessages()
      : buildBottomChatField();
}

  Widget buildLockedMessages(){
    final uid = context.read<AuthenticationProvider>().userModel!.uid;

    final groupProvider = context.read<GroupProvider>();

    //check if its admin
    final isAdmin = groupProvider.groupModel.adminsUIDs.contains(uid);

    //check if its a member
    final isMember = groupProvider.groupModel.memberUIDs.contains(uid);

    //check if messages are locked


    final isLocked = groupProvider.groupModel.lockMessages;


    return isAdmin ? buildBottomChatField() : isMember ? buildThisMember(isLocked) : SizedBox(
      height: 50,
      child: Center(
  child: Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Text(
        "You are not a member of this group.",
        style: GoogleFonts.openSans(
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
      const SizedBox(width: 6),
      TextButton(
        onPressed: () async {
          await context
                              .read<GroupProvider>()
                              .sendRequestToJoinGroup(
                                groupID: groupProvider.groupModel.groupID, 
                                uid: uid, 
                                groupName: groupProvider.groupModel.groupName, 
                                groupImage: groupProvider.groupModel.groupImage
                                ).whenComplete((){
                                  showSnackBar(context, "Request Sent");
                                });
        },
        child: Text(
          "Request to Join",
          style: GoogleFonts.openSans(
            color: Colors.red,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    ],
  ),
)
    );
  }

   buildThisMember(bool isLocked) {

    return isLocked ? SizedBox(
      height: 50,
      child: Center(
        child: Text("Messages are locked,only admins can send messages",style: TextStyle(
          color: Colors.red,
          fontWeight: FontWeight.bold
        ),),
      ),
    ) : buildBottomChatField();
    
  }

  
  Consumer<ChatProvider> buildBottomChatField() {
  return Consumer<ChatProvider>(
    
    builder: (context, chatProvider, child) {
      _listenEditingMessage(chatProvider);
      final messageReply = chatProvider.messageReplyModel;
      final isMessageReply = messageReply != null;
      final editingMessage = chatProvider.editingMessage;
      final isEditing = editingMessage != null;

      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [

          if (isStickerMode)
            ValueListenableBuilder(
              valueListenable: _textEditingController,
              builder: (context, value, child) {
                if (value.text.trim().isEmpty) {
                  return const SizedBox();
                }
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildStickerPreview(),
                );
              },
            ),

          /// Reply Preview
          if (isMessageReply) const MessageReplyPreview(),

          Container(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),

            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),

            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(30),

              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(.08),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),

            child: Row(
              children: [

                /// ATTACHMENT
                AnimatedSwitcher(
  duration: const Duration(milliseconds: 200),
  transitionBuilder: (child, animation) =>
      SizeTransition(sizeFactor: animation, axis: Axis.horizontal, child: child),
  child: ValueListenableBuilder(
  valueListenable: hasTextNotifier,
  builder: (context, hasText, _) {
    return hasText
        ? const SizedBox(key: ValueKey("empty"), width: 0)
        : IconButton(
            key: const ValueKey("attach"),
            icon: const Icon(Icons.attach_file_rounded),
            color: Colors.grey[600],
            onPressed: showAttachmentSheet,
          );
  },
),
),

                 /// STICKER BUTTON
    IconButton(
      icon: Icon(
        Icons.auto_awesome,
        color: isStickerMode
            ? Theme.of(context).colorScheme.primary
            : Colors.grey,
      ),
      onPressed: () {
        setState(() {
          isStickerMode = !isStickerMode;
        });
      },
    ),

                /// TEXT FIELD
               Expanded(
  child: AnimatedSwitcher(
    duration: const Duration(milliseconds: 200),
    child: isRecording
        ? _buildRecordingUI()
        : _buildTextField(),
  ),
),

                const SizedBox(width: 6),

                ValueListenableBuilder(
  valueListenable: hasTextNotifier,
  builder: (context, hasText, _) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (hasText) {
          _sendSmartText();
        }
      },
      onLongPressStart: (_) async {
        if (!hasText && !isRecording) {
          await startRecording();
        }
      },
      onLongPressEnd: (_) async {
        if (isRecording) {
          await stopRecording();
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 44,
        width: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: isRecording
                ? [Colors.red, Colors.redAccent]
                : [
                    Theme.of(context).colorScheme.primary,
                    Theme.of(context)
                        .colorScheme
                        .primary
                        .withOpacity(.7),
                  ],
          ),
        ),
        child: Center(
          child: hasText
              ? const Icon(Icons.send_rounded,
                  color: Colors.white, size: 20)
              : const Icon(Icons.mic,
                  color: Colors.white, size: 20),
        ),
      ),
    );
  },
),

                const SizedBox(width: 4),
              ],
            ),
          ),


          /// EMOJI PICKER
          if (isShowEmojiPicker)
            SizedBox(
              height: 300,
              child: emojiPicker.EmojiPicker(
                onEmojiSelected: (category, emoji) {
                  _textEditingController.text =
                      _textEditingController.text + emoji.emoji;

                  _textEditingController.selection =
                      TextSelection.fromPosition(
                    TextPosition(
                      offset: _textEditingController.text.length,
                    ),
                  );
                },
                config: const emojiPicker.Config(),
              ),
            ),
        ],
      );
    },
  );
}

void showAttachmentSheet() {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (context) {

      final bool isDark =
          Theme.of(context).brightness == Brightness.dark;

      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(25),
          ),
        ),
        child: FractionallySizedBox(
          heightFactor: 0.45, // 👈 ~30% of screen (adjust 0.28–0.4)
          child: GridView.count(
            crossAxisCount: 4, // ✅ FIXED 4 PER ROW
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 20,
            crossAxisSpacing: 10,
            children: [
              _attachmentItem(
                icon: Icons.insert_drive_file,
                color: Colors.indigo,
                label: "Document",
                onTap: () {},
              ),
              _attachmentItem(
                icon: Icons.camera_alt,
                color: Colors.pink,
                label: "Camera",
                onTap: () => selectImage(true),
              ),
              _attachmentItem(
                icon: Icons.photo,
                color: Colors.purple,
                label: "Gallery",
                onTap: () => selectImage(false),
              ),
              _attachmentItem(
                icon: Icons.headphones,
                color: Colors.orange,
                label: "Audio",
                onTap: () {},
              ),
              _attachmentItem(
                icon: Icons.location_on,
                color: Colors.green,
                label: "Location",
                onTap: () {
          // Navigator.pop(context); // close sheet
          
          showModalBottomSheet(
            context: context,
            builder: (_) {
              return SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      leading: Icon(Icons.location_on),
                      title: Text("Send current location"),
                      onTap: () {
                        Navigator.pop(context);
                        _sendCurrentLocation();
                      },
                    ),
                    ListTile(
                      leading: Icon(Icons.share_location),
                      title: Text("Share live location"),
                      onTap: () {
                        Navigator.pop(context);
                        _startLiveLocation();
                      },
                    ),
                  ],
                ),
              );
            },
          );
          }
              ),
              _attachmentItem(
                icon: Icons.person,
                color: Colors.blue,
                label: "Contact",
                onTap: () {},
              ),
              _attachmentItem(
                icon: Icons.videocam,
                color: Colors.teal,
                label: "Video",
                onTap: () => selectVideo(),
              ),
              _attachmentItem(
                icon: Icons.poll,
                color: Colors.amber,
                label: "Poll",
                onTap: () {},
              ),
            ],
          ),
        )
      );
    },
  );
}


Widget _attachmentItem({
  required IconData icon,
  required Color color,
  required String label,
  required VoidCallback onTap,
}) {
  return GestureDetector(
    onTap: onTap,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          height: 55, // 👈 reduce a bit
          width: 55,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Colors.white, size: 26),
        ),
        const SizedBox(height: 6),

        Flexible( // 👈 IMPORTANT
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12),
          ),
        ),
      ],
    ),
  );
}

 Widget _buildStickerPreview() {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final text = _textEditingController.text;

  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: GoogleFonts.rubikMoonrocks(fontSize: 40),
    ),
    maxLines: null,
    textDirection: TextDirection.ltr,
  );

  painter.layout(maxWidth: MediaQuery.of(context).size.width * 0.8);

  final bool isSingleLine = painter.computeLineMetrics().length == 1;

  /// If text becomes multi-line → show normal text
  if (!isSingleLine) {
    return Center(
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 18,
        ),
      ),
    );
  }

  /// Sticker style for single line
  return Center(
    child: Stack(
      children: [
        /// outline
        Text(
          text,
          textAlign: TextAlign.center,
          style: GoogleFonts.rubikMoonrocks(
            fontSize: 40,
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 6
              ..color = isDark ? Colors.black : Colors.white,
          ),
        ),

        /// fill
        Text(
          text,
          textAlign: TextAlign.center,
          style: GoogleFonts.rubikMoonrocks(
            fontSize: 40,
            color: isDark ? Colors.white : Colors.black,
          ),
        ),
      ],
    ),
  );
}
  
  Widget _buildTextField() {
  return Container(
    key: const ValueKey("textfield"),
    padding: const EdgeInsets.symmetric(horizontal: 14),
    decoration: BoxDecoration(
      color: Colors.grey.withOpacity(.08),
      borderRadius: BorderRadius.circular(25),
    ),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 120),
      child: TextFormField(
        controller: _textEditingController,
        focusNode: _focusNode,
        minLines: 1,
        maxLines: 2,
        keyboardType: TextInputType.multiline,
        onChanged: (value) {
          hasTextNotifier.value = value.trim().isNotEmpty;
          handleTyping(value);
        },
        decoration: const InputDecoration(
          border: InputBorder.none,
          hintText: "Type a message",
        ),
      ),
    ),
  );
}

String _formatTime(int seconds) {
  final m = (seconds ~/ 60).toString().padLeft(2, '0');
  final s = (seconds % 60).toString().padLeft(2, '0');
  return "$m:$s";
}

Widget _buildRecordingUI() {
  return Container(
    key: const ValueKey("recording"),
    padding: const EdgeInsets.symmetric(horizontal: 16),
    decoration: BoxDecoration(
      color: Colors.red.withOpacity(.08),
      borderRadius: BorderRadius.circular(25),
    ),
    child: Row(
      children: [
        const Icon(Icons.mic, color: Colors.red),

        const SizedBox(width: 12),

        /// FAKE WAVE (lightweight)
        Expanded(
  child: AudioWaveforms(
    enableGesture: false,
    size: Size(double.infinity, 40),
    recorderController: recorderController,
    waveStyle: const WaveStyle(
      waveColor: Colors.red,
      extendWaveform: true,
      showMiddleLine: false,
    ),
  ),
),

        const SizedBox(width: 12),

        Text(
          _formatTime(_recordSeconds),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.red,
          ),
        ),
      ],
    ),
  );
}
 
}
