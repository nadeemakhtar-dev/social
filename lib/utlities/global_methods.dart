//show snack bar

import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:date_format/date_format.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:social/enums/enums.dart';
import 'package:social/models/last_message_model.dart';
import 'package:social/models/user_model.dart';
import 'package:social/providers/chat_provider.dart';
import 'package:social/utlities/Constants.dart';
import 'package:social/utlities/assets_manager.dart';

void showSnackBar(BuildContext context, String message) {
  final snackBar = SnackBar(
    content: Text(message),
    duration: Duration(seconds: 2),
  );
  ScaffoldMessenger.of(context).showSnackBar(snackBar);
}

Widget userImageWidget({
  required String imageURL,
  required double radius,
  required Function() onTap,
}) {
  return GestureDetector(
    onTap: onTap,
    child: CircleAvatar(
      radius: radius,
      backgroundColor: Colors.grey[300],
      backgroundImage: imageURL.isNotEmpty
          ? CachedNetworkImageProvider(imageURL)
          : AssetImage(AssetsManager.userIcon) as ImageProvider,
    ),
  );
}

//Pick image from gallery or camera
Future<File?> pickImage({
  required bool fromCamera,
  required Function(String) onFail,
}) async {
  File? fileImage;

  if (fromCamera) {
    //Get Picture from Camera
    try {
      final pickedFile = await ImagePicker().pickImage(
        source: ImageSource.camera,
      );
      if (pickedFile == null) {
        onFail("No Image Selected");
      } else {
        fileImage = File(pickedFile.path);
      }
    } catch (e) {
      onFail("Error picking image: $e");
    }
  } else {
    try {
      final pickedFile = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 60, // 👈 add this
      );
      if (pickedFile == null) {
        onFail("No Image Selected");
      } else {
        fileImage = File(pickedFile.path);
      }
    } catch (e) {
      onFail("Error picking image: $e");
    }
  }
  return fileImage;
}

Center buildDateTime(groupedByValue) {
  return Center(
    child: Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(8.0),
        child: Text(
          formatDate(groupedByValue.timeSent, [dd, ' ', M, ', ', yyyy]),
          textAlign: TextAlign.center,
          style: GoogleFonts.openSans(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.2,
          ),
        ),
      ),
    ),
  );
}

Future<Position> getCurrentLocation() async {
  bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) {
    throw Exception('Location services disabled');
  }

  LocationPermission permission = await Geolocator.checkPermission();

  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }

  if (permission == LocationPermission.deniedForever) {
    throw Exception('Location permission permanently denied');
  }

  return await Geolocator.getCurrentPosition(
    desiredAccuracy: LocationAccuracy.high,
  );
}

Widget messageToShow({
  required MessageEnum type,
  required String message,
  required bool isUnread,
}) {
  switch (type) {
    case MessageEnum.text:
      return Flexible(
        child: Text(
          message,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.mavenPro(
            fontWeight: isUnread ? FontWeight.bold : FontWeight.w300,
          ),
        ),
      );
    case MessageEnum.image:
      return Row(
        children: [
          Icon(CupertinoIcons.photo),
          SizedBox(width: 5),
          Text("Photo"),
        ],
      );

    case MessageEnum.video:
      return Row(
        children: [
          Icon(CupertinoIcons.video_camera),
          SizedBox(width: 5),
          Text("Video"),
        ],
      );
    case MessageEnum.audio:
      return Row(
        children: [
          Icon(CupertinoIcons.music_note),
          SizedBox(width: 5),
          Text("Audio"),
        ],
      );

    // case MessageEnum.location:
    //   return Row(
    //     children: [
    //       Icon(CupertinoIcons.location),
    //       SizedBox(width: 5),
    //       Text(
    //         "Location",
    //         style: GoogleFonts.mavenPro(
    //           fontWeight: isUnread ? FontWeight.bold : FontWeight.w300,
    //         ),
    //       ),
    //     ],
    //   );
    case MessageEnum.location:
  final isLive = message.startsWith("live:");

  return Row(
    children: [
      Icon(
        isLive ? CupertinoIcons.location_solid : CupertinoIcons.location,
        color: isLive ? Colors.green : null,
      ),
      SizedBox(width: 5),
      Text(
        isLive ? "Live location" : "Location",
        style: GoogleFonts.mavenPro(
          fontWeight: isUnread ? FontWeight.bold : FontWeight.w300,
        ),
      ),
    ],
  );

    default:
      return Text(
        message,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: GoogleFonts.mavenPro(
          fontWeight: isUnread ? FontWeight.bold : FontWeight.w300,
        ),
      );
  }
}

//pick a video from  gallery

