// import 'package:animate_do/animate_do.dart';
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:social/enums/enums.dart';
// import 'package:social/models/message_model.dart';
// import 'package:social/utlities/Constants.dart';
// import 'package:social/utlities/global_methods.dart';
// import 'package:social/widgets/contact_message_widget.dart';
// import 'package:social/widgets/my_message_widget.dart';

// class ReactionsContextMenu extends StatefulWidget {
//   const ReactionsContextMenu({
//     super.key,
//     required this.isMyMessage,
//     required this.message,
    
//     });

//     final bool isMyMessage;
//     final MessageModel message;

//   @override
//   State<ReactionsContextMenu> createState() => _ReactionsContextMenuState();
// }

// class _ReactionsContextMenuState extends State<ReactionsContextMenu> {

//   bool reactionClicked = false;
//   int? clickedReactionIndex;
//   int? clickedContextMenuIndex;

//   @override
//   Widget build(BuildContext context) {
//     return Center(
//       child: ConstrainedBox(
//         constraints: BoxConstraints(
//       maxHeight: MediaQuery.of(context).size.height * 0.8,
//     ),
//         child: SingleChildScrollView(
//           physics: BouncingScrollPhysics(),
          
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.end,
//             children: [
//                Align(
//                     alignment: widget.isMyMessage
//      ? Alignment.centerRight
//      : Alignment.centerLeft,
//                     child: Material(
//                       color: Colors.transparent,
//                       child: Container(
//                         margin: EdgeInsets.symmetric(vertical: 10),
//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           boxShadow: [
//                             BoxShadow(
//                               color: Colors.grey.shade400,
//                               blurRadius: 2,
//                               spreadRadius: 1,
//                               offset: Offset(0, 1),
//                             ),
//                           ],
//                           borderRadius: BorderRadius.circular(20),
//                         ),
//                         child: Row(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             for (final reaction in reactions)
//                               FadeInRight(
//                                 from: 0 + (reactions.indexOf(reaction) * 10),
//                                 duration: Duration(milliseconds: 700),
//                                 child: InkWell(
//                                   onTap: () {
                                    
//                                     setState(() {
//                                       reactionClicked = true;
//                                       clickedReactionIndex = reactions.indexOf(
//                                         reaction,
//                                       );
//                                     });
//                                     //set back to false after 1 second
//                                     Future.delayed(Duration(milliseconds: 500), () {
//                                       if (!mounted) return; // 👈 ADD THIS
//                                       setState(() {
//                                         reactionClicked = false;
//                                       });
//                                     });
//                                   },
//                                   child:
//                                       Pulse(
//                                           infinite: false,
//                                           animate: reactionClicked &&
//                                           clickedReactionIndex ==
//                                               reactions.indexOf(reaction),
//                                           duration: Duration(milliseconds: 500),
//                                           child: Padding(
//                                             padding: const EdgeInsets.all(8.0),
//                                             child: Text(
//                                               reaction,
//                                               style: TextStyle(fontSize: 20),
//                                             ),
//                                           ),
//                                         )
                                      
//                                 ),
//                               ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ),
          
//                   //Sized Box start
//                   SizedBox(
//                     height: 10,
//                   ),
//                   //Sized Box end
          
//           //2. Second Alignment Method
          
//                    Align(
//                     alignment: widget.isMyMessage
//      ? Alignment.centerRight
//      : Alignment.centerLeft,
//                     child: Material(
//                       color: Colors.transparent,
//                       child: Hero(
//                         tag: widget.message.messageID,
//                         child: widget.isMyMessage ?  MyMessageWidget(
//     message: widget.message,
//   ) : ContactMessageWidget(message: widget.message),
//                         ),
//                     ),
//                   ),
          
//                   //3. Third Alignment Method
          
//                   Align(
                    
