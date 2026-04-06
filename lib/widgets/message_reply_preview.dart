import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:social/providers/chat_provider.dart';
import 'package:social/utlities/global_methods.dart';

class MessageReplyPreview extends StatelessWidget {
  const MessageReplyPreview({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ChatProvider>(
      builder: (context, chatProvider, child) {
        final reply = chatProvider.messageReplyModel;
        if (reply == null) return const SizedBox();

        final theme = Theme.of(context);
        final isDark = theme.brightness == Brightness.dark;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          margin: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: isDark
                ? theme.colorScheme.surfaceVariant.withOpacity(0.35)
                : theme.colorScheme.surfaceVariant,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(18),
              topRight: Radius.circular(18),
            ),
            border: Border(
              left: BorderSide(
                color: theme.colorScheme.primary,
                width: 4,
              ),
            ),
          ),
          child: Row(
            children: [
              /// TEXT SECTION
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reply.isMe ? "You" : reply.senderName,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    DefaultTextStyle(
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: theme.textTheme.bodyMedium!.color,
                      ),
                      child: messageToShow(
                        type: reply.messageType,
                        message: reply.message,
                        isUnread: false

                      ),
                    ),
                  ],
                ),
              ),

              /// CLOSE BUTTON
              GestureDetector(
                onTap: () {
                  chatProvider.setMessageReplyModel(null);
                },
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: theme.colorScheme.primary.withOpacity(0.08),
                  ),
                  child: Icon(
                    CupertinoIcons.xmark,
                    size: 18,
                    color: theme.iconTheme.color,
                  ),
                ),
              )
            ],
          ),
        );
      },
    );
  }
}