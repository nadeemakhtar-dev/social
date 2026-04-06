// ignore_for_file: use_build_context_synchronously

import 'dart:async';
import 'dart:io';
import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart' as emoji;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sound_record/flutter_sound_record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:social/architecture/features/chat/presentation/provider/chat_provider_local.dart';

import '../../../providers/authentication_provider.dart';


class BottomChatFieldIsar extends StatefulWidget {
  final String contactUID;
  final String contactName;
  final String contactImage;
  final String groupID;

  const BottomChatFieldIsar({
    super.key,
    required this.contactUID,
    required this.contactName,
    required this.contactImage,
    required this.groupID,
  });

  @override
  State<BottomChatFieldIsar> createState() => _BottomChatFieldIsarState();
}

class _BottomChatFieldIsarState extends State<BottomChatFieldIsar> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  final ValueNotifier<bool> hasText = ValueNotifier(false);

  /// 🎙️ AUDIO
  FlutterSoundRecord? _recorder;
  late RecorderController recorderController;
  bool isRecording = false;
  bool isSendingAudio = false;
  String filePath = '';
  int recordSeconds = 0;
  Timer? timer;

  /// 😀 EMOJI
  bool showEmoji = false;

  /// ✨ STICKER MODE
  bool isStickerMode = false;

  @override
  void initState() {
    super.initState();
    _recorder = FlutterSoundRecord();
    recorderController = RecorderController();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    _recorder?.dispose();
    timer?.cancel();
    super.dispose();
  }

  /// ---------------- SEND TEXT ----------------
  // void _sendText() {
  //   final text = _controller.text.trim();
  //   if (text.isEmpty) return;

  //   final user =
  //       context.read<AuthenticationProvider>().userModel!;

  //   context.read<ChatProviderLocal>().sendText(
  //     myUID: user.uid,
  //     myName: user.name,
  //     myImage: user.image,
  //     contactUID: widget.contactUID,
  //     contactName: widget.contactName,
  //     contactImage: widget.contactImage,
  //     text: text,
  //   );

  //   _controller.clear();
  //   hasText.value = false;
  //   isStickerMode = false;
  // }

  /// ---------------- PERMISSION ----------------
  Future<bool> _micPermission() async {
    final status = await Permission.microphone.request();
    return status.isGranted;
  }

  /// ---------------- START RECORD ----------------
  Future<void> startRecording() async {
    if (isRecording) return;

    final ok = await _micPermission();
    if (!ok) return;

    HapticFeedback.heavyImpact();

    final dir = await getTemporaryDirectory();
    filePath =
        '${dir.path}/audio_${DateTime.now().millisecondsSinceEpoch}.m4a';

    await recorderController.record();
    await _recorder!.start(path: filePath);

    recordSeconds = 0;
    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => recordSeconds++);
    });

    setState(() => isRecording = true);
  }

  /// ---------------- STOP RECORD ----------------
//   Future<void> stopRecording() async {
//     if (!isRecording) return;

//     timer?.cancel();

//     await recorderController.stop();
//     await _recorder!.stop();

//     HapticFeedback.mediumImpact();

//     setState(() {
//       isRecording = false;
//       isSendingAudio = true;
//     });

//     final user =
//         context.read<AuthenticationProvider>().userModel!;

//     await context.read<ChatProviderLocal>().sendFile(
//   myUID: user.uid,
//   myName: user.name,
//   myImage: user.image,
//   contactUID: widget.contactUID,
//   contactName: widget.contactName,
//   contactImage: widget.contactImage,
//   file: File(filePath),
//   type: "audio", // 🔥 VERY IMPORTANT
// );

