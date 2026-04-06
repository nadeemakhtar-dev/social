import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:gallery_saver_plus/gallery_saver.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:social/enums/enums.dart';
import 'package:social/models/last_message_model.dart';
import 'package:social/providers/authentication_provider.dart';
import 'package:social/providers/chat_provider.dart';

class FullImageViewer extends StatelessWidget {
  final String imageUrl;

  const FullImageViewer({super.key, required this.imageUrl});

  Future<void> downloadImage(BuildContext context) async {
    try {
      debugPrint("⬇️ Download button clicked");
      debugPrint("📷 Image URL: $imageUrl");

      // Request permission
      // var status = await Permission.photos.request();
    var status;

if (Platform.isAndroid) {
  status = await Permission.photos.request();
} else {
  status = await Permission.storage.request();
}

debugPrint("🔐 Permission status: $status");

if (status != PermissionStatus.granted) {
  debugPrint("❌ Permission not granted");
  return;
}
      // Temp directory
      final dir = await getTemporaryDirectory();
      debugPrint("📁 Temp directory: ${dir.path}");

      final path =
          "${dir.path}/${DateTime.now().millisecondsSinceEpoch}.jpg";

      debugPrint("📥 Download path: $path");

      // Download file
      await Dio().download(imageUrl, path);

      debugPrint("✅ Download completed");

      // Save to gallery
      final result = await GallerySaver.saveImage(path);

      debugPrint("🖼 Gallery save result: $result");

      if (result == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Image saved to gallery")),
        );
      } else {
        debugPrint("⚠️ Gallery saver returned false");
      }

    } catch (e, stack) {
      debugPrint("❌ Download failed");
      debugPrint("Error: $e");
      debugPrint("Stack: $stack");

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Download failed")),
      );
    }
  }

void showForwardSheet(BuildContext context, String imageUrl) {
  final uid =
      context.read<AuthenticationProvider>().userModel!.uid;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) {
      return SizedBox(
        height: MediaQuery.of(context).size.height * .6,
        child: StreamBuilder<List<LastMessageModel>>(
          stream:
              context.read<ChatProvider>().getCHatsListStream(uid),
          builder: (context, snapshot) {

            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final friends = snapshot.data!;

            return ListView.builder(
              itemCount: friends.length,
              itemBuilder: (context, index) {

                final friend = friends[index];

                return ListTile(
                  leading: CircleAvatar(
                    backgroundImage:
                        NetworkImage(friend.contactImage),
                  ),
                  title: Text(friend.contactName),

                  onTap: () {

                    /// SEND IMAGE MESSAGE
                    context.read<ChatProvider>().sendTextMessage(
                      sender: context
                          .read<AuthenticationProvider>()
                          .userModel!,
                      contactUID: friend.contactUID,
                      contactName: friend.contactName,
                      contactImage: friend.contactImage,
                      message: imageUrl,
                      messageType: MessageEnum.image,
                      groupID: "",
                      onSuccess: () {
                        Navigator.pop(context);
                      },
                      onError: (e) {},
                    );
                  },
                );
              },
            );
          },
        ),
      );
    },
  );
}

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Colors.black : Colors.white,
      appBar: AppBar(
        backgroundColor: isDark ? Colors.black : Colors.white,
        elevation: 0,
        iconTheme:
            IconThemeData(color: isDark ? Colors.white : Colors.black),
        actions: [
          IconButton(
            icon: Icon(Icons.cloud_download,
                color: isDark ? Colors.white : Colors.black),
            onPressed: () => downloadImage(context),
          ),
          IconButton(
            icon: Icon(Icons.last_page,
                color: isDark ? Colors.white : Colors.black),
            onPressed: () => showForwardSheet(context,imageUrl),
          ),
        ],
      ),
      body: Center(
        child: InteractiveViewer(
          child: CachedNetworkImage(
            imageUrl: imageUrl,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}