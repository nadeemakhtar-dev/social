import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:path_provider/path_provider.dart';
import 'package:social/enums/enums.dart';
import 'package:social/utlities/Constants.dart';
import 'package:social/widgets/audio_player_widget.dart';
import 'package:social/widgets/expandable_message_card.dart';
import 'package:social/widgets/full_image_viewer.dart';
import 'package:social/widgets/video_player_screen.dart';
import 'package:social/widgets/video_player_widget.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_thumbnail/video_thumbnail.dart';


class DisplayMessageType extends StatelessWidget {
  const DisplayMessageType({
    super.key,
    required this.message,
    required this.type,
    required this.color,
    required this.isReply,
    required this.viewOnly,
    required this.isMe,
    this.onStopSharing,
    this.maxLines,
    this.overFlow,
  });

  final String message;
  final MessageEnum type;
  final Color color;
  final bool isReply;
  final bool viewOnly;
  final bool isMe;
  final VoidCallback? onStopSharing;
  final int? maxLines;
  final TextOverflow? overFlow;

  bool get isLocal =>
      message.startsWith('/') || message.startsWith('file');

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    switch (type) {
      case MessageEnum.text:
  return isReply
      ? _replyPreview(
          icon: CupertinoIcons.textformat,
          label: "Message",
          preview: Text(
            message,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style:  GoogleFonts.mavenPro(fontSize: 13,color: isMe ? Colors.white : Colors.black),
          ),
        )
      : _buildText();

    case MessageEnum.image:
  return isReply
      ? _replyPreview(
          icon: CupertinoIcons.photo,
          label: "Photo",
          preview: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: CachedNetworkImage(
              imageUrl: message,
              width: 50,
              height: 40,
              fit: BoxFit.cover,
            ),
          ),
        )
      : _buildImage(context);

      case MessageEnum.video:
  return isReply
      ? _replyPreview(
          icon: CupertinoIcons.video_camera,
          label: "Video",
          preview: const Icon(Icons.play_circle, size: 24),
        )
      : _buildVideo(context);

     case MessageEnum.audio:
  return isReply
      ? _replyPreview(
          icon: CupertinoIcons.waveform,
          label: "Voice message",
        )
      : _buildAudio();

      case MessageEnum.location:
  return _buildLocation();

      case MessageEnum.textSticker:
  return isReply
      ? _replyPreview(
          icon: CupertinoIcons.textformat,
          label: "Sticker",
          preview: Text(
            message,
            maxLines: 1,
            style: const TextStyle(fontSize: 16),
          ),
        )
      : _buildSticker(context);

      default:
        return _buildText();
    }
  }

  /// TEXT
  Widget _buildText() {
    return Text(
      message,
      maxLines: maxLines,
      overflow: overFlow,
      softWrap: true,
      style: TextStyle(
        color: color,
        fontSize: 16,
      ),
    );
  }

  Widget _buildLocation() {
  final isLive = message.startsWith("live:");
  final raw = message.replaceFirst("live:", "").replaceFirst("loc:", "");

  final parts = raw.split(",");
  final lat = double.parse(parts[0]);
  final lng = double.parse(parts[1]);

  final point = LatLng(lat, lng);

  return Stack(
    children: [
      GestureDetector(
        onTap: () {
          final url =
              "https://www.google.com/maps/search/?api=1&query=$lat,$lng";
          launchUrl(Uri.parse(url));
        },
        child: Container(
          width: 220,
          height: 150,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
          ),
          child: FlutterMap(
            options: MapOptions(
              initialCenter: point,
              initialZoom: 15,
              onMapReady: (){
                
              },
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.none,
              ),
            ),
            children: [
              TileLayer(
                urlTemplate:
                    // "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                    "https://maps.geoapify.com/v1/tile/carto/{z}/{x}/{y}.png?&apiKey=517a57ab037443089b84d70c68d00711",
                    userAgentPackageName: "com.nadeemakhtar.social",
                     subdomains: ['a', 'b', 'c', 'd'],
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: point,
                    width: 40,
                    height: 40,
                    child: Icon(
                      Icons.location_pin,
                      size: 40,
                      color: isLive ? Colors.green : Colors.red,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),

      /// 🟢 LIVE badge
      if (isLive)
        Positioned(
          top: 6,
          left: 6,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.green,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              "LIVE",
              style: TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),

      /// ⛔ STOP SHARING BUTTON (ONLY FOR SENDER)
      if (isLive && isMe) // 👈 IMPORTANT
        Positioned(
          bottom: 6,
          right: 6,
          child: GestureDetector(
            onTap: onStopSharing, // 👈 we’ll define this
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(.6),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                "Stop sharing",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                ),
              ),
            ),
          ),
        ),
    ],
  );
}

//   Widget _buildLocation() {
//   final isLive = message.startsWith("live:");
//   final raw = message.replaceFirst("live:", "").replaceFirst("loc:", "");

//   final parts = raw.split(",");
//   final lat = double.parse(parts[0]);
//   final lng = double.parse(parts[1]);

//   final point = LatLng(lat, lng);