//                     child: Material(
//                       color: Colors.transparent,
//                       child: Container(
//                         width: MediaQuery.of(context).size.width * 0.5,
//                         margin: EdgeInsets.symmetric(vertical: 10),
//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           boxShadow: [
//                             BoxShadow(
//                               color: Colors.grey.shade400,
//                               blurRadius: 2,
//                               spreadRadius: 1,
//                               offset: Offset(0, 1),
//                             ),
//                           ],
//                           borderRadius: BorderRadius.circular(20),
//                         ),
//                         child: Column(
//                           children: [
//                             for (final menu in contextMenu)
//                               InkWell(
//                                 onTap: () {
//                                   // widget.onContextMenuTap(menu);
          
//                                   if (!mounted) return; // 👈 ADD THIS
          
//                                   setState(() {
//                                     // contextMenuClicked = true;
//                                     clickedContextMenuIndex = contextMenu.indexOf(
//                                       menu,
//                                     );
//                                   });
//                                 },
//                                 child: Padding(
//                                   padding: EdgeInsets.all(8),
//                                   child: Row(
//                                     mainAxisAlignment:
//                                         MainAxisAlignment.spaceBetween,
//                                     children: [
//                                       Text(menu, style: TextStyle(fontSize: 20)),
                                     
                                              
//                                           Pulse(
//                                               animate: clickedContextMenuIndex ==
//                                                   contextMenu.indexOf(menu),
//                                               infinite: false,
//                                               duration: Duration(milliseconds: 500),
//                                               child: Icon(
//                                                 menu == "Reply"
//                                                     ? Icons.reply
//                                                     : menu == "Copy"
//                                                     ? Icons.copy
//                                                     : Icons.delete,
//                                               ),
//                                             )
                                          
//                                     ],
//                                   ),
//                                 ),
//                               ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ),
          
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// class AlignWidgetCenterRight extends StatelessWidget {
//   const AlignWidgetCenterRight({
//     super.key,
//     required this.widget,
//   });

//   final ReactionsContextMenu widget;

//   @override
//   Widget build(BuildContext context) {
//     return ConstrainedBox(
//       constraints: BoxConstraints(
//       maxWidth: MediaQuery.of(context).size.width * .65,),
//       child: Container(
//         margin: EdgeInsets.symmetric(vertical: 10),
//         decoration: BoxDecoration(
//           color: widget.isMyMessage
//               ? Theme.of(context).colorScheme.primary
//               : Colors.grey.shade800,
//           boxShadow: [
//             BoxShadow(
//               color: Colors.grey.shade800,
//               blurRadius: 2,
//               spreadRadius: 1,
//               offset: Offset(0, 1),
//             ),
//           ],
//           borderRadius: BorderRadius.circular(20),
//         ),
//         child: Padding(
//           padding: const EdgeInsets.all(8.0),
//           child: widget.message.messageType == MessageEnum.audio
//               ? Row(
//                   mainAxisAlignment: MainAxisAlignment.end,
//                   children: [
//                     Text(
//                       "Audio",
//                       style: TextStyle(color: Colors.white),
//                     ),
//                     SizedBox(width: 5),
//                     Icon(Icons.audio_file, color: Colors.white),
//                   ],
//                 )
//               : widget.message.messageType == MessageEnum.image
//               ? Row(
//                   mainAxisAlignment: MainAxisAlignment.end,
//                   children: [
//                     Text(
//                       "Image",
//                       style: TextStyle(color: Colors.white),
//                     ),
//                     SizedBox(width: 5),
//                     Icon(Icons.photo_album, color: Colors.white),
//                   ],
//                 )
//               : widget.message.messageType == MessageEnum.video
//               ? Row(
//                   children: [
//                     Text(
//                       "Video",
//                       style: TextStyle(color: Colors.white),
//                     ),
//                     SizedBox(width: 5),
//                     Icon(
//                       Icons.video_camera_back,
//                       color: Colors.white,
//                     ),
//                   ],
//                 )
//               : Text(
                
//                   widget.message.message,
//                   style: GoogleFonts.openSans(color: Colors.white),
//                 ),
//         ),
//       ),
//     );
//   }
// }