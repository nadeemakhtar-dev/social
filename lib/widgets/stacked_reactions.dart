import 'package:flutter/material.dart';
import 'package:social/models/message_model.dart';


class StackedReactionsWidget extends StatelessWidget {
  const StackedReactionsWidget({
    super.key,
    required this.message,
    required this.size,
    required this.onTap,
  });

  final MessageModel message;
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {

    //get the reactions from the list
    final messageReactions = message.reactions.map((e) => e.split('=')[1]).toList();
   
    final reactionsToShow = messageReactions.length > 5 ? messageReactions.sublist(0, 5) : messageReactions;

    final remainingReactions = messageReactions.length - reactionsToShow.length;

    const overlap = 20.0; // spacing between emojis

    return GestureDetector(
      onTap: onTap, // ✅ fixed
      child: SizedBox(
        height: size + 14,

        /// dynamically calculate width
        width: (reactionsToShow.length * overlap) +
            (remainingReactions > 0 ? overlap : 0) +
            size + 12,

        child: Stack(
          clipBehavior: Clip.none,
          children: [

            /// stacked emojis
            ...reactionsToShow.asMap().entries.map((entry) {

              final index = entry.key;
              final reaction = entry.value;

              return Positioned(
                bottom: 3,
                left: index * overlap + 35,
                child: _emojiBubble(reaction),
              );
            }),

            /// +3 bubble
            if (remainingReactions > 0)
              Positioned(
                bottom: 3,
                left: reactionsToShow.length * overlap + 35,
                child: _countBubble("+$remainingReactions"),
              ),
          ],
        ),
      ),
    );
  }

  Widget _emojiBubble(String emoji) {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade400,
            blurRadius: 2,
            offset: const Offset(0, 1),
          )
        ],
      ),
      child: Text(
        emoji,
        style: TextStyle(fontSize: size),
      ),
    );
  }

  Widget _countBubble(String text) {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade400,
            blurRadius: 2,
            offset: const Offset(0, 1),
          )
        ],
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: size - 2,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}