Future<File?> pickVideo({required Function(String) onFail}) async {
  File? fileVideo;

  try {
    final pickedFile = await ImagePicker().pickVideo(
      source: ImageSource.gallery,
    );
    if (pickedFile == null) {
      onFail("No Video Selected");
    } else {
      fileVideo = File(pickedFile.path);
    }
  } catch (e) {
    onFail("Error picking video: $e");
  }
  return fileVideo;
}

Future<String> storeFileToStorage({
  required File file,
  required String reference,
}) async {
  UploadTask uploadTask = FirebaseStorage.instance
      .ref()
      .child(reference)
      .putFile(file);

  TaskSnapshot taskSnapshot = await uploadTask;

  String fileURL = await taskSnapshot.ref.getDownloadURL();

  return fileURL;
}

List<String> reactions = ["👍", "😂", "❤️", "😍", "😭", "🙏", "➕"];

List<String> contextMenu = ["Edit", "Reply", "Copy", "Delete"];

// Widget buildProfile(UserModel user) {
//   if (user.imageLocalPath != null) {
//     final file = File(user.imageLocalPath!);
//     if (file.existsSync()) {
//       return CircleAvatar(backgroundImage: FileImage(file));
//     }
//   }

//   return CircleAvatar(
//     backgroundImage: NetworkImage(user.image),
//   );
// }

ImageProvider buildProfileImage(UserModel user) {
  if (user.imageLocalPath != null) {
    final file = File(user.imageLocalPath!);
    if (file.existsSync()) {
      return FileImage(file);
    }
  }
  return NetworkImage(user.image);
}

//show animated dialog

void showAnimatedDialog({
  required BuildContext context,
  required String title,
  required String content,
  required String textAction,
  required Function(bool) onActionTap,
}) {
  showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: '',
    transitionDuration: Duration(milliseconds: 150),
    pageBuilder: (context, animation1, animation2) {
      return Container();
    },

    transitionBuilder: (context, animation1, animation2, child) {
      return ScaleTransition(
        scale: Tween<double>(begin: 0.5, end: 1.0).animate(animation1),
        child: FadeTransition(
          opacity: Tween<double>(begin: 0.5, end: 1.0).animate(animation1),
          child: AlertDialog(
            title: Text(title, textAlign: TextAlign.center),
            content: Text(content, textAlign: TextAlign.center),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  onActionTap(false);
                },
                child: Text("Cancel"),
              ),

              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  onActionTap(true);
                },
                child: Text(textAction),
              ),
            ],
          ),
        ),
      );
    },
  );
}

Future<List<Map<String, String>>> getPhoneContacts() async {
  List<Map<String, String>> contactsList = [];

  if (await FlutterContacts.requestPermission()) {
    final contacts = await FlutterContacts.getContacts(withProperties: true);

    for (Contact contact in contacts) {
      if (contact.phones.isNotEmpty) {
        String phone = normalizePhone(contact.phones.first.number);

        contactsList.add({"name": contact.displayName, "phone": phone});
      }
    }
  }

  return contactsList;
}

String normalizePhone(String phone) {
  return phone.replaceAll(RegExp(r'\D'), '');
}

void showChatOptions({
  required BuildContext context,
  required LastMessageModel chat,
  required String currentUID,
  required bool isDarkMode,
}) {
  showModalBottomSheet(
    context: context,
    backgroundColor: isDarkMode ? Colors.black : Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 15),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            /// Delete for me
            ListTile(
              leading: Icon(
                Icons.delete_outline,
                color: isDarkMode ? Colors.white : Colors.black,
              ),
              title: Text(
                "Delete for me",
                style: GoogleFonts.openSans(
                  color: isDarkMode ? Colors.white : Colors.black,
                ),
              ),
              onTap: () async {
                Navigator.pop(context);

                await context.read<ChatProvider>().deleteConversationForMe(
                  currentUID: currentUID,
                  contactUID: chat.contactUID,
                );
              },
            ),

            /// Delete for everyone
            ListTile(
              leading: const Icon(Icons.delete_forever, color: Colors.red),
              title: Text(
                "Delete for everyone",
                style: GoogleFonts.openSans(color: Colors.red),
              ),
              onTap: () async {
                Navigator.pop(context);

                await context
                    .read<ChatProvider>()
                    .deleteEntireConversationForBoth(
                      currentUID: currentUID,
                      contactUID: chat.contactUID,
                    );
              },
            ),

            // const Divider(),

            // /// Cancel
            // ListTile(
            //   leading: const Icon(Icons.close, color: Colors.white),
            //   title: Text(
            //     "Cancel",
            //     style: GoogleFonts.openSans(color: Colors.white),
            //   ),
            //   onTap: () {
            //     Navigator.pop(context);
            //   },
            // ),
          ],
        ),
      );
    },
  );
}