//   return GestureDetector(
//     onTap: (){
//   final url = "https://www.google.com/maps/search/?api=1&query=$lat,$lng";
//   launchUrl(Uri.parse(url));
//     },
//     child: Stack(
//       children: [
//         Container(
//           width: 220,
//           height: 150,
//           clipBehavior: Clip.antiAlias,
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(14),
//           ),
//           child: FlutterMap(
//             options: MapOptions(
//               initialCenter: point,
//               initialZoom: 15,
//               interactionOptions: const InteractionOptions(
//                 flags: InteractiveFlag.none,
//               ),
//             ),
//             children: [
//               TileLayer(
//                 urlTemplate:
//                     "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
//               ),
//               MarkerLayer(
//                 markers: [
//                   Marker(
//                     point: point,
//                     width: 40,
//                     height: 40,
//                     child: Icon(
//                       Icons.location_pin,
//                       size: 40,
//                       color: isLive ? Colors.green : Colors.red,
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
    
//         /// 🔥 Live badge
//         if (isLive)
//           Positioned(
//             top: 6,
//             left: 6,
//             child: Container(
//               padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
//               decoration: BoxDecoration(
//                 color: Colors.green,
//                 borderRadius: BorderRadius.circular(6),
//               ),
//               child: Text(
//                 "LIVE",
//                 style: TextStyle(
//                   color: Colors.white,
//                   fontSize: 10,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//             ),
//           ),
//       ],
//     ),
//   );
// }

//   Widget _buildLocation() {
//   final parts = message.split(",");
//   final lat = double.parse(parts[0]);
//   final lng = double.parse(parts[1]);

//   final point = LatLng(lat, lng);

//   return GestureDetector(
//     onTap: () {
//       // optional full screen map
//     },
//     child: Container(
//       width: 220,
//       height: 150,
//       clipBehavior: Clip.antiAlias,
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(14),
//       ),
//       child: FlutterMap(
//         options: MapOptions(
//           initialCenter: point,
//           initialZoom: 15,
//           interactionOptions: const InteractionOptions(
//             flags: InteractiveFlag.none,
//           ),
//         ),
//         children: [
//           TileLayer(
//             urlTemplate:
//                 "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
//           ),
//           MarkerLayer(
//             markers: [
//               Marker(
//                 point: point,
//                 width: 40,
//                 height: 40,
//                 child: const Icon(
//                   Icons.location_pin,
//                   color: Colors.red,
//                   size: 40,
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     ),
//   );
// }

  /// IMAGE
  Widget _buildImage(BuildContext context) {
  return GestureDetector(
    onTap: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => FullImageViewer(imageUrl: message),
        ),
      );
    },
    child: CachedNetworkImage(
  imageUrl: message,
  width: 220,
  fit: BoxFit.cover,
  placeholder: (_, __) => Container(
    height: 180,
    width: 220,
    alignment: Alignment.center,
    color: Colors.grey.shade200,
    child: LoadingAnimationWidget.staggeredDotsWave(
      color: Colors.blue,
      size: 20,
    ),
  ),
  errorWidget: (_, __, ___) => const Icon(Icons.broken_image),
),
  );
}

Future<String?> _generateThumbnail() async {
  final dir = await getTemporaryDirectory();

  final thumbnail = await VideoThumbnail.thumbnailFile(
    video: message,
    thumbnailPath: dir.path,
    imageFormat: ImageFormat.JPEG,
    quality: 75,
  );

  return thumbnail;
}
  /// VIDEO
Widget _buildVideo(BuildContext context) {
  return FutureBuilder<String?>(
    future: _generateThumbnail(),
    builder: (context, snapshot) {

      Widget preview;

      if (snapshot.connectionState == ConnectionState.done &&
          snapshot.data != null) {

        preview = Image.file(
          File(snapshot.data!),
          fit: BoxFit.cover,
          width: 220,
          height: 150,
        );

      } else {

        preview = Container(
          width: 220,
          height: 150,
          color: Colors.black,
          child: const Center(
            child: CircularProgressIndicator(),
          ),
        );
      }

      return GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => VideoPlayerScreen(videoUrl: message),
            ),
          );
        },
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Stack(
            alignment: Alignment.center,
            children: [
              preview,
              const Icon(
                Icons.play_circle_fill,
                size: 50,
                color: Colors.white,
              ),
            ],
          ),
        ),
      );
    },
  );
}
  /// AUDIO
 Widget _buildAudio() {
  return AudioPlayerWidget(
    audioUrl: message,
    color: color,
  );
}

  /// STICKER
/// STICKER
Widget _buildSticker(BuildContext context) {
  final isDarkMode = Theme.of(context).brightness == Brightness.dark;
  return Text(
    message,
    textAlign: TextAlign.center,
    style: GoogleFonts.rubikMoonrocks(
      fontSize: 45,
      fontWeight: FontWeight.w900,
      color: isMe ? Colors.blue : isDarkMode ? Colors.white :  Colors.black,
    ),
  );
}

  /// REPLY PREVIEW
 Widget _replyPreview({
  required IconData icon,
  required String label,
  Widget? preview,
}) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    decoration: BoxDecoration(
      color: Colors.black.withOpacity(.05),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [

        /// colored reply bar
        Container(
          width: 3,
          height: 36,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),

        const SizedBox(width: 8),

        /// content
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [

              /// label
              Row(
                children: [
                  Icon(icon, size: 16, color: color.withOpacity(.8)),
                  const SizedBox(width: 4),
                  Text(
                    label,
                    style: GoogleFonts.mavenPro(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: color,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 3),

              /// preview widget
              if (preview != null) preview
            ],
          ),
        ),
      ],
    ),
  );
}
}
