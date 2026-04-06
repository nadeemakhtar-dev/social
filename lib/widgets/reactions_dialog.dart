import 'package:date_format/date_format.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart' as emojiPicker;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:social/enums/enums.dart';
import 'package:social/models/message_model.dart';
import 'package:social/utlities/Constants.dart';
import 'package:social/utlities/global_methods.dart';

class ReactionsDialog extends StatefulWidget {
  const ReactionsDialog({
    super.key,
    required this.isMyMessage,
    required this.message,
    required this.onReactionsTap,
    required this.onContextMenuTap,
    required this.onOpenEmojiPicker,
  });

  final bool isMyMessage;
  final MessageModel message;
  final Function(String) onReactionsTap;
  final Function(String) onContextMenuTap;
  final VoidCallback onOpenEmojiPicker;

  @override
  State<ReactionsDialog> createState() => _ReactionsDialogState();
}

class _ReactionsDialogState extends State<ReactionsDialog>
    with SingleTickerProviderStateMixin {
  bool reactionClicked = false;
  int? clickedReactionIndex;

  late AnimationController _controller;
  late Animation<double> scaleAnim;
  late Animation<double> fadeAnim;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 170),
    );

    scaleAnim = Tween<double>(
      begin: 0.92,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    fadeAnim = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void openEmojiKeyboard(BuildContext context) {
    // Unfocus any active field so keyboard doesn't pop when picker opens
    FocusScope.of(context).unfocus();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return SizedBox(
          height: 350,
          child: emojiPicker.EmojiPicker(
            onEmojiSelected: (category, emoji) {
              Navigator.pop(context);
              widget.onReactionsTap(emoji.emoji);
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      child: FadeTransition(
        opacity: fadeAnim,
        child: ScaleTransition(
          scale: scaleAnim,
          child: Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(color: Colors.transparent),
                ),
              ),
              Align(
                alignment: widget.isMyMessage
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: widget.isMyMessage
                        ? CrossAxisAlignment.end
                        : CrossAxisAlignment.start,
                    children: [
                      _buildReactionBar(),
                      const SizedBox(height: 8),
                      _buildMessagePreview(isDarkMode),
                      const SizedBox(height: 8),
                      _buildContextMenu(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// REACTION BAR
  Widget _buildReactionBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(30),
        boxShadow: const [
          BoxShadow(blurRadius: 8, offset: Offset(0, 3), color: Colors.black26),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final reaction in reactions)
            GestureDetector(
              onTap: () {
                if (reaction == "➕") {
                  Navigator.pop(context);
                  widget.onOpenEmojiPicker();
                  return;
                }

                widget.onReactionsTap(reaction);

                setState(() {
                  reactionClicked = true;
                  clickedReactionIndex = reactions.indexOf(reaction);
                });
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: AnimatedScale(
                  duration: const Duration(milliseconds: 120),
                  scale:
                      reactionClicked &&
                          clickedReactionIndex == reactions.indexOf(reaction)
                      ? 1.35
                      : 1,
                  child: Text(reaction, style: const TextStyle(fontSize: 24)),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// MESSAGE PREVIEW
  Widget _buildMessagePreview(bool isDarkMode) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      constraints: const BoxConstraints(maxWidth: 260),
      decoration: BoxDecoration(
        color: widget.isMyMessage
            ? const Color(0xff0B93F6)
            : (isDarkMode ? Colors.grey[400] : Colors.grey[400]),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(blurRadius: 8, offset: Offset(0, 3), color: Colors.black26),
        ],
      ),
      child: Column(
        crossAxisAlignment: widget.isMyMessage
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildMessageContent(),
          const SizedBox(height: 6),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                formatDate(widget.message.timeSent!, [hh, ':', nn, ' ', am]),
                style: TextStyle(
                  fontSize: 11,
                  color: widget.isMyMessage ? Colors.white70 : Colors.black54,
                ),
              ),
              const SizedBox(width: 4),
              if (widget.isMyMessage)
                Icon(
                  widget.message.isSeen ? Icons.done_all : Icons.done,
                  size: 16,
                  color: widget.message.isSeen
                      ? Colors.lightBlueAccent
                      : Colors.white70,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMessageContent() {
    switch (widget.message.messageType) {
      case MessageEnum.audio:
        return _contentRow(Icons.mic, "Voice message");

      case MessageEnum.image:
        return _contentRow(Icons.image, "Photo");

      case MessageEnum.video:
        return _contentRow(Icons.videocam, "Video");

      default:
        return Text(
          widget.message.message,
          style: GoogleFonts.openSans(
            fontSize: 15,
            color: widget.isMyMessage ? Colors.white : Colors.black87,
          ),
        );
    }
  }

  Widget _contentRow(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 18,
          color: widget.isMyMessage ? Colors.white : Colors.black87,
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: widget.isMyMessage ? Colors.white : Colors.black87,
          ),
        ),
      ],
    );
  }

  /// CONTEXT MENU
  Widget _buildContextMenu() {
    return Container(
      width: 220,
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(blurRadius: 8, offset: Offset(0, 3), color: Colors.black26),
        ],
      ),
      child: Column(
        children: [
          for (final menu in contextMenu)
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => widget.onContextMenuTap(menu),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Icon(
                      menu == "Edit"
                          ? Icons.edit_rounded
                          : menu == "Reply"
                          ? Icons.reply
                          : menu == "Copy"
                          ? Icons.copy
                          : Icons.delete_outline,
                      size: 20,
                      color: Colors.grey[700],
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(menu, style: const TextStyle(fontSize: 16)),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