//     setState(() {
//       isSendingAudio = false;
//       recordSeconds = 0;
//     });
//   }

  String formatTime(int sec) {
    final m = (sec ~/ 60).toString().padLeft(2, '0');
    final s = (sec % 60).toString().padLeft(2, '0');
    return "$m:$s";
  }

  /// ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [

        /// ✨ STICKER PREVIEW
        if (isStickerMode && _controller.text.trim().isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              _controller.text,
              style: const TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

        /// MAIN FIELD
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

              /// EMOJI
              IconButton(
                icon: const Icon(Icons.emoji_emotions_outlined),
                onPressed: () {
                  setState(() {
                    showEmoji = !showEmoji;
                    if (showEmoji) _focusNode.unfocus();
                  });
                },
              ),

              /// ATTACH
              ValueListenableBuilder(
                valueListenable: hasText,
                builder: (_, v, __) {
                  return v
                      ? const SizedBox()
                      : IconButton(
                          icon: const Icon(Icons.attach_file),
                          onPressed: _showAttachmentSheet,
                        );
                },
              ),

              /// TEXT / RECORD UI
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: isRecording
                      ? _recordUI()
                      : _textField(),
                ),
              ),

              const SizedBox(width: 6),

              /// SEND / MIC
              // ValueListenableBuilder(
              //   valueListenable: hasText,
              //   builder: (_, v, __) {
              //     return GestureDetector(
              //       onTap: v ? _sendText : null,
              //       onLongPressStart: (_) async {
              //         if (!v) await startRecording();
              //       },
              //       onLongPressEnd: (_) async {
              //         if (isRecording) await stopRecording();
              //       },
              //       child: AnimatedContainer(
              //         duration: const Duration(milliseconds: 200),
              //         height: 44,
              //         width: 44,
              //         decoration: BoxDecoration(
              //           shape: BoxShape.circle,
              //           gradient: LinearGradient(
              //             colors: isRecording
              //                 ? [Colors.red, Colors.redAccent]
              //                 : [
              //                     Theme.of(context).colorScheme.primary,
              //                     Theme.of(context)
              //                         .colorScheme
              //                         .primary
              //                         .withOpacity(.7),
              //                   ],
              //           ),
              //         ),
              //         child: Icon(
              //           v ? Icons.send : Icons.mic,
              //           color: Colors.white,
              //         ),
              //       ),
              //     );
              //   },
              // ),
            ],
          ),
        ),

        /// 😀 EMOJI PICKER
        if (showEmoji)
          SizedBox(
            height: 300,
            child: emoji.EmojiPicker(
              onEmojiSelected: (_, e) {
                _controller.text += e.emoji;
              },
            ),
          ),
      ],
    );
  }

  Widget _textField() {
    return Container(
      key: const ValueKey("text"),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(.08),
        borderRadius: BorderRadius.circular(25),
      ),
      child: TextField(
        controller: _controller,
        focusNode: _focusNode,
        minLines: 1,
        maxLines: 4,
        onChanged: (v) {
          hasText.value = v.trim().isNotEmpty;
        },
        decoration: const InputDecoration(
          border: InputBorder.none,
          hintText: "Type a message",
        ),
      ),
    );
  }

  Widget _recordUI() {
    return Container(
      key: const ValueKey("record"),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(.08),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Row(
        children: [
          const Icon(Icons.mic, color: Colors.red),
          const SizedBox(width: 10),
          Expanded(
            child: AudioWaveforms(
              recorderController: recorderController,
              size: const Size(double.infinity, 40),
              waveStyle: const WaveStyle(
                waveColor: Colors.red,
                showMiddleLine: false,
              ),
            ),
          ),
          Text(formatTime(recordSeconds)),
        ],
      ),
    );
  }

  void _showAttachmentSheet() {
    showModalBottomSheet(
      context: context,
      builder: (_) => Container(
        padding: const EdgeInsets.all(20),
        child: Wrap(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: const [
                Icon(Icons.camera_alt),
                Icon(Icons.photo),
                Icon(Icons.videocam),
                Icon(Icons.insert_drive_file),
              ],
            )
          ],
        ),
      ),
    );
  }
}